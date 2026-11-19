# Host with Docker

Run Natter, PostgreSQL and Caddy on a Linux x64 host using Docker Compose. This setup builds an image from the published Linux server archive.

## Guided setup

Choose **Docker Compose** in the Ubuntu installer for a server reachable by IP. Setup installs Docker and Compose if needed, creates the database, starts Natter and prints the owner code. The manual steps below use a domain and Caddy. [Docker guided setup](https://officialgamershub.com/Natter/host-docker/#guided-setup)

To [list the server publicly](Manage-a-community#list-your-server-publicly), enable **Public server** in Natter. For the manual Caddy setup, set `NATTER_PUBLIC_URL` under the Compose `app` service’s `environment` to your HTTPS address and run `docker compose up -d` first.

For a guided installation, run `sudo docker compose --project-directory /opt/natter-docker ps` to check that the app and database are healthy. Keep the project’s `.env` and its database, files and TLS data when updating or backing up. [Guided Docker backup](https://officialgamershub.com/Natter/host-docker/#back-up-guided-docker) · [Guided Docker updates](https://officialgamershub.com/Natter/host-docker/#update-guided-docker)

## Prepare the host

- Install [Docker Engine and the Compose plugin](https://docs.docker.com/engine/install/ubuntu/) for your Linux host. Check with `docker compose version`. Install `curl` and `openssl` if they’re missing.
- Point a DNS name at the host’s public IPv4 address. Use a direct DNS record so clients can reach both HTTPS and voice traffic.
- Make sure TCP **80** and **443** are free for Caddy. Allow those ports and TCP/UDP **44444** through your host, router and cloud firewalls as applicable. Configure Docker’s published-port filtering if your host firewall does not cover it. The Natter API and PostgreSQL ports stay private.
- For a host with an existing HTTPS proxy already on ports 80 and 443, see [Host on Linux](https://officialgamershub.com/Natter/host-linux/#put-the-server-online).

## Download the Compose files

```sh
mkdir -p "$HOME/natter-docker"
cd "$HOME/natter-docker"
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

## Configure and start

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

## Claim ownership and test

Find the one-time owner code in the app logs. Open your server’s HTTPS address in Natter’s **Browse servers**, choose **Claim server ownership** under **Connection method** and enter that code. Keep the code private.

Ask someone on a second client to join the same channel. Confirm they can read a test message and hear you both ways. Use the logs and health command if the connection fails.

```sh
docker compose logs -f app caddy
```

```sh
docker compose exec app node -e 'fetch("http://127.0.0.1:3090/health").then(r => r.text()).then(console.log)'
```

The app should report `"status":"ok"` and `"media":true`. If sign-in works but voice doesn’t, check that both TCP and UDP **44444** reach the host and that `NATTER_HOST` resolves directly to it. Containers restart when Docker starts after a reboot, unless they were manually stopped.

## Back up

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

## Update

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
