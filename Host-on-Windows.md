# Host on Windows

This guide uses the **Windows x64 server ZIP**. You’ll install it by extracting it to a folder and running the included launcher.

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

## Connect from another computer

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

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-windows/).
