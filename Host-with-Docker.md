# Host with Docker

Direct hosting uses the HTTPS certificate that Natter creates and renews itself. The direct Compose project needs no Caddy container, domain name or separate certificate. Use the reachable IPv4 address and the connection/media ports. Choose the optional domain mode only when you want a publicly trusted certificate.

Run Natter and PostgreSQL on Linux x64 with Docker Compose. Choose [guided setup](#direct-ip-with-guided-setup) or [manual Compose](#direct-ip-with-manual-compose). Direct-IP mode uses Natter's encrypted certificate and a first-connection **Trust server** prompt. Guided setup also offers **domain** mode with a publicly trusted, automatically renewed certificate.

Caddy is optional. For a hostname and an automatically managed HTTPS certificate, see [Use a domain with Caddy](https://natter.officialgamershub.com/host-caddy/#docker-compose).

## Direct IP with guided setup

The guided installer supports Ubuntu 24.04 and 26.04, Debian 12 and 13, and Fedora 43, 44 and 45 on x64 with systemd. On Debian 12, install [Docker Engine with the Compose and Buildx plugins](https://docs.docker.com/engine/install/debian/) first. On the other listed distros, setup can install the Docker packages for you.

[Download the setup script](https://natter.officialgamershub.com/setup/install-linux.sh) and run it from your download folder.

```sh
sudo bash install-linux.sh
```

Choose **1. Docker Compose**, enter a server name and enter the reachable IPv4 address players will use. Direct encrypted hosting is the default; you can select automatic encryption in advanced setup. Press Enter to accept the suggested ports, then type **yes** to start Natter and PostgreSQL. Guided Docker uses IPv4; for guided unicast IPv6 hosting, use the systemd option until Docker IPv6 networking is explicitly supported for your host.

Use the IP and one-time owner code printed by setup. In **Browse servers**, choose **Claim server ownership** and then **Trust server** when prompted. Allow the HTTPS port (TCP **3090**) and the media port (TCP and UDP **44444**) through any firewall between the host and players. If players connect from the internet through a router, forward those ports to the host. Use the ports printed by setup if you changed the defaults. The database is only available to the Compose stack.

The guided project lives in `/opt/natter-docker`. To find the owner code again or check logs:

```sh
sudo docker compose --project-directory /opt/natter-docker logs --tail=50 app
```

Check that the **app** and **db** services are healthy before inviting people. Then try joining from another computer and test voice both ways.

```sh
sudo docker compose --project-directory /opt/natter-docker ps
```

## Domain HTTPS with guided setup

Run setup with `--advanced`, choose **advanced public-domain HTTPS** at the connection setup prompt and enter a public DNS hostname such as `voice.example.org`. Supply the reachable media address separately. Every A/AAAA record must reach the host; remove stale AAAA records and use DNS-only records if a CDN proxy prevents certificate issuance or media connections. Allow/forward TCP **80/443** and your selected TCP/UDP media port. The backend API and database stay private.

The generated project adds a digest-pinned Caddy container and keeps certificate data in its persistent `tls` volume. Share the full **`https://voice.example.org`** URL once certificate validation succeeds. Keep the project `.env`, Caddyfile, database/uploads and TLS data private and backed up; replacing containers must retain these volumes. Caddy renews automatically while the container, DNS and ports are available.

If setup reports trusted HTTPS is not ready, inspect the same project's Caddy logs and correct DNS/ports:

```sh
sudo docker compose --project-directory /opt/natter-docker logs --tail=80 caddy
sudo bash install-linux.sh --resume-https docker
```

The retry uses the saved guided project without reinitialising the database. It does not fall back to public HTTP. An existing proxy on 80/443 is not replaced; use the [manual domain guide](https://natter.officialgamershub.com/host-caddy/) to deliberately configure that installation.

The direct-IP backup commands below archive the app's own TLS directory. A domain installation instead needs the Caddy certificate volume as well; follow [domain backup and update guidance](https://natter.officialgamershub.com/host-caddy/#back-up-and-update-the-domain-setup) and preserve the existing project's actual volume names.

## Direct IP with manual Compose

Install [Docker Engine and the Compose plugin](https://docs.docker.com/engine/install/) for your distro. Check with `docker compose version`. You also need `curl`, `openssl` and `sha256sum` on the host.

The current Compose template uses a shared PostgreSQL socket. Existing hosts should back up their data and keep their actual Compose project and volume names when updating.

```sh
mkdir -p "$HOME/natter-docker"
cd "$HOME/natter-docker"
files=https://officialgamershub.com/Natter/docker-setup
curl -fsS "$files/compose.direct.yaml" -o compose.yaml
curl -fsS "$files/Dockerfile" -o Dockerfile
curl -fsS "$files/dockerignore.txt" -o .dockerignore
curl -fsS "$files/postgres-init.sh" -o postgres-init.sh
curl -fsS "$files/postgres-hba.conf" -o postgres-hba.conf
chmod 0755 postgres-init.sh
```

Choose the current Linux x64 server version under [Natter Server](https://natter.officialgamershub.com/downloads/#server). Replace `X.Y.Z` with that version. The VPS provides checksums for the current release.

```sh
version=X.Y.Z
asset="Natter-Server-${version}-linux-x64.tar.gz"
release="https://github.com/daneleo35/Natter/releases/download/v${version}"
curl -fSLO "$release/$asset"
curl -fSLO "https://natter.officialgamershub.com/release-metadata/$asset.sha256"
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
docker compose exec -T --user postgres db pg_dump -U postgres -d natter -Fc > "$backup/natter.dump"
docker compose run -T --rm --no-deps --entrypoint tar app -czf - -C /var/lib/natter files tls > "$backup/files-and-tls.tar.gz"
tar -czf "$backup/config.tar.gz" .env compose.yaml Dockerfile .dockerignore postgres-init.sh postgres-hba.conf
docker compose start app
```

Check each archive and keep the private TLS key with the backup so the restored server uses the same key your members already trust.

## Update direct IP hosting

With the updated guided server updater, owners can open **Server actions → Manage virtual server → Host → Server updates**. **Update now → Install and restart** asks the host to build and verify the new image, back up and restart the app. **Update when empty** queues the same release until everyone leaves. The updater runs on the Docker host and keeps PostgreSQL and the persistent volumes. Run `sudo natter-update status` on the host to inspect the result. Manual Compose installations can follow the procedure below.

Back up first. Download the new Linux server archive from the [current GitHub release](https://github.com/daneleo35/Natter/releases/latest) and its matching SHA-256 from the Natter website at `https://natter.officialgamershub.com/release-metadata/Natter-Server-VERSION-linux-x64.tar.gz.sha256`. Place both beside `compose.yaml`. For guided setup, use a root shell in `/opt/natter-docker`. Replace `VERSION` with the downloaded version and verify the archive from that directory.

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

[Read this guide on the Natter website](https://natter.officialgamershub.com/host-docker/).

## Managed hosting and protected connections

For provider-managed packages, see [Hosting Provider Mode](Hosting-Provider-Mode). Use a compatible server build and keep the provider policy outside customer-managed data. See [End-to-end encryption](End-to-end-encryption) for automatic protection of calls and conversations on compatible servers.
