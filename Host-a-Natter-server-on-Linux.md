Host Natter directly by IP on Linux x64. Natter creates and renews the certificate for its built-in encrypted connection. Direct hosting needs no domain or Caddy. Choose [guided setup](#direct-ip-with-guided-setup) or [manual setup](#host-directly-by-ip). For containers, see [Host with Docker](Host-with-Docker). For a domain name, see [Use a domain with Caddy](Use-a-domain-with-Caddy#linux-with-systemd).

**Not Released Yet**

The next Linux server setup is in testing. Use the direct-IP instructions below with the current release.

- **TOML configuration.** Guided systemd setup will put `NatterServer.toml` under `/var/lib/natter/instance`. Database credentials stay in protected storage.
- **Archive setup and migration.** The launcher adds `setup`, `doctor`, `owner-recover`, and `migrate --preview`. Migration keeps the existing PostgreSQL database, uploads, TLS identity and original configuration. Preview it before applying any change.
- **Automatic domain HTTPS.** The guided installer will offer a managed certificate for a public DNS name you control.
- **Server plugin directory.** Private servers using signed catalogues can use `plugins` next to `NatterServer.toml`. Existing explicit plugin paths are retained.

## Direct IP with guided setup

The guided installer supports Ubuntu 24.04 and 26.04, Debian 12 and 13, and Fedora 43, 44 and 45 on x64 with systemd. [Download the Linux setup bundle](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Server-Setup-linux-x64.tar.gz), extract it, and open a terminal in the extracted `Natter-Server-Setup-linux` directory. Run `sudo bash install-linux.sh`. Choose **2. Linux with systemd**, enter the server name and the IPv4 address players will use, then confirm the install. Natter prints a join address and the one-time owner code.

On Fedora, Natter connects to PostgreSQL through the local Unix socket as the `natter` service user. If firewalld is active, [allow the ports for your network](https://officialgamershub.com/Natter/host-linux/#allow-connections).

## Host directly by IP

These manual commands use Ubuntu or Debian with PostgreSQL and systemd. Install [Node.js 24 LTS](https://nodejs.org/en/download) (24.14 or newer) system-wide and check with `node --version`. On Fedora, use guided setup or Docker.

1. Download the **Linux x64 server** `.tar.gz` and its `.sha256` file from the [latest release](https://github.com/daneleo35/Natter/releases/latest). Open a terminal in that directory. Replace `X.Y.Z` with the version you downloaded.

   ```sh
   version=X.Y.Z
   archive="Natter-Server-${version}-linux-x64.tar.gz"
   sha256sum -c "${archive}.sha256"
   ```

2. Create the service user and directories, then extract the archive. Stop if a command fails.

   ```sh
   sudo apt update
   sudo apt install postgresql curl
   sudo adduser --system --group --home /var/lib/natter natter
   sudo install -d -m 0755 /opt/natter /etc/natter
   sudo install -d -o natter -g natter -m 0750 /var/lib/natter/files
   sudo install -d -o natter -g natter -m 0700 /var/lib/natter/tls
   sudo tar -xzf "$archive" -C /opt/natter --strip-components=1
   sudo install -o root -g natter -m 0640 /opt/natter/server.env.example /etc/natter/natter.env
   sudo ln -s /etc/natter/natter.env /opt/natter/.env
   sudo -u postgres createuser --pwprompt natter
   sudo -u postgres createdb --owner=natter natter
   ```

3. Open `sudoedit /etc/natter/natter.env`. Set the database password you just chose, URL-encoding any special characters. `HUB_NAME` controls the name in the server browser and inside the client. Replace `192.168.1.20` with the LAN or public IP players will use. For IPv6, set both bind addresses to `::` and enter your IPv6 address in `API_TLS_IP` without brackets.

   ```dotenv
   NODE_ENV=production
   HUB_NAME="Friday Crew"
   DATABASE_URL=postgresql://natter:YOUR_URL_ENCODED_PASSWORD@127.0.0.1:5432/natter
   FILE_ROOT=/var/lib/natter/files
   API_BIND=0.0.0.0
   API_TLS_IP=192.168.1.20
   API_TLS_DIRECTORY=/var/lib/natter/tls
   PORT=3090
   MEDIA_BIND=0.0.0.0
   MEDIA_PORT=44444
   MUSIC_ENABLED=false
   ```

## Start the service

1. Run `sudoedit /etc/systemd/system/natter.service` and enter this service definition. The archive’s `start-server.sh` reads `/opt/natter/.env`.

   ```ini
   [Unit]
   Description=Natter voice and chat server
   Wants=network-online.target
   After=network-online.target postgresql.service

   [Service]
   Type=simple
   User=natter
   Group=natter
   WorkingDirectory=/opt/natter
   ExecStart=/opt/natter/start-server.sh
   Restart=on-failure
   RestartSec=3

   [Install]
   WantedBy=multi-user.target
   ```

2. Start Natter and check the journal.

   ```sh
   sudo systemctl daemon-reload
   sudo systemctl enable --now natter
   sudo systemctl status natter --no-pager
   sudo journalctl -u natter -n 60 --no-pager
   ```

   Find the one-time owner code and `Natter direct join address` in the journal. Keep the code private and share the address with players. If you changed the HTTPS port from 3090, the address includes the port.

3. Allow TCP **3090** and TCP and UDP **44444** in the firewall. Limit access to your LAN if all players are local. For internet hosting behind a router, forward the same ports. Keep PostgreSQL on TCP **5432** private.

## Claim ownership and invite a friend

1. Open **Browse servers** in Natter and enter the join address from the journal. Under **Connection method**, choose **Claim server ownership**, enter your **Display name** and the journal’s owner code, and select **Claim and connect**. Choose **Trust server** when prompted. Compare the fingerprint with the journal.
2. Keep your recovery key private. Open **More actions → Manage virtual server** to verify you have owner access. Set up rooms and permissions in [Manage a community](Manage-a-community).
3. Send your friend the join address and any room password they need. After the owner has claimed the server, the friend can choose **Join as new member** and **Join server**. Natter does not require a member invite code. Send a test message and check that you can hear each other both ways. Treat a publicly reachable address as open to member registration and use channel permissions or passwords for private rooms.

For channel music, install FFmpeg, ffprobe and yt-dlp where the service can find them. If you changed `MUSIC_ENABLED` to `false`, set it back to `true` in `/etc/natter/natter.env` and restart. Playback that fetches media from the desktop client also uses tools on that computer’s `PATH`.

## List your server publicly

To opt in, see [List your server publicly](Manage-a-community#list-your-server-publicly).

## Back up and update

On a guided host running 3.0 or later, use the [owner update controls](Update-a-Natter-server). Use the manual procedure below for the first upgrade from 2.4.

1. Stop Natter while copying the database, file contents and config, and store the result in a private off-host location. The config contains the database password. These paths assume the setup above.

   ```sh
   backup="$HOME/natter-backup-$(date +%F-%H%M%S)"
   install -d -m 0700 "$backup"
   sudo systemctl stop natter
   sudo -u postgres pg_dump -Fc natter > "$backup/natter.dump"
   sudo tar -czf "$backup/files-and-config.tar.gz" -C / \
     var/lib/natter/files etc/natter/natter.env
   sudo -u postgres pg_restore --list < "$backup/natter.dump"
   sudo tar -tzf "$backup/files-and-config.tar.gz"
   sudo systemctl start natter
   ```

2. To update, read the release notes, verify the new archive’s checksum, and extract it into a fresh directory. Keep the same external config and file storage. Set `archive` to the new archive’s filename before running these commands from its download directory.

   ```sh
   sha256sum -c "${archive}.sha256"
   sudo test ! -e /opt/natter-previous
   sudo mkdir /opt/natter-next
   sudo tar -xzf "$archive" -C /opt/natter-next --strip-components=1
   sudo ln -s /etc/natter/natter.env /opt/natter-next/.env
   sudo systemctl stop natter
   sudo mv /opt/natter /opt/natter-previous
   sudo mv /opt/natter-next /opt/natter
   sudo systemctl start natter
   sudo journalctl -u natter -n 30 --no-pager
   ```

3. Check reachability, voice, chat and uploads before removing the previous directory. For loopback HTTP or a reverse proxy, run `curl -fsS http://127.0.0.1:3090/health` too. Practise restoring the dump and file archive in a separate test instance. If a release migrates the database, restore your pre-update backup before rolling back to the previous package.

For direct IP hosting, include `var/lib/natter/tls` in the file archive. Restore it with the rest of your data to keep the server key members already trust.

If the owner loses access, stop Natter, change to `/opt/natter` and run `sudo -u natter node --env-file=.env server/owner.mjs recover`. On a guided installation, use `/opt/natter-node/bin/node` in place of `node`. Start Natter again and use the new code to claim ownership before it expires. Recovery revokes existing sessions and can require members to reconnect.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-linux/).
