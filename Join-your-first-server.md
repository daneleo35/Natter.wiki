Ask your friend for the server’s IP or HTTPS address, including any custom port or path they give you. If the voice channel has a password, ask for that too.

## Install and set up audio

1. Download the client from the [latest release](https://github.com/daneleo35/Natter/releases/latest). On Windows x64, run the installer and open **Natter** from Start. On Ubuntu x64, download the DEB and open a terminal in the folder where you saved it. Replace `X.Y.Z` with the version in the downloaded filename. After installation, open **Natter** from Applications.

   ```sh
   sudo apt install ./Natter-X.Y.Z-linux-x64.deb
   ```

2. In the first-run wizard, select **Get started**. Under **Microphone & audio**, choose your **Microphone** and **Headphones or speakers** from the device lists.
3. Select **Play output test** to check the headset. Select **Test microphone**, speak at your normal volume, and watch the level meter. Listen for distortion and adjust **Input gain** if needed. Select **Stop mic test** when finished. The test stays on your device.
4. To set up voice activation, choose **Voice activation** under **Transmission mode**, then select **Calibrate microphone**. Stay quiet and then speak when prompted. Review the result and choose **Next**.
5. Use **Skip this step** for optional recording and gameplay settings you don’t need. You can use **Skip for now** on the account step. Review the choices and select **Finish setup**. To reopen the wizard later, use **Settings → Setup → Run setup again**.

![The Natter audio setup window](https://officialgamershub.com/Natter/assets/audio-setup.png)

## Connect and join a channel

To join a listed community, choose its name under **Public servers** in **Browse servers**. For an unlisted server, enter the address the host gave you.

For direct IP hosting, type the IP into **Server address**, for example `192.168.1.20`. Natter uses HTTPS on port 3090 automatically. Include the port if your host changed it, for example `192.168.1.20:3100` or `[fd12::20]:3100` for IPv6. Select **Trust server** the first time you connect. You can compare the key fingerprint in the prompt with your host. Natter remembers the trusted key and blocks the connection if it changes.

1. Select **Browse servers** on the welcome screen or **Connect** in the toolbar. Enter the **Server address**. A server can be reached by address even if it has no public listing.
2. Under **Connection method**, select **Join as new member**. Enter your **Display name**, then select **Join server**. Returning members can choose a saved server and **Use saved session**, or choose **Use server credentials** if they set a username and password.
3. Keep your recovery key somewhere private. In the channel list, double-click the voice channel your friend is in, or select it and choose **Join channel**. Enter its password if prompted. Check the current channel name in the bottom bar.
4. Check the mic and headphone icons in the bottom bar. If you chose **Hold to talk**, press the button while speaking. To bind a shortcut, use **Settings → Hotkeys → Hold to talk**. On Linux, keep the Natter window focused while using shortcuts.
5. Ask your friend to confirm they can hear you and reply when they speak. If you still can’t talk, try **Chat** and check whether the room allows your group to speak.

![The server browser with a server address and display name entered](https://officialgamershub.com/Natter/assets/server-browser.png)

## Check for updates

Select **Updates** in Natter to check the signed update from GitHub’s latest release. On Windows, Natter verifies and downloads the installer before offering to restart and install. On Ubuntu, open the release from **Updates**, download the new DEB and install it with `sudo apt install ./FILENAME.deb`.

On Ubuntu, saving a guest session uses your desktop keyring. A password-protected local Natter account can also store saved server sessions.

See [Use voice, music and screen sharing](Use-voice-music-and-screen-sharing) for other channel tools.

[Read this guide on the Natter website](https://officialgamershub.com/Natter/join/).
