# Host on Windows

Set up a Natter server on a Windows x64 PC. The manual steps below use the standalone server ZIP.

## Guided setup

Open the Windows setup preview and enter the server name, IPv4 address and ports. It sets up Node.js and PostgreSQL, starts Natter and prints the owner code. [Windows guided setup](https://officialgamershub.com/Natter/host-windows/#guided-setup)

When the server is reachable from the internet, you can [list it publicly from Natter](Manage-a-community#list-your-server-publicly).

## Install the server and database

1. Install [Node.js 24 LTS](https://nodejs.org/en/download) (24.14 or later) and [PostgreSQL](https://www.postgresql.org/download/windows/). Keep PostgreSQL on this computer and use its default port, TCP 5432.
2. In PostgreSQL’s **SQL Shell (psql)**, connect as the administrator `postgres` using the password you set during installation. Run these statements, replacing the example with a strong password. Letters and digits simplify the database URL. Percent-encode other characters when you put the password in the URL.

```sql
CREATE ROLE natter LOGIN PASSWORD 'REPLACE_WITH_A_STRONG_PASSWORD';
CREATE DATABASE natter OWNER natter;
```

3. Download the Windows ZIP under [Natter Server](https://officialgamershub.com/Natter/downloads/#server). Use **Extract All** and open the folder containing `start-server.cmd`. In PowerShell, change to that folder and run:

```powershell
Copy-Item server.env.example .env
notepad .env
```

4. Set `HUB_NAME` to the name friends will see. Replace `CHANGE_ME` in `DATABASE_URL` with your database password. Leave `API_BIND=127.0.0.1`, `PORT=3090`, and the media defaults for the first local test. By default, uploads go into `data/files` inside the extracted server folder.

## Start and claim ownership

```powershell
.\start-server.cmd
```

Keep the terminal open. On first startup, the server prints a one-time owner code. On the same PC, open Natter and select **Browse servers**. Enter `http://127.0.0.1:3090` and your display name, select **Claim server ownership** under **Connection method**, paste the code and submit. Check that **Manage virtual server** appears under server actions.

In a second PowerShell window, check the database and media worker are ready:

```powershell
Invoke-RestMethod http://127.0.0.1:3090/health
```

## Host directly by IP on a LAN

Natter can provide HTTPS on its own. Run `ipconfig` for your LAN IPv4 address. Replace `192.168.1.20` with the actual IP in `.env`. Leave `TRUST_PROXY`, `API_PROXY_IP` and `API_PROXY_TOKEN` unset.

```dotenv
API_BIND=0.0.0.0
API_TLS_IP=192.168.1.20
API_TLS_DIRECTORY=data/tls
PORT=3090
MEDIA_BIND=0.0.0.0
MEDIA_PORT=44444
```

1. Allow TCP 3090 and UDP and TCP 44444 in Windows Defender Firewall. Limit the rules to your LAN if only local devices need access. If you advertise a public IP behind a router, forward those ports and use the public IP as `API_TLS_IP`. Keep TCP 5432 private.
2. Press Ctrl+C in the Natter terminal and run `.\start-server.cmd` again. Share the IP printed as `Natter direct join address`. It includes the port if you changed it from 3090.
3. In the client on another PC, enter the address in **Browse servers** and choose **Trust server** on the first connection. Compare the displayed fingerprint with the console if you need to verify the server. Send a test message and check you can hear each other both ways.

Back up `data/tls` with `.env`, `data/files` and the database. The server uses that private key to renew its certificate so members can keep the same trusted key.

## Connect using a domain and reverse proxy

1. Point a DNS name such as `voice.example.org` to your public IP. In Windows Defender Firewall, allow inbound TCP 80 and 443 to the HTTPS proxy and UDP and TCP 44444 to the media worker. Forward the same ports to this PC if it is behind a router. Keep 3090 and 5432 private.
2. Download [Caddy for Windows](https://caddyserver.com/download) and put `caddy.exe` in its own folder. Create a file named `Caddyfile` in that folder with the following content. Substitute your own hostname. Caddy obtains a trusted certificate and forwards HTTP and WebSocket traffic to the local API.

```caddyfile
voice.example.org {
    reverse_proxy 127.0.0.1:3090
}
```

3. Open PowerShell in the Caddy folder, run the command below and leave that window open.

```powershell
.\caddy.exe run --config .\Caddyfile --adapter caddyfile
```

4. In Natter’s `.env`, add `TRUST_PROXY=true` for the local proxy. Set `MEDIA_BIND=0.0.0.0` and `MEDIA_PUBLIC_ADDRESS` to the IP address or DNS name your friends can reach. Restart Natter with Ctrl+C and `.\start-server.cmd` in the server terminal.
5. On the second PC, enter the HTTPS address in **Browse servers**, pick a different display name and join the same voice channel. Send a message and check you can hear each other both ways.

If you lose access to the owner profile, stop the server and run `node --env-file=.env server/owner.mjs recover` from the server folder. Use the new code to reclaim ownership.

For the scheduled task, backup paths and replacing the server package, see [Back up and update the server](https://officialgamershub.com/Natter/host-windows/#back-up-and-update-the-server).

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-windows/).
