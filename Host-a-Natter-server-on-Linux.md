# Host on Linux

Host Natter on Linux x64 with encrypted direct-IP hosting. Choose [guided setup](#direct-ip-with-guided-setup) or [manual setup](#direct-ip-with-the-linux-archive).

For containers, see [Host with Docker](https://natter.officialgamershub.com/host-docker/). For a domain name, see [Use a domain with Caddy](https://natter.officialgamershub.com/host-caddy/#linux-with-systemd).

Natter 3.26.1 provides built-in encrypted hosting. Direct mode needs no domain, Caddy or separately installed certificate. It works with a reachable address on your local network or the internet. Members verify the server's key on first connection. Remote HTTP is not a supported replacement for HTTPS.

The guided Linux systemd setup creates `/var/lib/natter/instance/NatterServer.toml` and manages the Node.js and PostgreSQL installation. The archive launcher also supports manual setup, local checks and migration of older configurations.

## Direct IP with guided setup

The guided installer supports Ubuntu 24.04 and 26.04, Debian 12 and 13, and Fedora 43, 44 and 45 on x64 with systemd.

1. **Download** the [setup script](https://natter.officialgamershub.com/setup/install-linux.sh).
2. **Install** by running `sudo bash install-linux.sh` from your download folder. Choose **Linux with systemd** or **Docker Compose**, name your server, confirm the address your group will use, then type **yes**. Natter sets up its own encrypted connection.
3. **Join** in Natter using **Connect** and the address printed by setup. Choose **Advanced → Set up as the server owner** and enter your one-time owner code. Compare the fingerprint in the server startup output before choosing **Trust server**.

Share the join address or create an invitation after you claim the server. A new guest joining by IP keeps the first server key their app sees. An invitation verifies the expected key on the first join. Keep the owner code private. If friends connect from another network, follow [Allow connections](#allow-connections). Run setup with `--advanced` to choose custom ports or update preferences.

The server configuration for a current guided native installation is `/var/lib/natter/instance/NatterServer.toml`. Older installations can still have `/etc/natter/natter.env`. The installer keeps its Node.js runtime under `/opt/natter-node`. On Fedora, Natter connects to PostgreSQL through the local Unix socket as the `natter` service user.

## Domain HTTPS with guided setup

This option is for a public DNS name with a publicly trusted certificate. Direct hosting is sufficient for ordinary Natter connections. For a hostname with Natter's own certificate, see the [domain guide](https://natter.officialgamershub.com/host-caddy/#use-a-hostname-with-natters-own-certificate).

Run setup with `--advanced`, select **advanced public-domain HTTPS**, then enter a public DNS hostname such as `voice.example.org`, without a URL scheme, port or path. Enter the reachable media address separately. Point every A/AAAA record at this host and allow/forward TCP **80** and **443** plus your media port (TCP and UDP, **44444** by default). Remove stale AAAA records. The installer does not change DNS, router forwarding or an existing proxy installation.

Guided setup installs its pinned Caddy runtime as the `natter-https` systemd service. Natter's backend stays on private loopback. Share the full **`https://voice.example.org`** address once public certificate issuance succeeds. Caddy renews automatically while the service and ports remain available. Preserve `/var/lib/natter/tls/caddy`, including its certificate keys, and the protected generated configuration when backing up.

If setup reports that trusted HTTPS is not ready, fix DNS/ports and inspect `sudo journalctl -u natter-https -n 60 --no-pager`. Then run the existing guided script in retry mode:

```sh
sudo bash install-linux.sh --resume-https native
```

This rechecks the saved domain setup rather than reinstalling Natter. There is no insecure HTTP fallback. Direct-IP mode continues to use Natter's automatically renewed private certificate and the client's **Trust server** prompt.

## Direct IP with the Linux archive

For manual installation on Ubuntu or Debian, install Node.js 24 LTS system-wide, PostgreSQL and curl. Check `node --version`. Download the current Linux x64 server archive from [Downloads](https://natter.officialgamershub.com/downloads/#server). Verify the checksum from the Natter website before extraction.

```sh
version=3.26.1
asset="Natter-Server-${version}-linux-x64.tar.gz"
curl -fSLO "https://github.com/daneleo35/Natter/releases/download/v${version}/$asset"
curl -fSLO "https://natter.officialgamershub.com/release-metadata/$asset.sha256"
sha256sum -c "$asset.sha256"
sudo adduser --system --group --home /var/lib/natter natter
sudo install -d -m 0755 /opt/natter
sudo install -d -o natter -g natter -m 0700 /var/lib/natter/instance
sudo tar -xzf "$asset" -C /opt/natter --strip-components=1
sudo -u postgres createuser --pwprompt natter
sudo -u postgres createdb --owner=natter natter
```

Create a private database connection file accessible only to the Natter service user. Enter your actual database URL and percent-encode any special password characters.

```sh
sudo install -o natter -g natter -m 0600 /dev/null /var/lib/natter/instance/postgres-connection.txt
sudo -u natter nano /var/lib/natter/instance/postgres-connection.txt
```

For example, enter `postgresql://natter:YOUR_PASSWORD@127.0.0.1:5432/natter` on one line. From the extracted folder, initialise and check the instance:

```sh
cd /opt/natter
sudo -u natter ./start-server.sh setup --instance /var/lib/natter/instance --name "Friday Crew" --database-file /var/lib/natter/instance/postgres-connection.txt
sudo -u natter ./start-server.sh doctor --instance /var/lib/natter/instance
```

New internet-facing instances can include `--hosting internet --address YOUR_PUBLIC_IP` or the exact DNS hostname in the setup command. Natter creates and renews its own certificate. The same instance directory must be used on each launch. For a specific LAN adapter, set `Network.BindAddress` and `Security.CertificateAddress` to the correct interface IP.

## Start and check logs

Create `/etc/systemd/system/natter.service` using `sudoedit`. The instance remains separate from the extracted binaries.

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
ExecStart=/opt/natter/start-server.sh start --instance /var/lib/natter/instance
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
```

Find the owner code and direct join address in the log. Share the address with members, and ask them to verify the server fingerprint if prompted.

## Allow connections

Allow TCP **3090** and TCP and UDP **44444** in your firewall, or use the ports chosen during setup. For a LAN-only server, limit access to your local network. If players connect from the internet through a router, forward those ports. Keep PostgreSQL private.

For guided **domain** mode, expose TCP **80/443** instead of the backend API port. Keep the media ports reachable independently; HTTPS alone does not carry ordinary voice/media traffic.

If firewalld is active, run `sudo firewall-cmd --get-active-zones` and find the zone for the interface players connect through. Replace `public` below with that zone. Replace the port numbers if you changed them during setup.

```sh
sudo firewall-cmd --permanent --zone=public --add-port=3090/tcp --add-port=44444/tcp --add-port=44444/udp
sudo firewall-cmd --reload
```

## Claim ownership and test

1. In Natter’s **Browse servers**, enter the join address. Under **Connection method**, choose **Claim server ownership** and enter the code from setup or the journal. Choose **Trust server** when prompted. You can compare the key fingerprint in the prompt with the one in the journal. Check for **Manage virtual server**.
2. Join from a second computer and open the same channel. Send a test message and confirm you can hear each other both ways.

## List your server publicly

To list an internet-reachable server, sign in as its owner and open **Manage virtual server → Host**. Tick **Public server** and choose **Apply**. For built-in HTTPS, the directory detects your public IP and lists the name and address once it verifies reachability. Clear **Public server** and apply to remove the listing. [Public directory requirements](https://github.com/daneleo35/Natter/wiki/Manage-a-community#list-your-server-publicly)

## Restart and read logs

The service starts after a reboot. When the host comes back, run `systemctl is-active natter` and repeat the connection check for your setup. Use these commands after config changes and when checking the logs.

```sh
sudo systemctl restart natter
sudo journalctl -u natter -f
```

## Back up

Stop Natter for a consistent copy of the database and uploads. Store the backup off the host in a private location. The protected instance data contains database credentials. The following example applies to the fresh manual TOML installation above, where all instance data is under `/var/lib/natter/instance`.

```sh
backup="$HOME/natter-backup-$(date +%F-%H%M%S)"
install -d -m 0700 "$backup"
sudo systemctl stop natter
sudo -u postgres pg_dump -Fc natter > "$backup/natter.dump"
sudo tar -czf "$backup/files-and-config.tar.gz" -C / \
  var/lib/natter/instance
sudo systemctl start natter
```

For the default Linux guided systemd installation, back up `/var/lib/natter` and `/etc/natter` together with the PostgreSQL dump, instead of the smaller instance-only archive. Those directories include the instance, existing files, TLS identity and updater configuration. A migrated or custom instance may reference external upload or certificate directories; include those actual paths. Keep the private key with your backup. Restoring it lets members reconnect with the key they already trust.

## Update

The guided updater can run in notification mode. Owners can check the latest release in **Server actions → Manage virtual server → Host → Server updates**. Choose **Update now → Install and restart** to have the host download the release, disconnect members, back up and restart. **Update when empty** lets everyone finish their session. On the host, run `sudo natter-update status` to see the result or `sudo natter-update mode auto` to opt into future idle-only updates.

For the manual systemd installation above, use the archive procedure below. Older or customised installations should first review migration and their actual service, database and storage configuration.

Check both backup files first. Read the release notes and download the new x64 archive from GitHub and its matching SHA-256 from the Natter website release-metadata directory. Run these commands from your download directory. Replace `VERSION`. Keep the previous installation until health, chat, uploads and voice pass.

```sh
sha256sum -c Natter-Server-VERSION-linux-x64.tar.gz.sha256
sudo mkdir /opt/natter-next
sudo tar -xzf Natter-Server-VERSION-linux-x64.tar.gz -C /opt/natter-next --strip-components=1
sudo test ! -e /opt/natter-previous
sudo systemctl stop natter
sudo mv /opt/natter /opt/natter-previous
sudo mv /opt/natter-next /opt/natter
sudo systemctl start natter
sudo journalctl -u natter -n 30 --no-pager
```

For manual TOML installations, keep the same separate instance directory in the service command. For older environment-based installations, preview migration with start-server.sh migrate --preview before changing the service; retain the original working directory/configuration and persistent paths. Repeat the Natter connection check from a second computer. If the new version migrated the database, use the pre-update database backup before rolling back to the old binary. Practise restoring the dump and file archive into a separate test instance before relying on a backup.

[Read this guide on the Natter website](https://natter.officialgamershub.com/host-linux/).

## Managed hosting and protected connections

For provider-managed packages, see [Hosting Provider Mode](Hosting-Provider-Mode). Use a compatible server build and keep the provider policy outside customer-managed data. See [End-to-end encryption](End-to-end-encryption) for automatic protection of calls and conversations on compatible servers.
