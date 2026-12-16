# Guided Windows setup

[Choose a different Windows setup method](Host-on-Windows)

The public release provides guided server setup. See the [manual Windows guide](Host-on-Windows-Manual) if you prefer to install and configure dependencies yourself.

## Download, install, join

Direct IP uses Natter’s built-in encryption. A domain, certificate setup, and Caddy are optional.

1. [Download Natter Server Setup](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Server-Setup-win-x64.exe), run it, and approve the administrator prompt. At **Installation directory for Natter and its runtimes**, enter a new folder on a local NTFS drive, such as `D:\Apps\Natter Server`. Press Enter to use the suggested folder.
2. Enter a server name. Choose **ip** for direct HTTPS on your LAN or an IP address, or **domain** if you control a public DNS name. Enter the reachable IP that members will use for voice and media. Press Enter to accept the suggested ports.
3. Choose **lan** to limit the Windows Firewall rules to your local subnet, **internet** to allow remote connections on the selected Natter ports, or **none** to manage firewall rules yourself.
4. Review the chosen folder and ports, then type **yes**. Setup installs Node.js and PostgreSQL, creates the `NatterServer` scheduled task and starts the server.

## Claim ownership

Copy the join address shown by setup into **Browse servers**. Under **Connection method**, select **Claim server ownership** and enter the one-time code. Select **Claim and connect**. For direct HTTPS, compare the server fingerprint if Natter asks you to **Trust server**.

## Change settings and check logs

- **Server settings:** `%ProgramData%\Natter Server\instance\NatterServer.toml`. Edit this file to change the server name or network settings. Restart the `NatterServer` task to apply your changes. If you change ports, update the firewall and router rules too.
- **Startup log and first-owner code:** `%ProgramData%\Natter Server\logs\server.log`.
- **PostgreSQL:** The `NatterPostgreSQL` service listens on private loopback port **5442**. Keep its data and the protected instance directory when updating or backing up the server.

## Domain HTTPS with guided setup

**Not Released Yet.** Use the [manual Caddy guide](https://officialgamershub.com/Natter/host-caddy/#windows-zip) with the current release.

For domain mode, enter a DNS hostname such as `voice.example.org`. Point its DNS records at the server and allow inbound TCP **80** and **443** plus the media port, TCP and UDP. Setup adds the `NatterHttps` task. Share the full HTTPS address after certificate issuance succeeds. To investigate pending issuance, consult `%ProgramData%\Natter Server\logs\https.log`. Keep `%ProgramData%\Natter Server\tls\caddy` in your backup.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/host-windows-guided/).
