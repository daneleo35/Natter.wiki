## Save a gameplay replay

1. In **Settings → Recording → Gameplay clips**, turn on **Enable gameplay clipper**. Set **Replay length** to 30–60 seconds and check **Save gameplay replay**. The default shortcut is **Ctrl+Alt+S**.
2. On Windows, **Detect games automatically** starts the buffer for a supported game. To select a source yourself, use **Clips → Choose capture source**, pick a window or display, and select **Start replay buffer**. Use the manual picker on Ubuntu. Wait for **Buffering**.
3. Set **Game audio** to **Audio input device** for a separate input or **Off** for no game track. Windows can also capture **System audio**. Choose **Include microphone** for your mic and **Include Natter voice chat** for separate tracks for eligible speakers in your current channel. Use **Voice channels → Selected channels only** to restrict capture to rooms you select. System playback can contain Natter voices already, so pick a separate device or turn off game audio to avoid recording them twice.
4. Press the replay shortcut or select **Clips → Save replay**. Keep Natter focused when using the shortcut on Ubuntu. Find the clip in **My clips**. The local WebM and its metadata live under `game-clips/guest` in the [client data directory](Connections-storage-and-encryption#what-stays-on-your-device). If you use a local Natter account, they live in `game-clips/account-<username>`. **Export** asks where to save a shareable WebM.

Tell people before including their voices. Replays stay on your PC unless you share them. **Share to server** sends a clip to **Shared clips** if you have upload access. **Automatically share new clips** in Recording settings can do that when you save.

## Turn one line of voice chat into a sound

Suppose you want to keep one line your friend Sam says. Ask the channel before recording.

1. While connected, open **Settings → Recording → Soundboard voice clips**. Enable **Voice clip recorder** and **Pre-recording**. Set **Seconds before capture** to 10 and **Seconds after capture** to 3. Assign a **Global capture shortcut**. Keep Natter focused to use it on Ubuntu.
2. Join the same voice channel as Sam and stay undeafened. After Sam says the line, press your shortcut. You can also select **Soundboard → Capture voice clip**. Wait for the three seconds after capture.
3. In **Edit voice clip**, choose **Sam** from **Speaker**. The recorder keeps separate tracks for voices it can receive. Speaker selection happens in the editor after capture. Use **Start (s)** and **End (s)** or the waveform selection to isolate the line. Select **Play selection**, then **Keep selection**.
4. Enter a **Sound name**. If your group can upload sounds in the current channel, choose a **Category**, keep the clip at 20 seconds or less, and select **Save to Soundboard**. When the server requires approval, the button is **Submit for review**. **Save WAV** exports to a location you choose.
5. Find the sound and select **Play**. Eligible listeners hear it in your current channel while channel effects are enabled. People in other rooms, deafened listeners, and people who muted soundboard effects won’t hear it. **Preview** is local to you.

See [Edit clips and manage the soundboard](Edit-clips-and-manage-the-soundboard) for more editing controls.

## Opt your voice out of recording

Open **Settings → Profile** on the server where you want the setting to apply. Clear **Allow voice recording** and choose **Save profile**. Natter excludes your voice from individual voice capture after the change. The server blocks publication and approval of recorded clips linked to your opted-out account. System audio and external recorders can still pick up playback. A moderator can remove clips already on the board.
