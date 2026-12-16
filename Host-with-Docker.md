# Host with Docker

Run Natter and PostgreSQL on Linux x64 with Docker Compose. Choose [guided setup](#direct-ip-with-guided-setup) or [manual Compose](#direct-ip-with-manual-compose). Both can use Natter’s built-in encryption without a separate web server, certificate setup, or domain. Players choose **Trust server** on their first connection.

Caddy is optional. For a hostname and an automatically managed HTTPS certificate, see [Use a domain with Caddy](https://officialgamershub.com/Natter/host-caddy/#docker-compose).

## Direct IP with guided setup

The guided installer supports Ubuntu 24.04 and 26.04, Debian 12 and 13, and Fedora 43, 44 and 45 on x64 with systemd. On Debian 12, install [Docker Engine with the Compose and Buildx plugins](https://docs.docker.com/engine/install/debian/) first. On the other listed distros, setup can install the Docker packages for you.

[Download the Linux setup bundle](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Server-Setup-linux-x64.tar.gz), extract it, and open a terminal in the extracted `Natter-Server-Setup-linux` directory.

```sh
sudo bash install-linux.sh
```

Choose **1. Docker Compose**. Enter a server name and the IPv4 address players will use. Press Enter to accept the suggested ports, then type **yes** to start Natter and PostgreSQL.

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

On a guided host running 3.0 or later, use the [owner update controls](Update-a-Natter-server). Use the manual procedure below for the first upgrade from 2.4.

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

The owner can tick **Public server** under **Manage virtual server → Host** and choose **Apply**. The directory lists the server at its public IP once it verifies reachability. Clear the option and apply to remove the listing.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-docker/).
