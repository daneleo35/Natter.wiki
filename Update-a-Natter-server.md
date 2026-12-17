## Update from the client

These controls work with the host updater installed by guided Windows, Linux systemd or Linux Docker setup. Natter 3.26.1 moved the signed server update manifest and package checksums to the Natter website. If an older guided host missed the transition, refresh its updater with the latest setup before checking again. Preserve the existing data, database and certificate identity. Sign in as the **server owner** with a current Natter client.

1. Open **Server actions → Manage virtual server → Host → Server updates**. Choose **Check for updates**. The host reports the installed and available versions.
2. To install during a session, choose **Update now → Install and restart**. The host verifies the signed release, takes a backup and restarts the server. Connected members, including the owner, are disconnected during installation.
3. To let the session finish, choose **Update when empty** and disconnect when you’re ready. Installation waits for all connections, including text-only users. **Cancel queued update** withdraws the request before installation begins.
4. Reconnect at the same address. Check the installed version under **Host** and verify voice, chat and uploads.

Guided setup defaults to `notify`. Select `auto` on the host to install future releases when the server is empty, or `manual` to turn off scheduled checks. The owner can request an update in all three modes while owner controls are enabled.

## Move a 2.4 host to managed updates

A 2.4 server needs one manual installation of 3.0 or later. Set a maintenance time with your community. Use the manual update steps for [Windows](Host-on-Windows-Manual#back-up-update-and-recover), [Linux systemd](Host-a-Natter-server-on-Linux#update) or [Docker Compose](Host-with-Docker#update-direct-ip-hosting). Back up PostgreSQL, configuration, uploaded files and the TLS key before swapping the application. For Docker, reuse the existing project and persistent volumes.

Enroll the existing guided installation during that maintenance window.

- **Windows.** Run [Natter Server Setup](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Server-Setup-win-x64.exe) as administrator on the existing host. Choose an update mode and type `yes` at **Install the update helper on this guided server?** Restart the Natter server task after the application and maintenance configuration are in place.
- **Linux systemd.** Extract [Natter Server Setup for Linux](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Server-Setup-linux-x64.tar.gz). In its `Natter-Server-Setup-linux` directory, run `sudo bash install-linux.sh --enable-updater native`. Restart `natter.service` after installing the new application.
- **Linux Docker Compose.** From the same extracted setup directory, run `sudo bash install-linux.sh --enable-updater docker` on the Docker host. Recreate the `app` container in the existing project so it picks up the maintenance configuration. Keep its PostgreSQL service and volumes.

On Linux or Docker, run `sudo natter-update status` on the host. On Windows use an administrator PowerShell.

```powershell
& "$env:ProgramFiles\Natter Server\Natter-Server-Update.ps1" status
```

For a custom service layout or an externally managed database, continue using your existing manual update and backup procedure.
