This walkthrough uses Ubuntu 24.04 x64, PostgreSQL and systemd. Install Node.js 24 LTS, version 24.14 or newer, where the service can find it, and run `node --version`. A Node installation inside your personal shell profile is unavailable to the `natter` service. [Node.js downloads](https://nodejs.org/en/download)

## Guided setup

On Ubuntu 24.04 or 26.04 x64, the guided installer asks for the server name, IPv4 address and ports, downloads the current release, installs Node.js and PostgreSQL, and starts Natter as a systemd service. Choose **Ubuntu with systemd**. Setup prints the address and owner code. [Ubuntu guided setup](https://officialgamershub.com/Natter/host-linux/#guided-setup)

## Install the server and create its database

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
   sudo tar -xzf "$archive" -C /opt/natter --strip-components=1
   sudo install -o root -g natter -m 0640 /opt/natter/server.env.example /etc/natter/natter.env
   sudo ln -s /etc/natter/natter.env /opt/natter/.env
   sudo -u postgres createuser --pwprompt natter
   sudo -u postgres createdb --owner=natter natter
   ```

3. Open `sudoedit /etc/natter/natter.env`. Set the database password you just chose, URL-encoding any special characters. `HUB_NAME` controls the name in the server browser and inside the client.

   ```dotenv
   NODE_ENV=production
   HUB_NAME="Friday Crew"
   DATABASE_URL=postgresql://natter:YOUR_URL_ENCODED_PASSWORD@127.0.0.1:5432/natter
   FILE_ROOT=/var/lib/natter/files
   API_BIND=127.0.0.1
   PORT=3090
   TRUST_PROXY=true
   MEDIA_BIND=127.0.0.1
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

2. Start it and check the health endpoint.

   ```sh
   sudo systemctl daemon-reload
   sudo systemctl enable --now natter
   sudo systemctl status natter --no-pager
   curl -fsS http://127.0.0.1:3090/health
   sudo journalctl -u natter -n 60 --no-pager
   ```

   The response should include `"status":"ok"` and `"media":true`. Find the one-time owner setup code in the first-start journal and keep it private.

## Host directly by IP on a LAN

Natter can provide HTTPS on its own. Use the IP members can reach, typically the server’s LAN address. A public IP also works when the ports are reachable from outside your network.

1. Create the private key directory and open the server config.

   ```sh
   sudo install -d -o natter -g natter -m 0700 /var/lib/natter/tls
   sudoedit /etc/natter/natter.env
   ```

2. Replace the bind settings and set `API_TLS_IP` to the address members will use. For IPv6, bind to `::` or a specific interface address and enter the reachable IPv6 address without brackets. Leave `TRUST_PROXY`, `API_PROXY_IP` and `API_PROXY_TOKEN` unset.

   ```dotenv
   API_BIND=0.0.0.0
   API_TLS_IP=192.168.1.20
   API_TLS_DIRECTORY=/var/lib/natter/tls
   PORT=3090
   MEDIA_BIND=0.0.0.0
   MEDIA_PORT=44444
   ```

3. Allow TCP 3090 and UDP and TCP 44444 from the LAN. If you host at a public IP behind a router, forward the same ports. Keep PostgreSQL on loopback.
4. Run `sudo systemctl restart natter` and `sudo journalctl -u natter -n 60 --no-pager`. Copy the IP printed as `Natter direct join address`. A custom API port appears after the IP.
5. From another computer, enter that address in **Browse servers** and choose **Trust server** on the first connection. You can compare the fingerprint in the prompt with the one in the journal. Send a test message and test voice both ways. This HTTPS listener uses the Natter client for its connection check.

## Make it reachable from another network

1. Point your DNS name to the host. Put an HTTPS reverse proxy with a trusted certificate in front of the API. If Caddy already owns your public web listeners, add a site like this to `/etc/caddy/Caddyfile` and run `sudo systemctl reload caddy`. Replace the example hostname. Caddy forwards WebSocket upgrades. [Caddy reverse proxy documentation](https://caddyserver.com/docs/caddyfile/directives/reverse_proxy)

   ```caddyfile
   voice.example.org {
       reverse_proxy 127.0.0.1:3090
   }
   ```

2. Set `MEDIA_BIND=0.0.0.0` and `MEDIA_PUBLIC_ADDRESS=voice.example.org` in `/etc/natter/natter.env`, using the real media hostname or public IP. It must reach the media host directly. Run `sudo systemctl restart natter`.
3. Allow the ports on the host firewall and any router or cloud firewall in front of it.

   | Port | Use |
   | --- | --- |
   | TCP 443 | Public HTTPS and WSS to the reverse proxy. The Caddy example also uses TCP 80 for certificate validation and redirects. |
   | UDP and TCP 44444 | WebRTC directly to the Natter server. Match `MEDIA_PORT` if you change it. |
   | TCP 3090 and TCP 5432 | Internal Natter API and PostgreSQL. Keep these on loopback for this setup. |

   If some networks need TURN, provision a TURN server with shared-secret authentication. Set comma-separated `TURN_URLS` and the matching `TURN_SECRET` in Natter’s `.env`. Open that TURN service’s listener and configured relay ports according to its topology.

4. From a different network, run the following with your real hostname. A healthy API does not by itself test the WebRTC path.

   ```sh
   curl -fsS https://voice.example.org/health
   curl -fsS https://voice.example.org/v1/server
   ```

   The second response should report your `HUB_NAME`. After claiming ownership, have two clients join the same channel from different networks and check that they can hear each other.

## Claim ownership and invite a friend

1. Open **Browse servers** in Natter and enter the server IP or the reverse proxy’s HTTPS address. Under **Connection method**, choose **Claim server ownership**, enter your **Display name** and the journal’s owner code, and select **Claim and connect**.
2. Keep your recovery key private. Open **More actions → Manage virtual server** to verify you have owner access. Set up rooms and permissions in [Manage a community](Manage-a-community).
3. Send your friend the IP or HTTPS address and any room password they need. After the owner has claimed the server, the friend can choose **Join as new member** and **Join server**. Natter does not require a member invite code. Treat a publicly reachable address as open to member registration and use channel permissions or passwords for private rooms.

For channel music, install FFmpeg, ffprobe and yt-dlp where the service can find them. If you changed `MUSIC_ENABLED` to `false`, set it back to `true` in `/etc/natter/natter.env` and restart. Playback that fetches media from the desktop client also uses tools on that computer’s `PATH`.

## List your server publicly

To opt in, see [List your server publicly](Manage-a-community#list-your-server-publicly). If you use a reverse proxy, set its `NATTER_PUBLIC_URL` in `/etc/natter/natter.env` and restart before enabling the listing.

## Back up and update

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
