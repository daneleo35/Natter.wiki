## Connections and configurable limits

Natter enforces a limit per running server. The default is **200 simultaneous clients**. A host with **Edit virtual server settings** can open **Manage virtual server → Access** and set **Maximum clients** from **1 to 1,000**. The upper bound of **1,000** is enforced by the software. This counts connected accounts across all rooms, including connected users outside a channel. One account has one live connection. Changes to the server limit apply to new connections.

| Setting | Default and range |
| --- | --- |
| **Reserved slots** | 0 by default. Set a number lower than **Maximum clients**. Members with **Use reserved slots** can connect into capacity held for them. |
| Channel **Participant limit** | 32 for a new channel. Set 1–200 per channel in **Edit channel**. |
| Simultaneous screen shares | 3 per channel by default. The host can set `SHARE_LIMIT` in the server’s `.env`. |
| Files | `FILE_QUOTA_BYTES` defaults to 5 GiB and `MAX_FILE_BYTES` defaults to 100 MiB. These are separate from the shared-clip and soundboard limits. |
| **Manage virtual server → Storage** | Shared clips default to 500 items and 512 MiB. The soundboard defaults to 120 items and 128 MiB. Set each item and storage limit separately. A zero limit pauses uploads for that library. |

These values are admission and storage settings. Actual voice and screen-sharing capacity also depends on host bandwidth and hardware.

Compatible managed servers support [Hosting Provider Mode](Hosting-Provider-Mode), with a separate provider-controlled policy for connection capacity, room limits, shared media, storage, integrations and plugins. Customers can review their allowances in **Manage virtual server → Hosting Plan**. Independent servers continue to manage their own limits.

## What your host stores

- **PostgreSQL** holds server accounts, password hashes where configured, hashed session and recovery tokens, channel and group settings, profile data and recording preferences, chat and read state, pins, audit entries, file metadata and upload progress. It also stores uploaded soundboard audio and its metadata, including pending review status.
- **`FILE_ROOT`** holds file contents, including attachments and uploaded gameplay clips. The archive’s example sets it to `data/files`. The [Linux setup guide](Host-a-Natter-server-on-Linux) puts it in `/var/lib/natter/files`.
- **`API_TLS_DIRECTORY`** holds the private server key when the host uses Natter’s built-in HTTPS. It defaults to `data/tls`. Keep it private and back it up with the server.
- **Chat retention** differs by conversation. General messages outside named threads and DMs expire after eight hours. Named threads remain until removed. Direct messages are retained by default. `CHAT_RETENTION_DAYS` can apply an expiry to direct messages.

## What stays on your device

- The client stores preferences, audio profiles, shortcuts, favourites, bookmarks and private names under `%APPDATA%\natter-public` on Windows or `~/.config/natter-public` on Linux, using `XDG_CONFIG_HOME` if set. Saved guest credentials and recovery keys use Windows-protected storage or the Linux desktop keyring. A local Natter account can keep settings and saved server credentials together and export an encrypted account backup.
- Custom notification sounds stay in the local client. The gameplay replay buffer and voice clip history are kept in memory while active. Closing a voice clip draft without saving discards it.
- The client stores trusted direct-IP server key fingerprints in `server-tls-pins.json` under its local data directory.
- Saved replays stay in the local **My clips** library until you upload them. **Export**, **Save WAV** and downloads write to the location you choose. A sound added to **Soundboard** or a replay sent to **Shared clips** is copied to the server.

## How voice is encrypted

In standard calls, Natter uses WebRTC DTLS-SRTP between each client and the server for voice, whispers and screen-sharing media. The server terminates these encrypted transports. In protected calls on compatible clients and servers, approved devices encrypt and decrypt the media end to end. Protected conversations also support encrypted message content, threads and file attachments. See [End-to-end encryption](End-to-end-encryption) for supported workflows, the encryption indicator, device approval and server configuration.

The standard server routes live voice without saving a call recording. A participant can record audio their client can receive with the clipping tools. Saved clips and exported files have their own storage rules described above.

To exclude your voice from individual capture in current Natter clients, turn off **Allow voice recording** in your server profile. The preference is per server and is enforced when recorded clips are submitted or approved. System audio and external recorders can still capture playback.

Remote sign-in, chat, file transfers and signalling use HTTPS and WSS. Natter can [host its own encrypted connection](Host-a-Natter-server-on-Linux#direct-ip-with-guided-setup) over a reachable IP address or exact DNS hostname. It creates and renews its own certificate. A domain, Caddy and a separately provisioned certificate are optional. On a direct connection, compare the server fingerprint before choosing **Trust server**. Natter remembers that key. Remote plaintext HTTP remains unsupported, including LAN connections on Android. Check the **End-to-end encryption** indicator for protected calls and conversations.
