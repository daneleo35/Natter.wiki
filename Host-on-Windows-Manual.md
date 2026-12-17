# Manual Windows setup

[Choose a different Windows setup method](Host-on-Windows)

## Direct IP with the current Windows ZIP

Natter 3.26.1 includes a launcher that creates its configuration, storage directories and HTTPS certificate. Windows manual hosting requires Node.js 24 LTS and PostgreSQL. Caddy, a public domain and a separately installed HTTPS certificate are optional.

1. Install [Node.js 24 LTS](https://nodejs.org/en/download) and [PostgreSQL](https://www.postgresql.org/download/windows/) on the host. Keep PostgreSQL private.
2. Download the Windows server ZIP from [Natter Server](https://natter.officialgamershub.com/downloads/#server). Download its SHA-256 from the [Natter website checksum](https://natter.officialgamershub.com/release-metadata/Natter-Server-3.26.1-win-x64.zip.sha256) for 3.26.1. For future versions, replace the version in that URL with the current release version. Compare it with `Get-FileHash -Algorithm SHA256 Natter-Server-VERSION-win-x64.zip` before extracting the ZIP.

## Create the Natter database

In PostgreSQL's SQL Shell (psql), connect as the administrator and create the Natter role and database. Replace the sample password with your own strong password.

```sql
CREATE ROLE natter LOGIN PASSWORD 'REPLACE_WITH_A_STRONG_PASSWORD';
CREATE DATABASE natter OWNER natter;
```

Save the connection URL on one line in a private file outside the archive, such as `C:\Private\postgres-connection.txt`. Percent-encode special characters in the URL password.

```text
postgresql://natter:REPLACE_WITH_A_STRONG_PASSWORD@127.0.0.1:5432/natter
```

## Configure and start Natter

Open PowerShell in the extracted server folder. For a LAN server, run:

```powershell
.\start-server.cmd setup --name "My Natter Server" --database-file "C:\Private\postgres-connection.txt"
.\start-server.cmd doctor
.\start-server.cmd start
```

For internet hosting on a fresh instance, add `--hosting internet --address YOUR_PUBLIC_IP` to the setup command. You can use an exact DNS hostname instead of an IP if you have one. Natter generates the certificate for that address and stores its private key in the instance directory. When using a hostname, share the exact hostname with its port (for example `voice.example.org:3090`).

Edit `NatterServer.toml` for ordinary server settings. The default connection port is TCP **3090** and the voice/media port is TCP and UDP **44444**. For a specific LAN adapter, set `Network.BindAddress` and `Security.CertificateAddress` to that local IP. Keep the protected instance data private; the database connection settings and certificate key are needed for restoration.

## Allow connections and claim ownership

In Windows Defender Firewall, allow inbound TCP **3090** and TCP/UDP **44444**, using your configured ports if different. For a LAN server, restrict access to the local network. For friends outside your network, arrange port forwarding or another reachable connection and test from a different network. The PostgreSQL port stays private.

1. Find the one-time owner code and the join address in the terminal.
2. In Natter, open **Connect → Advanced → Set up as the server owner**. Enter the address and code and compare the server fingerprint before choosing **Trust server**.
3. Join from a second computer using the printed address or an invitation. Send a message and test two-way voice before inviting your group.

For a publicly trusted certificate without a fingerprint prompt, see the [optional domain guide](https://natter.officialgamershub.com/host-caddy/).

## Back up, update and recover

Stop the server for a consistent PostgreSQL backup and copy the complete instance directory, including `NatterServer.toml`, uploaded files and certificate key. Keep the archive's version separate from those persistent files when upgrading. Use the same instance directory with `--instance DIRECTORY` on every command when you store it outside the extracted installation.

For an older environment-based installation, use `.\start-server.cmd migrate --preview`, review the reported paths, then apply the migration only when the backup is ready and the old server is stopped. The migration preserves the existing database and files.

If your owner code expires before the server is claimed, stop the server and run `.\start-server.cmd owner-recover` with the same instance directory. Use the replacement code promptly after starting again.

[Read this guide on the Natter website](https://natter.officialgamershub.com/host-windows-manual/).
