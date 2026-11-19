# Use a domain with Caddy

Use this optional setup when you want players to join at a hostname such as `voice.example.org`. Caddy manages the HTTPS certificate. Natter handles voice and screen sharing directly on port **44444** by default.

Choose the path for your host. [Linux with systemd](#linux-with-systemd) · [Windows ZIP](#windows-zip) · [Docker Compose](#docker-compose)

## Linux with systemd

Set up Natter first using [Host on Linux](https://officialgamershub.com/Natter/host-linux/). Point a DNS name at your host and [install Caddy](https://caddyserver.com/docs/install). Add the following to `/etc/caddy/Caddyfile`. Replace the hostname and use the port configured in Natter.

```caddyfile
voice.example.org {
    reverse_proxy 127.0.0.1:3090
}
```

If Caddy is already running, run `sudo systemctl reload caddy`. To start it now and after reboot, run `sudo systemctl enable --now caddy`.

In `/etc/natter/natter.env`, remove `API_TLS_IP`, set `API_BIND=127.0.0.1` and add `TRUST_PROXY=true` for the local proxy. For the IPv4 example, set `MEDIA_BIND=0.0.0.0` and `MEDIA_PUBLIC_ADDRESS=voice.example.org`, then restart Natter with `sudo systemctl restart natter`. Use a hostname that resolves directly to the server for media. Apply the following rules to the host firewall and any router or cloud firewall in front of it.

- **TCP 443** to the HTTPS proxy, for sign-in, messages and signalling. The Caddy example also uses TCP 80 for certificate validation and HTTP redirects.
- **UDP and TCP 44444** directly to Natter for WebRTC media.
- **TCP 3090 and TCP 5432** stay on loopback, for the API and PostgreSQL respectively.
- **TURN** is optional for networks that block direct media. Use your TURN listener’s ports and set `TURN_URLS` and `TURN_SECRET` to match it.

Enter your domain’s HTTPS address in **Browse servers** and repeat the chat and two-way voice test from a second computer.

## Windows ZIP

Set up Natter first using the [Windows ZIP](https://officialgamershub.com/Natter/host-windows/#direct-ip-with-the-windows-zip).

1. Point a DNS name such as `voice.example.org` to your public IP.
2. In Windows Defender Firewall, allow TCP 80 and 443 and TCP/UDP 44444. Forward the same ports if you’re behind a router. Keep 3090 and 5432 private.
3. Download [Caddy for Windows](https://caddyserver.com/download) and put `caddy.exe` in its own folder. Create a file named `Caddyfile` there. Replace the hostname and use the port configured in Natter.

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

## Docker Compose

Use these steps for a fresh Docker Compose installation with a domain. This Compose configuration runs Caddy on ports **80** and **443** to manage the HTTPS certificate and forward connections to Natter. Media still connects directly to Natter on port **44444**.

- Install [Docker Engine and the Compose plugin](https://docs.docker.com/engine/install/) for your distro. Check with `docker compose version`. Install `curl` and `openssl` if they’re missing.
- Point a DNS name at the host’s public IPv4 address. Use a direct DNS record so clients can reach both HTTPS and voice traffic.
- Make sure TCP **80** and **443** are free for Caddy. Allow those ports and TCP/UDP **44444** through your host, router and cloud firewalls as applicable. Configure Docker’s published-port filtering if your host firewall does not cover it. The Natter API and PostgreSQL ports stay private.
- For a host with an existing HTTPS proxy already on ports 80 and 443, see [Linux with systemd](#linux-with-systemd).

## Download the domain Compose files

```sh
mkdir -p "$HOME/natter-docker-domain"
cd "$HOME/natter-docker-domain"
files=https://officialgamershub.com/Natter/docker-setup
for file in compose.yaml Dockerfile Caddyfile postgres-init.sh; do
  curl -fsS "$files/$file" -o "$file" || break
done
curl -fsS "$files/dockerignore.txt" -o .dockerignore
chmod 0755 postgres-init.sh
```

Check that all five files are present. Pick the Linux server version shown under [Natter Server](https://officialgamershub.com/Natter/downloads/#server) and replace `X.Y.Z` below with that version.

```sh
version=X.Y.Z
asset="Natter-Server-${version}-linux-x64.tar.gz"
release="https://github.com/daneleo35/Natter/releases/download/v${version}"
curl -fSLO "$release/$asset"
curl -fSLO "$release/$asset.sha256"
sha256sum -c "$asset.sha256"
```

Continue after the checksum reports **OK**.

## Start the domain setup

Generate the Compose environment file once, before the first launch. Replace `voice.example.org` with your DNS name. The passwords are generated as hex so they can be used in a database URL.

```sh
(
  umask 077
  set -C
  printf 'NATTER_VERSION=%s\nNATTER_HOST=%s\nPOSTGRES_ADMIN_PASSWORD=%s\nNATTER_DB_PASSWORD=%s\n' \
    "$version" voice.example.org "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" > .env
)
docker compose up -d --build
docker compose ps
docker compose logs --tail=80 app caddy
```

Edit `.env` if you want to add a display name such as `NATTER_NAME="Friday Crew"`. Keep the database passwords after the first launch. Changes to `.env` alone do not rotate passwords in an existing database.

## Claim ownership and test the domain setup

Find the one-time owner code in the app logs. Open your server’s HTTPS address in Natter’s **Browse servers**, choose **Claim server ownership** under **Connection method** and enter that code. Keep the code private.

Ask someone on a second client to join the same channel. Confirm they can read a test message and hear you both ways. Use the logs and health command if the connection fails.

```sh
docker compose logs -f app caddy
```

```sh
docker compose exec app node -e 'fetch("http://127.0.0.1:3090/health").then(r => r.text()).then(console.log)'
```

The app should report `"status":"ok"` and `"media":true`. If sign-in works but voice doesn’t, check that both TCP and UDP **44444** reach the host and that `NATTER_HOST` resolves directly to it. Containers restart when Docker starts after a reboot, unless they were manually stopped.

## List a server with a domain

Set `NATTER_PUBLIC_URL` to the server’s full HTTPS address, such as `https://voice.example.org`. On Linux, add it to `/etc/natter/natter.env` and restart Natter. With the Windows ZIP, add it to `.env` and restart Natter. With Docker, add it under the `app` service’s `environment` in `compose.yaml` and run `docker compose up -d`.

In Natter, open **Manage virtual server → Host**, tick **Public server** and choose **Apply**. The directory verifies the address before listing it.

## Back up the domain setup

Run these commands from the Compose directory. Copy the resulting backup off the host and keep it private because it contains `.env`. Stop Natter and Caddy before dumping the database and copying uploads.

```sh
backup="$HOME/natter-docker-$(date +%F-%H%M%S)"
install -d -m 0700 "$backup"
docker compose stop caddy app
docker compose exec -T db pg_dump -U postgres -d natter -Fc > "$backup/natter.dump"
docker compose run -T --rm --no-deps --entrypoint tar app -czf - -C /var/lib/natter files > "$backup/files.tar.gz"
cp .env compose.yaml Dockerfile .dockerignore Caddyfile postgres-init.sh "$backup/"
docker compose start app caddy
```

Check both archive files. Docker’s `database` and `files` volumes persist across container replacement.

## Update the domain setup

Back up first. Download and check the new Linux tar.gz and SHA-256 file as above. Change only `NATTER_VERSION` in `.env` to the new package version, then rebuild the app and recreate Caddy alongside it.

```sh
docker compose stop caddy app
docker compose rm -f caddy
docker compose up -d --build app caddy
docker compose ps
docker compose logs --tail=50 app caddy
```

Recheck sign-in and two-way voice. Keep the old archive and backup until the new version passes. A database migration may require restoring the backup before rolling back.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-caddy/).
