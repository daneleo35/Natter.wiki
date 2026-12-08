# Manual Windows setup

[Choose a different Windows setup method](Host-on-Windows)

## Direct IP with the current Windows ZIP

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

## List your server publicly

To list an internet-reachable server, sign in as its owner and open **Manage virtual server → Host**. Tick **Public server** and choose **Apply**. The directory detects the public IP for built-in HTTPS. Check the **Host** tab for the result. Clear the option and apply to remove the listing.

## Back up and update the server

1. Stop Natter with Ctrl+C and keep PostgreSQL running while you back up the `natter` database with `pg_dump`.
2. Back up your configuration, uploaded files and TLS keys. Keep external storage paths if you configured them.
3. Extract the verified new ZIP into a separate folder. Copy the configuration, files and keys to the new installation and start it with `start-server.cmd`.
4. Test chat, voice and uploads from a second computer. Keep the old folder and database backup until the update works.

## Recover the owner profile

If you lose access to the owner profile, stop the server and run `node --env-file=.env server/owner.mjs recover` from the server folder. Use the new code to reclaim ownership.

## TOML setup for the next Windows ZIP

**Not Released Yet.** Use the current-release steps below if your ZIP does not include the new instance launcher.

Extract the archive into a folder you choose. Install PostgreSQL and create a database for Natter. Install Node.js 24.14 or newer if the archive has no bundled runtime.

Save the PostgreSQL connection URL in a private text file. In PowerShell, open the extracted server folder and run:

```powershell
.\start-server.cmd setup --name "My Natter Server" --database-file "C:\Private\postgres-connection.txt"
.\start-server.cmd doctor
.\start-server.cmd start
```

Edit `NatterServer.toml` in the instance folder for ordinary server settings. Set `Network.BindAddress` and `Security.CertificateAddress` if you need a specific local IP. Use `--instance` on each command when you keep configuration and data in a separate folder. Retain the database, instance folder and certificate keys when updating. For an older archive, run `migrate --preview` before migrating its configuration.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-windows-manual/).
