# Host on Windows

Set up Natter Server on Windows x64. Start with direct IP hosting, where Natter handles HTTPS. Use the guided installer or configure the standalone server ZIP by hand.

## Direct IP with guided setup

The Windows guided installer is in preview.

1. Download and open [Natter Server Setup for Windows](https://officialgamershub.com/Natter/setup/Natter-Server-Setup-win-x64.exe). Approve the Windows administrator prompt.
2. Enter a server name and the IPv4 address members will use. Press Enter to keep the suggested ports. For members on your own network, keep the **lan** firewall setting. Choose **internet** if you want Windows to accept connections from outside your LAN.
3. Type **yes**. Setup downloads Natter, installs its own Node.js and PostgreSQL runtimes, adds the Windows scheduled task, and starts the server. Windows starts Natter again after reboot.
4. Enter the IP printed by setup in **Browse servers**. Under **Connection method**, choose **Claim server ownership** and enter the one-time code from the setup window. Select **Claim and connect**, then choose **Trust server** when prompted.

The server runs from `%ProgramFiles%\Natter Server`. Under `%ProgramData%\Natter Server`, edit `server.env` to change the server name, IP or port, and check `logs\server.log` for startup errors and the owner code. The scheduled task is `NatterServer`. PostgreSQL runs as `NatterPostgreSQL` on private loopback port 5442. If players connect through a router, forward the HTTPS and media ports shown by setup to this computer.

## Direct IP with the Windows ZIP

1. Install [Node.js 24 LTS](https://nodejs.org/en/download) (24.14 or later) and [PostgreSQL](https://www.postgresql.org/download/windows/). Keep PostgreSQL on this computer and use its default port, TCP 5432.
2. Download the Windows ZIP under [Natter Server](https://officialgamershub.com/Natter/downloads/#server). Select **Extract All** and open the folder containing `start-server.cmd`.

## Create the Natter database

In PostgreSQL’s **SQL Shell (psql)**, connect as the administrator `postgres` using the password you chose during installation. Replace the example with a strong password. Letters and digits simplify the database URL. Percent-encode other characters when you put the password in the URL.

```sql
CREATE ROLE natter LOGIN PASSWORD 'REPLACE_WITH_A_STRONG_PASSWORD';
CREATE DATABASE natter OWNER natter;
```

## Configure Natter

Open PowerShell in the folder containing `start-server.cmd` and run:

```powershell
Copy-Item server.env.example .env
notepad .env
```

- Set `HUB_NAME` to the name friends will see.
- Replace `CHANGE_ME` in `DATABASE_URL` with your database password.
- Natter saves uploads in `data/files` inside the extracted server folder by default.

Set the following values in `.env`. Run `ipconfig` to find your local address, then replace `192.168.1.20` with the LAN or public IP members will use. For IPv6, set both bind addresses to `::` and enter your IPv6 address in `API_TLS_IP` without brackets. Leave `TRUST_PROXY`, `API_PROXY_IP` and `API_PROXY_TOKEN` unset.

```dotenv
API_BIND=0.0.0.0
API_TLS_IP=192.168.1.20
API_TLS_DIRECTORY=data/tls
PORT=3090
MEDIA_BIND=0.0.0.0
MEDIA_PORT=44444
```

## Start and claim ownership

In Windows Defender Firewall, allow inbound TCP **3090** and TCP and UDP **44444**. For LAN hosting, limit the rules to your local network. If members connect from the internet through a router, forward those ports to the server. Keep PostgreSQL on TCP **5432** private.

Run this from the extracted server folder and leave the terminal open.

```powershell
.\start-server.cmd
```

1. Find the one-time owner code and `Natter direct join address` in the terminal. The address includes the port if you changed it from 3090.
2. Open Natter and enter the join address and your display name in **Browse servers**. Under **Connection method**, choose **Claim server ownership** and enter the code. Choose **Trust server** when prompted. You can compare the key fingerprint with the one in the terminal. Check that **Manage virtual server** appears under server actions.

## Connect from another computer

1. On the second PC, enter the server’s join address in **Browse servers** and choose **Trust server** when prompted.
2. Pick a different display name and join the same voice channel.
3. Send a message and check you can hear each other both ways.

## Optional domain setup with an HTTPS proxy

Use these settings with the manual ZIP if you want a domain such as `voice.example.org`. Use an HTTPS reverse proxy that supports WebSocket upgrades. Caddy is one option.

1. Point a DNS name such as `voice.example.org` to your public IP.
2. In Windows Defender Firewall, allow TCP 80 and 443 and TCP/UDP 44444. Forward the same ports if you’re behind a router. Keep 3090 and 5432 private.
3. Download [Caddy for Windows](https://caddyserver.com/download) and put `caddy.exe` in its own folder. Create a file named `Caddyfile` there. Substitute your own hostname.

```caddyfile
voice.example.org {
    reverse_proxy 127.0.0.1:3090
}
```

Open PowerShell in the Caddy folder. Start it and leave the window open.

```powershell
.\caddy.exe run --config .\Caddyfile --adapter caddyfile
```

In `.env`, remove `API_TLS_IP`, set `API_BIND=127.0.0.1` and add `TRUST_PROXY=true` for the local proxy. For the IPv4 example, set `MEDIA_BIND=0.0.0.0` and set `MEDIA_PUBLIC_ADDRESS` to the IP or hostname your friends can reach. Press Ctrl+C in the Natter terminal and run `.\start-server.cmd` again. Enter the domain’s HTTPS address in **Browse servers** and repeat the chat and two-way voice test from a second PC.

## List your server publicly

To list an internet-reachable server, sign in as its owner and open **Manage virtual server → Host**. Tick **Public server** and choose **Apply**. The directory detects the public IP for built-in HTTPS. If you use a reverse proxy, add `NATTER_PUBLIC_URL` to your server config with its HTTPS address and restart first. Check the **Host** tab for the result. Clear the option and apply to remove the listing.

## Back up and update the server

1. Stop the manual server with Ctrl+C, or stop the `NatterServer` scheduled task for guided setup. Keep PostgreSQL running while you use `pg_dump` to make a backup of the `natter` database. The guided installer puts `pg_dump.exe` under `%ProgramFiles%\Natter Server\postgres\bin` and keeps a PostgreSQL password file at `%ProgramData%\Natter Server\admin\pgpass.conf`. In an administrator PowerShell, set `PGPASSFILE` to that path and connect as `postgres` at `127.0.0.1:5442`.
2. Copy the config, uploads and TLS directory to the backup. For the manual ZIP, these are `.env`, `data/files` and `data/tls` by default. For guided setup, copy `server.env`, `files` and `tls` under `%ProgramData%\Natter Server`. Keep the backup private.
3. For the manual install, extract the verified new ZIP to a fresh folder. Copy in your config and data, and start the new copy with `start-server.cmd`. If you point `FILE_ROOT` and `API_TLS_DIRECTORY` at external directories, keep those configured paths. For guided setup, stage the new ZIP’s contents as a sibling of the `server` directory under `%ProgramFiles%\Natter Server`. With the scheduled task stopped, move the old `server` directory aside, put the new one in its place, then start the task again. Keep the installed runtimes and the config in `%ProgramData%`.
4. Connect from a second computer and check chat, voice and uploads before removing the previous installation. A database migration can require restoring the old backup before rolling back.

## Recover the owner profile

If you lose access to the owner profile, stop the server and run `node --env-file=.env server/owner.mjs recover` from the server folder. Use the new code to reclaim ownership.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-windows/).
