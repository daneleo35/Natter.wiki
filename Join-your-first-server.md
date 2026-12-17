# Join a server

Choose a community from **Public servers** in Natter, or get the address or invitation from your host.

## Install and launch

- **Windows x64.** Open [Natter Client downloads](https://natter.officialgamershub.com/downloads/#client), run the Windows EXE installer and open Natter from Start.
- **Ubuntu x64.** Download the DEB under [Natter Client](https://natter.officialgamershub.com/downloads/#client). Open a terminal in the download folder, run the following command replacing X.Y.Z with the version in the downloaded filename, then open **Natter** from your applications menu.

```sh
sudo apt install ./Natter-X.Y.Z-linux-x64.deb
```

## Choose and test your audio

1. On first launch, choose **Get started**.
2. Under **Microphone & audio**, choose your headset and microphone.
3. Use **Play output test** to check where sound plays, then **Test microphone** to hear your voice privately. **Calibrate microphone** can measure room noise and a speech sample.
4. Select **Next** and use **Finish setup** on the review page.

If you skipped setup, open **Settings**, select **Setup**, then choose **Run audio check**.

![The Natter audio setup window](https://natter.officialgamershub.com/assets/audio-setup.png)

## Connect and speak

1. Select **Browse servers** on the welcome screen or **Connect** in the toolbar. Choose **The Boys Hub** or another listed community under **Public servers**. To join an unlisted server, enter the host’s address in **Server address**. Include any path the host supplied.
2. Under **How would you like to connect?**, choose **Join as a new member**, enter your **Display name** and select **Join as a new member**. If your host sent an invitation, choose **Join with an invitation** and paste the link instead.
3. When returning to a server, choose **Connect with saved profile** to keep your existing membership and permissions. If your server uses a username and password, choose **Sign in with username and password** under **Advanced**. Keep your recovery key private.

For direct hosting, enter the address in **Server address**, for example `192.168.1.20`, or the exact hostname and port supplied by your host. Natter establishes its encrypted HTTPS connection automatically; IP addresses without an explicit port use 3090. If your host uses another port, include it, for example `192.168.1.20:3100` or `[fd12::20]:3100` for IPv6. The first time you connect to a server using its own certificate, compare the fingerprint with your host before choosing **Trust server**. Natter remembers the key and blocks the connection if it changes. An ordinary remote connection still uses HTTPS, including on your LAN.

![The Server browser with a server address and display name entered](https://natter.officialgamershub.com/assets/server-browser.png)

## Join voice and test

1. Close the connection dialog and double-click a voice channel on the left. Its name appears in the bottom bar.
2. Check your mic and headphones are unmuted. In Hold to talk mode, hold the talk control while speaking.
3. Ask someone to confirm they can hear you. Reply when they speak. Use **Chat** to send a message if sound is missing.

## Ubuntu shortcuts and saved sessions

Keep Natter focused when you use **Hold to talk** or other keyboard shortcuts. On Linux, saved guest sessions use your desktop keyring. To sync supported settings and saved servers across devices, use the [optional hosted Natter account](https://natter.officialgamershub.com/guides/hosting/optional-local-natter-account/). You can keep using a server profile without signing in to Natter.

## Check for updates

Select **Updates** to check signed update information from the Natter website. On Windows, Natter downloads and verifies the installer from GitHub before offering to restart and install. On Ubuntu, open the release from **Updates**, download the new DEB and install it with `sudo apt install ./FILENAME.deb`. If you missed the 3.26.1 updater transition, download the latest installer manually.

[Read this guide on the Natter website](https://natter.officialgamershub.com/join/).
