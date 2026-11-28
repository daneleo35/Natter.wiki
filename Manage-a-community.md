## List your server publicly

1. Sign in as the server owner and open **Manage virtual server → Host**.
2. Tick **Public server** and select **Apply**. The directory publishes your server name and address once it can reach your server over HTTPS. Players can then select it under **Public servers** in **Browse servers**.
3. To unlist, clear **Public server** and choose **Apply**. Offline servers expire after three minutes. People who already have the address can still connect directly.

The directory is opt-in. Natter updates the hosted server list automatically when you enable it.

With built-in HTTPS, Natter detects the public IP. If you host behind a router, forward the HTTPS port and the TCP and UDP media port. Set `NATTER_DIRECTORY_PORT` if the external HTTPS port differs from `PORT`. For a reverse proxy, set `NATTER_PUBLIC_URL` to the HTTPS base address the players use. Its DNS record must resolve directly to the publishing host. Restart Natter after changing either setting.

## Set up channels

1. Right-click the server header and select **Create channel**. Enter its name, choose **Permanent** or **Temporary**, set the **Participant limit**, and select **Save channel**. Channel creation and editing require the corresponding channel permissions.
2. Right-click a channel and use **Edit channel** to change its topic, description, icon, voice profile or password. To restrict entry to particular people or groups, choose **Selected accounts and groups** in the access settings and fill in the allowed members and groups. Use channel permissions to control who can see, join, hear, or speak in each room.
3. With the right permissions, drag a channel onto another to nest it, or drag to its upper or lower edge to reorder it. Right-click a permanent channel and choose **Make default join channel**, or use **More actions → Administration → Defaults** to choose the default and AFK rooms.

## Give a person or group access to one room

1. Right-click the room, select **Edit channel**, and open **Access**.
2. Under **Room access grants**, tick a person under **Granted users** or a group under **Granted groups**. Choose **Save channel**. For example, a tournament organiser can let a referee into a team room without sharing the team's password.
3. To revoke access, untick the person or group and save. To remove every grant for the room, select **Clear access grants**, then **Save channel**.

The grant bypasses the room’s own password, join power and selected-account or group restrictions. Members still need access through the parent room. Bans, explicit **Join** or **See** denials and participant limits still apply.

The server saves grants across reconnects and restarts. Removing a grant or a matching group membership immediately rechecks access. Someone who qualifies under another rule or has already supplied the correct password can stay if they still meet the room’s other requirements.

## Choose who can read and reply to a thread

1. Open chat, select **Channel** or **Server**, and choose **New thread** (the plus beside **Conversations**). Enter a **Thread title**.
2. Under **Can open and read**, leave **Everyone with access to this chat** checked for an open conversation. To restrict it, clear the checkbox and select the users or groups who should see the thread.
3. Under **Can reply**, leave **Everyone who can read this thread** checked for a discussion. To limit posting, clear the checkbox and select the users or groups who should be able to reply. A selected writer also needs read access. For a read-only announcement, leave the reply list empty. The author and people with **Manage thread access** can still reply.
4. Choose **Create thread**. To change either list later, open the thread and choose **Thread access** (the lock in the header), then **Save changes**. The author and thread managers can change access while they still have permission to use the underlying chat.

New images uploaded inside a restricted thread follow the thread’s access rules. Files previously shared in channel or server storage retain their original permissions.

## Mention a person or group

Type `@` followed by part of a name in the message box. Click a suggestion or use the arrow keys and press **Enter** or **Tab** to select it. Finish the message and send it. Natter highlights the message for the named person or group members who can read the conversation. Mentioning a group does not grant thread access. Direct messages offer the two conversation participants.

## Give people the right access

1. Open **More actions → Administration → Groups**. Select an existing group, or choose **New group** to create one if you can manage groups. Group rank controls whom members can manage and which groups they can assign.
2. In **Group permissions**, choose the group and scope, then set **Allow**, **Deny**, or **Inherit**. Use **User permissions** for an individual override. A powered user rule needs a value higher than the user’s highest group rank at that scope. To check the result, choose a person under **Inspect effective permissions** and select **Inspect** on the permission row.
3. To assign a group, right-click a member and select **Set groups → Set server groups** or **Set channel groups**. Choose the group and action. The server checks your assignment permission and rank.

Use **Manage virtual server** from the server header or **More actions** for server settings, including the client limit, reserved slots and shared-storage quotas. That screen needs **Edit virtual server settings**. The server owner claims the initial setup code and assigns groups. Permissions such as channel editing, group assignment, audit access, kicking and banning can be delegated independently.

Use the **Sound** category in **Group permissions** to control who can upload clips, approve or reject submissions, edit other people’s sounds, delete other people’s clips, or stop channel playback. **Manage virtual server → Storage → Review new soundboard uploads** controls whether uploads become available immediately or go to the review queue. See [Edit clips and manage the soundboard](Edit-clips-and-manage-the-soundboard) for the steps.

For shared gameplay clips, members with **Delete files and folders** can select a clip under **Clips → Shared clips** and choose **Remove shared clip**. This affects the server’s copy.

## Update a profile or send a GIF

- While connected, go to **Settings → Profile**. Set your **Display name**, add an avatar and bio, pick or upload a banner, and choose an accent, badges or a **Custom status**. Use **Clear status after** for the expiry and select **Save profile**. These changes apply to your profile on that server.
- In **Chat**, select **Emoji, GIFs and stickers** next to the message box. Choose **GIFs** or **Stickers**, pick a featured item, or paste a **GIPHY link** and select **Add**. Send the message when ready. To search the full catalogue, open **GIPHY connection**, enter your own **GIPHY API key**, and select **Save key**.

You can edit your own profile and send media wherever you have chat access. Changing another person’s group or moderating their messages requires the relevant server permission.

## Add Stream Deck controls on Windows

1. With Stream Deck 7.1 or later installed, open **Settings → Integrations** and select **Install Stream Deck plugin**. Confirm the installation in the Stream Deck app.
2. In Stream Deck, find the **Natter** category and add the controls you need. You can toggle the microphone, deafen, soundboard or Music and Video, and trigger voice or gameplay capture.
3. Keep Natter running. Enable the appropriate recorder in **Settings → Recording** for the capture controls. The keys use your current client session and permissions and need no extra server admin access.
