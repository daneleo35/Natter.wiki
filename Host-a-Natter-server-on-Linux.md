# Host on Linux

These commands use an Ubuntu 24.04 x64 host, the **Linux x64 server tar.gz**, PostgreSQL and systemd. They assume Node.js 24 LTS (24.14 or later) is installed system-wide from [Node.js](https://nodejs.org/en/download). Run `node --version` first. A Node install inside a personal shell profile is unavailable to the service user.

## Install and configure

Download the Linux archive under [Natter Server](https://officialgamershub.com/Natter/downloads/#server) and open a terminal in the download folder. Replace `VERSION` with the version you downloaded.

```sh
sudo apt update
sudo apt install postgresql curl
sudo adduser --system --group --home /var/lib/natter natter
sudo install -d -m 0755 /opt/natter /etc/natter
sudo install -d -o natter -g natter -m 0750 /var/lib/natter/files
sudo tar -xzf Natter-Server-VERSION-linux-x64.tar.gz -C /opt/natter --strip-components=1
sudo install -o root -g natter -m 0640 /opt/natter/server.env.example /etc/natter/natter.env
sudo ln -s /etc/natter/natter.env /opt/natter/.env
sudo -u postgres createuser --pwprompt natter
sudo -u postgres createdb --owner=natter natter
sudoedit /etc/natter/natter.env
```

Set these values in `/etc/natter/natter.env`. Use your database password in `DATABASE_URL`, percent-encoding any special characters. Keep the existing `NODE_ENV=production` line.

```dotenv
HUB_NAME="Friday Crew"
DATABASE_URL=postgresql://natter:REPLACE_WITH_YOUR_PASSWORD@127.0.0.1:5432/natter
FILE_ROOT=/var/lib/natter/files
API_BIND=127.0.0.1
PORT=3090
MEDIA_BIND=127.0.0.1
MEDIA_PORT=44444
```

## Start and check logs

Run `sudoedit /etc/systemd/system/natter.service` and enter the following.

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

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now natter
sudo systemctl status natter --no-pager
sudo journalctl -u natter -n 60 --no-pager
curl --fail http://127.0.0.1:3090/health
```

The health response should contain `"status":"ok"` and `"media":true`. Find the first-start owner code in the journal and keep it private. The service starts after a reboot. To check that, run `systemctl is-active natter` and the health command again after the host comes back. Use `sudo systemctl restart natter` after config changes and `sudo journalctl -u natter -f` to follow logs.

## Put the server online

Point a DNS name at your host and configure an HTTPS reverse proxy with a trusted certificate. For example, on a host where [Caddy](https://caddyserver.com/docs/install) owns the public HTTP and HTTPS listeners, add this site to `/etc/caddy/Caddyfile`, replacing the hostname, and run `sudo systemctl reload caddy`. Caddy handles WebSocket upgrades.

```caddyfile
voice.example.org {
    reverse_proxy 127.0.0.1:3090
}
```

Add `TRUST_PROXY=true` for the local proxy. Set `MEDIA_BIND=0.0.0.0` and `MEDIA_PUBLIC_ADDRESS=voice.example.org` in `/etc/natter/natter.env`, then restart Natter. Use a hostname that resolves directly to the server for media. Apply these rules to the host firewall and any router or cloud firewall in front of it:

- **TCP 443** to the HTTPS proxy, for sign-in, messages and signalling. The Caddy example also uses TCP 80 for certificate validation and HTTP redirects.
- **UDP and TCP 44444** directly to Natter for WebRTC media.
- **TCP 3090 and TCP 5432** stay on loopback, for the API and PostgreSQL respectively.
- **TURN** is optional for networks that block direct media. Use your TURN listener’s ports and set `TURN_URLS` and `TURN_SECRET` to match it.

On your desktop, open the HTTPS address in Natter’s **Browse servers**. Under **Connection method**, select **Claim server ownership** and paste the code from the journal. Check for **Manage virtual server**, then have another member join the same channel and confirm two-way voice.

## Back up and update

Stop Natter for a consistent copy of the database and uploads. Store the backup off the host in a private location. The config file contains the database password.

```sh
backup="$HOME/natter-backup-$(date +%F-%H%M%S)"
install -d -m 0700 "$backup"
sudo systemctl stop natter
sudo -u postgres pg_dump -Fc natter > "$backup/natter.dump"
sudo tar -czf "$backup/files-and-config.tar.gz" -C / \
  var/lib/natter/files etc/natter/natter.env
sudo systemctl start natter
```

Check both backup files before proceeding. Read the new release notes, download the matching x64 archive and extract it into a fresh directory. Keep the previous directory until health, chat, uploads and voice pass. Run these commands from the new archive’s download directory, replacing `VERSION`.

```sh
sudo mkdir /opt/natter-next
sudo tar -xzf Natter-Server-VERSION-linux-x64.tar.gz -C /opt/natter-next --strip-components=1
sudo ln -s /etc/natter/natter.env /opt/natter-next/.env
sudo test ! -e /opt/natter-previous
sudo systemctl stop natter
sudo mv /opt/natter /opt/natter-previous
sudo mv /opt/natter-next /opt/natter
sudo systemctl start natter
curl --fail http://127.0.0.1:3090/health
sudo journalctl -u natter -n 30 --no-pager
```

Stop if a command fails. If the new version migrated the database, use the pre-update database backup before rolling back to the old binary. Practise restoring the dump and file archive into a separate test instance before relying on a backup.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-linux/).
