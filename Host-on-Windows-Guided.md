# Guided Windows setup

[Choose a different Windows setup method](Host-on-Windows)

The 3.26.1 guided server setup creates the encrypted connection and TOML configuration for you. The default direct hosting option needs neither Caddy, a domain name nor a separately purchased certificate. Natter manages its own HTTPS identity.

## Download, install, join

1. **Download** the [Natter Server Setup for Windows](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Server-Setup-win-x64.exe) from the current release.
2. **Install** by opening setup and approving the administrator prompt. Keep the default automatic encryption option. Give the server a name, choose the installation location and confirm the address your group will use, then type **yes**. Natter sets up its own encrypted connection.
3. **Join** in Natter. Choose **Connect** and enter the address shown by setup. Use **Advanced → Set up as the server owner** for your first connection and enter your one-time owner code. Compare the fingerprint shown by setup before choosing **Trust server**.

Share the join address or create an invitation after you claim the server. When a guest chooses **Join as a new member** with an IP address, Natter remembers the server's first key and blocks unexpected changes later. An invitation verifies the expected key on the first join. Keep the owner code private.

For friends connecting over the internet, choose **internet** when asked about Windows Firewall, and enter the reachable public address. Forward TCP 3090 and TCP/UDP 44444, or the ports you chose. Keep PostgreSQL private. A separate internet connection is a good way to test whether players can reach your server.

## Change settings and check logs

- **Server settings:** `%ProgramData%\Natter Server\instance\NatterServer.toml`. Edit this file to change the server name or network settings. Restart the `NatterServer` task to apply your changes. If you change ports, update the firewall and router rules too.
- **Startup log and first-owner code:** `%ProgramData%\Natter Server\logs\server.log`.
- **PostgreSQL:** The `NatterPostgreSQL` service listens on private loopback port **5442**. Keep its data and the protected instance directory when updating or backing up the server.

## Domain HTTPS with guided setup

Choose this optional mode if you want a publicly trusted certificate for a DNS hostname. For a fresh direct server, you can use the default encrypted IP connection instead. Manual direct hostname hosting is described in the [domain guide](https://natter.officialgamershub.com/host-caddy/#use-a-hostname-with-natters-own-certificate).

To run guided setup with a domain, start the setup script with `-HttpsMode domain` and enter a DNS hostname such as `voice.example.org`. Point its DNS records at the server and allow inbound TCP **80** and **443** plus the media port, TCP and UDP. Setup adds the `NatterHttps` task. Share the full HTTPS address after certificate issuance succeeds. To investigate pending issuance, consult `%ProgramData%\Natter Server\logs\https.log`. Keep `%ProgramData%\Natter Server\tls\caddy` in your backup.

[Read this guide on the Natter website](https://natter.officialgamershub.com/host-windows-guided/).
