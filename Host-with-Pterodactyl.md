# Host on Pterodactyl

With Natter's direct egg, guests use the node's public IP and assigned port. Natter manages the HTTPS certificate and encrypted connection itself, so Caddy and a public certificate are optional. Use a separate PostgreSQL database for each server.

## Download and build the image

Download the [egg](https://raw.githubusercontent.com/wiki/daneleo35/Natter/pterodactyl/egg-natter-direct.json). On the Wings node, create a clean build directory and download the image recipe and public Linux server archive.

```sh
mkdir natter-wings && cd natter-wings
wiki=https://raw.githubusercontent.com/wiki/daneleo35/Natter/pterodactyl
release=https://github.com/daneleo35/Natter/releases/download/v3.26.1
archive=Natter-Server-3.26.1-linux-x64.tar.gz
curl -fsSLO "$wiki/Dockerfile.public"
curl -fsSLO "$wiki/public-entrypoint.sh"
curl -fsSLO "$release/$archive"
curl -fsSLO "https://natter.officialgamershub.com/release-metadata/$archive.sha256"
sha256sum -c "$archive.sha256" &&
cp "$archive" natter-server-linux-x64.tar.gz &&
docker build -f Dockerfile.public -t natter/public-wings:3.26.1 \
  --build-arg NATTER_ARCHIVE_SHA256="$(sha256sum "$archive" | cut -d ' ' -f 1)" .
```

## Install and start

1. In the Pterodactyl admin panel, import the egg, update its local Docker image name to `~natter/public-wings:3.26.1`, and create a server using the Wings node where you built the image. Keep the local image tag aligned with the archive you built.
2. Assign the primary allocation for the Natter connection and a separate media allocation. Open the primary port on TCP and the media port on both TCP and UDP.
3. In Startup, enter the node's public IPv4 address, the media allocation, and the server's dedicated PostgreSQL connection URL. Use certificate verification when PostgreSQL is on another host. Keep **Hosting mode** and **Provider policy path** blank for the public archive.
4. Start the server and copy the one-time owner code from the console. In Natter, open **Connect**, enter the public IP and primary port, and choose **Advanced → Set up as the server owner**. Compare the fingerprint from the server log if prompted.

## Invite your group

Share the address as `IP:port`, or create an invitation from the server. Guests enter a display name and choose **Join as a new member**. They can compare the server fingerprint with you if their client shows **Trust server**. Keep the owner code private. Preserve the server's data volume and its TLS keys when moving it to a different host.

## Managed provider packages

On a compatible server build, the provider can start the instance using a protected version 1 JSON policy. Set the provider-only hosting mode and policy path variables, use a node-managed read-only policy mount outside the customer's data volume, and keep a provider-managed writable TLS mount and separate certificate-verified PostgreSQL service. See [Hosting Provider Mode](Hosting-Provider-Mode) for slot packages and example policy files. Managed Docker has been tested. Actual managed Pterodactyl panel and Wings acceptance is still in progress.
