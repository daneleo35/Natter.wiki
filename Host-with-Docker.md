# Host with Docker

Run Natter and PostgreSQL on Linux x64 with Docker Compose. Start with direct IP hosting. Natter provides HTTPS itself, and players choose **Trust server** on their first connection.

Caddy is optional. Use the [domain setup](#optional-domain-setup-with-caddy) if you want a hostname and an automatically managed HTTPS certificate. If you’re on a different distro or Ubuntu version, use [manual Compose](#direct-ip-with-manual-compose) on a host that supports Docker.

## Direct IP with guided setup

On Ubuntu 24.04 or 26.04 x64, [download the setup script](https://officialgamershub.com/Natter/setup/install-linux.sh). Open a terminal in the download folder and run:

```sh
sudo bash install-linux.sh
```

Choose **1. Docker Compose**. Enter a server name and the IPv4 address players will use. Keep the default ports unless you need to change them. Type **yes** to start. Setup installs Docker Engine and Compose if needed, downloads the current Natter server, and starts Natter and PostgreSQL.

Use the IP and one-time owner code printed by setup. In **Browse servers**, choose **Claim server ownership** and then **Trust server** when prompted. Allow the HTTPS port (TCP **3090**) and the media port (TCP and UDP **44444**) through any firewall between the host and players. If players connect from the internet through a router, forward those ports to the host. Use the ports printed by setup if you changed the defaults. The database is only available to the Compose stack.

The guided project lives in `/opt/natter-docker`. To find the owner code again or check logs:

```sh
sudo docker compose --project-directory /opt/natter-docker logs --tail=50 app
```

Check that the **app** and **db** services are healthy before inviting people. Then try joining from another computer and test voice both ways.

```sh
sudo docker compose --project-directory /opt/natter-docker ps
```

## Direct IP with manual Compose

Install [Docker Engine and the Compose plugin](https://docs.docker.com/engine/install/) for your distro. Check with `docker compose version`. You also need `curl`, `openssl` and `sha256sum` on the host.

```sh
mkdir -p "$HOME/natter-docker"
cd "$HOME/natter-docker"
files=https://officialgamershub.com/Natter/docker-setup
curl -fsS "$files/compose.direct.yaml" -o compose.yaml
curl -fsS "$files/Dockerfile" -o Dockerfile
curl -fsS "$files/dockerignore.txt" -o .dockerignore
curl -fsS "$files/postgres-init.sh" -o postgres-init.sh
chmod 0755 postgres-init.sh
```

Choose the Linux x64 server version under [Natter Server](https://officialgamershub.com/Natter/downloads/#server). Replace `X.Y.Z` with that version.

```sh
version=X.Y.Z
asset="Natter-Server-${version}-linux-x64.tar.gz"
release="https://github.com/daneleo35/Natter/releases/download/v${version}"
curl -fSLO "$release/$asset"
curl -fSLO "$release/$asset.sha256"
sha256sum -c "$asset.sha256"
```

After the checksum reports **OK**, create `.env`. Replace `192.168.1.20` with the IPv4 address players will use.

```sh
(
  umask 077
  set -C
  printf 'NATTER_VERSION=%s\nNATTER_HOST=%s\nPOSTGRES_ADMIN_PASSWORD=%s\nNATTER_DB_PASSWORD=%s\n' \
    "$version" 192.168.1.20 "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" > .env
)
docker compose up -d --build --wait --wait-timeout 120
docker compose ps
docker compose logs --tail=50 app
```

Open TCP **3090** and TCP and UDP **44444** for the players who need to connect. If they connect from the internet through a router, forward those ports to the host. Keep PostgreSQL private.

Find the one-time owner code and `Natter direct join address` in the app logs. In **Browse servers**, enter the address, choose **Claim server ownership** and select **Trust server** when prompted. Join from a second computer and test chat and two-way voice. Docker restarts the containers after a reboot unless you stopped them manually.

## Back up direct IP hosting

Run these commands from the directory containing `compose.yaml`. For guided setup, open a root shell and run `cd /opt/natter-docker` first. The backup includes your database, uploaded files, TLS key and Compose configuration. Store the backup somewhere private off the server.

```sh
backup="$HOME/natter-backup-$(date +%F-%H%M%S)"
install -d -m 0700 "$backup"
docker compose stop app
docker compose exec -T db pg_dump -U postgres -d natter -Fc > "$backup/natter.dump"
docker compose run -T --rm --no-deps --entrypoint tar app -czf - -C /var/lib/natter files tls > "$backup/files-and-tls.tar.gz"
tar -czf "$backup/config.tar.gz" .env compose.yaml Dockerfile .dockerignore postgres-init.sh
docker compose start app
```

Check each archive and keep the private TLS key with the backup so the restored server uses the same key your members already trust.

## Update direct IP hosting

Back up first. Download the new Linux server archive and its SHA-256 from the [current GitHub release](https://github.com/daneleo35/Natter/releases/latest). Place both beside `compose.yaml`. For guided setup, use a root shell in `/opt/natter-docker`. Replace `VERSION` with the downloaded version and verify the archive from that directory.

```sh
sha256sum -c Natter-Server-VERSION-linux-x64.tar.gz.sha256
```

After the checksum passes, set `NATTER_VERSION=VERSION` in `.env`. Keep the rest of `.env` and the existing volumes. Rebuild and check the app.

```sh
docker compose up -d --build --wait --wait-timeout 120 app
docker compose logs --tail=50 app
```

Test sign-in, uploads and two-way voice from another computer. Keep the old archive and backup until the new version passes.

## List your server publicly

The owner can tick **Public server** under **Manage virtual server → Host** and choose **Apply**. A direct IP setup publishes its verified public address once the directory can reach it. For the domain setup, add `NATTER_PUBLIC_URL: https://voice.example.org` under the `app` service’s `environment` in `compose.yaml`, replacing the example address, and run `docker compose up -d` before enabling the listing. Clear the option and apply to unlist.

## Optional domain setup with Caddy

Use this setup for an address such as `voice.example.org`. This Compose configuration runs Caddy on ports **80** and **443** to manage the HTTPS certificate and forward connections to Natter. Media still connects directly to Natter on port **44444**.

- Install [Docker Engine and the Compose plugin](https://docs.docker.com/engine/install/ubuntu/) for your Linux host. Check with `docker compose version`. Install `curl` and `openssl` if they’re missing.
- Point a DNS name at the host’s public IPv4 address. Use a direct DNS record so clients can reach both HTTPS and voice traffic.
- Make sure TCP **80** and **443** are free for Caddy. Allow those ports and TCP/UDP **44444** through your host, router and cloud firewalls as applicable. Configure Docker’s published-port filtering if your host firewall does not cover it. The Natter API and PostgreSQL ports stay private.
- For a host with an existing HTTPS proxy already on ports 80 and 443, see [the Linux guide’s domain setup](https://officialgamershub.com/Natter/host-linux/#optional-domain-setup-with-an-https-proxy).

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

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-docker/).
