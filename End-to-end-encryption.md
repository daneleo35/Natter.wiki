# End-to-end encryption

Natter supports end-to-end encrypted calls and conversations on compatible clients and servers. Check your version against the [latest release notes](https://github.com/daneleo35/Natter/releases/latest). A protected call or conversation shows the **End-to-end encryption** indicator in the client.

## What protection covers

- In a protected call, approved participant devices encrypt and decrypt voice and screen-sharing media.
- Protected conversations encrypt message content, including supported channel chat, direct messages and threaded replies. Protected file attachments are encrypted for approved recipients.
- Compatible clients can recover encrypted conversation history after reconnecting, and process supported private bookmarks, scheduled messages and encrypted polls. Feature support depends on the client and server versions.

Only devices approved for a protected context can decrypt its content. Room passwords, membership permissions and server roles continue to govern access separately. Ordinary HTTPS/WSS connections and WebRTC media transports provide encryption in transit. The protection indicator tells you when participant-to-participant encryption is active.

## Join a protected call or conversation

1. Connect using a compatible Natter client and a server configured for protected rooms. Confirm the server's trusted connection identity when prompted.
2. Join the room, and complete the device approval when Natter asks. Only approve devices you recognise.
3. Check the green **End-to-end encryption** indicator in a protected call or above the chat composer. In an encrypted call the status explains that approved devices can decrypt voice and screen sharing.
4. When you share a file, use the protected conversation so the client can encrypt the attachment. A file shared outside that context follows its own server and storage policy.

After reconnecting or changing devices, Natter may need to recover the previous membership or wait for approval before protected content becomes available. Guest identities can participate without a hosted Natter account.

## Host an encrypted server

New direct-hosted servers set up with a compatible launcher enable automatic chat and call protection by default. Existing server configurations retain their feature settings. Hosts using the compatible TOML launcher can review these settings in the instance configuration:

```toml
[Features]
ProtectedRooms = true
AutomaticProtectedChat = true
AutomaticProtectedMedia = true
```

Keep your other existing configuration entries. Back up the configuration, server identity and data before changing the settings, then restart the server using your normal hosting procedure. Members need a client that supports protected rooms. If you intentionally disable automatic protection for chat or media, check the protection indicator before sending private content.

## Device changes and recordings

End-to-end encryption protects content in the protected room or conversation as it travels through the server. It does not prevent an approved recipient from copying, recording or sharing content they can legitimately receive. Device recovery, backups, recording preferences, room permissions and retention settings remain important. Review changed devices before approving them and check your server's recording policy.

Desktop protected voice, screen sharing, chat, thread history, attachments and reconnect workflows have been validated in private packaged testing. Encrypted poll, scheduled delivery and private bookmark workflows have also been tested. Android connection testing has taken place; check current release notes for platform-specific availability and ongoing device testing.

[Read this guide on the Natter website](https://natter.officialgamershub.com/end-to-end-encryption/).
