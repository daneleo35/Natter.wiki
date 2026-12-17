# Use a domain with Caddy

The normal Natter server can host its own encrypted connection. You do not need Caddy, a website, a purchased certificate or even a DNS name to host by IP. Ordinary Natter connections use HTTPS automatically. This guide covers the optional use of a public hostname and a publicly trusted HTTPS certificate. Caddy obtains and renews that certificate automatically. Natter still handles voice and screen sharing on its separate media port (**44444** by default).

For a fresh installation, the [Windows](Host-on-Windows-Guided#domain-https-with-guided-setup), [Linux systemd](https://natter.officialgamershub.com/host-linux/#domain-https-with-guided-setup) and [Docker](https://natter.officialgamershub.com/host-docker/#domain-https-with-guided-setup) guided installers offer **domain** mode. Enter a hostname without `https://`, a port or a path. Share the resulting full **`https://voice.example.org`** URL once setup's certificate check passes.

Direct-IP setup remains encrypted, using Natter's own certificate and the client's **Trust server** prompt. It does not obtain a public certificate for your domain. Existing manual proxy installations are not changed by guided setup; use the deliberate configuration below.

## Use a hostname with Natter's own certificate

For a fresh manual Windows or Linux server, point your DNS hostname at the reachable server address. Add `--hosting internet --address voice.example.org` to the archive launcher's `setup` command, as described in the [Windows](Host-on-Windows-Manual) and [Linux](https://natter.officialgamershub.com/host-linux/#direct-ip-with-the-linux-archive) guides. This uses native direct HTTPS on the selected connection port, commonly 3090. Open TCP 3090 and TCP/UDP 44444, or your configured ports, and share `voice.example.org:3090`. Members verify the fingerprint shown in the app with the one printed by the server. Ports 80 and 443 are needed only if your chosen public certificate or proxy configuration requires them.

Existing reverse-proxy installations should keep their configuration and keys when upgrading. Switching them to direct hosting is a separate migration that must preserve the database, data and trusted identity.

## DNS, ports and pending certificates

- Point every DNS A/AAAA record at the server. Remove stale AAAA records; use DNS-only records if a CDN proxy blocks certificate validation or direct media.
- Allow and, where needed, forward TCP **80** and **443** to Caddy. Keep them available for renewal. Do not replace another service already using those ports without reviewing that host's configuration.
- Allow the configured media port in both TCP and UDP. The examples use **44444**; use your actual port. HTTPS working does not prove voice/media reachability.
- Keep PostgreSQL and Natter's backend API private. The examples use loopback **3090** for the backend.

If DNS or certificate issuance is unavailable, leave the service's private keys and configuration intact. Caddy retries automatically. Inspect its logs and fix DNS/firewall/router forwarding; do not disable certificate verification or expose the backend as an HTTP workaround. The guided installers print retry instructions. Their local HTTPS check verifies the certificate and backend, but another network must still be able to reach your public ports.

## Linux with systemd

For a fresh installation with a publicly trusted certificate, use [guided Linux domain setup](https://natter.officialgamershub.com/host-linux/#domain-https-with-guided-setup). The following manual procedure is for an existing server that still uses the legacy `natter.env` configuration. If your server uses `NatterServer.toml`, keep the current configuration and use its matching guided or documented proxy migration procedure rather than creating a second environment file. For legacy configurations, [install Caddy](https://caddyserver.com/docs/install) and create one random shared proxy proof token:

```sh
openssl rand -hex 32
```

Keep the token private. Put the same generated value in `API_PROXY_TOKEN` in `/etc/natter/natter.env` and in the Caddy header below. Protect both files from other users. Replace the example hostname and token; use your configured backend port.

```caddyfile
voice.example.org {
    tls {
        reuse_private_keys
    }
    reverse_proxy 127.0.0.1:3090 {
        header_up X-Boys-Hub-Proxy REPLACE_WITH_THE_SAME_64_HEX_TOKEN
    }
}
```

In `/etc/natter/natter.env`, remove `API_TLS_IP` and `API_TLS_HOST`, and set:

```dotenv
API_BIND=127.0.0.1
PORT=3090
TRUST_PROXY=true
API_PROXY_IP=127.0.0.1
API_PROXY_TOKEN=REPLACE_WITH_THE_SAME_64_HEX_TOKEN
NATTER_PUBLIC_URL=https://voice.example.org
MEDIA_BIND=0.0.0.0
MEDIA_PUBLIC_ADDRESS=voice.example.org
MEDIA_PORT=44444
```

The media hostname must resolve directly to the reachable server. An IPv6 installation needs a matching media listener/address and reachable IPv6 ports; do not copy the IPv4 wildcard blindly. Keep the existing Caddy certificate storage and service account. `reuse_private_keys` preserves Natter's remembered server-key identity during certificate renewal.

Validate your edited Caddy configuration, then reload that service and restart Natter:

```sh
sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
sudo systemctl reload caddy
sudo systemctl restart natter
```

For a newly installed Caddy service that is not running yet, use `sudo systemctl enable --now caddy` instead of reload. These steps deliberately configure a manual installation; Natter's updater does not convert an existing proxy setup for you.

## Windows ZIP

For a fresh server, use the [guided Windows domain setup](Host-on-Windows-Guided#domain-https-with-guided-setup) if you need a publicly trusted certificate. The following manual proxy steps apply to legacy Windows ZIP installations that still use `.env`. Point the domain at the server and open/forward TCP 80/443 plus the media port. Keep the backend and PostgreSQL private.

Download [Caddy for Windows](https://caddyserver.com/download) and keep its executable, config and certificate storage in a dedicated protected location. In a terminal with your installed Node.js, generate a token:

```powershell
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

Use the same token in Natter's `.env` and the Caddyfile shown in the Linux section. Apply those loopback/proxy settings to `.env`, removing both direct-certificate settings. Set the media bind/address for your network. Keep the token and certificate keys private.

From the Caddy folder, start it and keep the process running:

```powershell
.\caddy.exe run --config .\Caddyfile --adapter caddyfile
```

Restart Natter with `.\start-server.cmd`. For automatic startup, use the domain option in a fresh guided installation or deliberately manage your existing Caddy service; this manual ZIP command alone does not install a background service.

## Docker Compose

For a **fresh** manual domain project, install Docker Engine, Compose, `curl`, `openssl` and `sha256sum`. This recipe uses IPv4 media. Guided IPv6 hosting is available through systemd; Docker IPv6 still requires its own reviewed host-network configuration.

The current Compose files use a shared PostgreSQL socket. Keep your current configuration and volumes when upgrading an existing server.

Download the domain files:

```sh
mkdir -p "$HOME/natter-docker-domain"
cd "$HOME/natter-docker-domain"
files=https://officialgamershub.com/Natter/docker-setup
for file in compose.yaml Dockerfile Caddyfile postgres-init.sh postgres-hba.conf; do
  curl -fsS "$files/$file" -o "$file" || exit 1
done
curl -fsS "$files/dockerignore.txt" -o .dockerignore
chmod 0755 postgres-init.sh
```

Choose the Linux x64 server version under [Natter Server](https://natter.officialgamershub.com/downloads/#server). Replace `X.Y.Z` and verify the archive:

```sh
version=X.Y.Z
asset="Natter-Server-${version}-linux-x64.tar.gz"
release="https://github.com/daneleo35/Natter/releases/download/v${version}"
curl -fSLO "$release/$asset"
curl -fSLO "https://natter.officialgamershub.com/release-metadata/$asset.sha256"
sha256sum -c "$asset.sha256"
```

After **OK**, create `.env` once. Replace `voice.example.org` and the media address `192.0.2.10` with your real values. The public hostname and reachable media address are separate settings. The pinned Caddy image is the same reviewed version used by guided setup.

```sh
(
  umask 077
  set -C
  printf 'NATTER_VERSION=%s\nNATTER_HOST=%s\nNATTER_HTTPS_HOST=%s\nNATTER_API_PORT=3090\nNATTER_MEDIA_PORT=44444\nPOSTGRES_ADMIN_PASSWORD=%s\nNATTER_DB_PASSWORD=%s\nNATTER_PROXY_TOKEN=%s\nNATTER_CADDY_IMAGE=%s\n' \
    "$version" 192.0.2.10 voice.example.org \
    "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" \
    'caddy:2.11.9-alpine@sha256:003a97808e781aa9f7e75cc2f43d34d461099031faf5e20faefb9f61126836f0' > .env
)
docker compose up -d --build
docker compose ps
docker compose logs --tail=80 app caddy
```

Allow TCP **80/443** and your chosen TCP/UDP media port. Caddy shares the app's network namespace and reaches its private loopback API; no backend API or database port should be published. The app's internal health check can pass before Caddy has obtained the public certificate.

For an **existing** manual Compose project, keep its directory, project name, `.env`, passwords, proxy proof token and persistent volume names. The template's manual defaults preserve the `natter` project and `natter_caddy-data` certificate volume; do not rename them to the fresh guided project's `natter-guided` / `natter-guided_tls`. If you previously used custom names, retain those through `NATTER_PROJECT_NAME` and `NATTER_TLS_VOLUME` or your existing Compose configuration. An older `caddy-config` volume is not a reason to delete data. Review any missing new environment keys against your actual configuration; regenerating `.env` is not an update procedure.

## Claim ownership and check reachability

Enter **`https://voice.example.org`** in Natter's **Browse servers**, choose **Claim server ownership** and enter the one-time code from the app log. Keep that code private. A valid public certificate normally needs no private-key trust override. Stop and investigate any certificate error rather than accepting a different identity.

Join from another network/client and test a message and two-way voice. For Docker, inspect:

```sh
docker compose logs --tail=80 app caddy
```

Use your full public `https://voice.example.org/health` URL with normal certificate validation. A local check is not proof of router forwarding or external media connectivity.

## List your server publicly

Guided domain setup sets `NATTER_PUBLIC_URL` to the full HTTPS address. On a manual native install, set it in the server environment; with manual Compose, add it under the app's environment if your reviewed template does not already derive it from `NATTER_HTTPS_HOST`. Restart/recreate only your existing app configuration. Then use **Manage virtual server → Host → Public server → Apply**. The directory verifies the address before listing it.

## Back up and update the domain setup

Keep the database, uploads, private `.env`/proxy token, Caddyfile and certificate storage together in an off-host private backup. For Compose, preserve the actual database/files/certificate volumes belonging to your existing project. Stop Caddy before copying its data, and stop Natter before the database/uploads backup. Use your existing project name and backup procedure; do not delete/recreate volumes as part of an update.

For manual Compose, verify the new Natter archive and checksum, change only `NATTER_VERSION`, then rebuild the app in the same project. Caddy shares the app network namespace, so recreate Caddy with the new app while keeping its data volume:

```sh
docker compose stop caddy app
docker compose rm -f caddy
docker compose up -d --build app caddy
docker compose ps
docker compose logs --tail=50 app caddy
```

Keep old archives and backups until sign-in, uploads and two-way voice pass. A database migration may require restoring the backup before rolling back. Changing Caddy versions is a separate reviewed runtime update; do not discard its stored private keys to force renewal.

[Read this guide on the Natter website](https://natter.officialgamershub.com/host-caddy/).
