# Natter 3.16.0 — Update Part One

Update Part One brings the improvements below to Natter 3.16.0. Plugin API stays at **1**.

## What is included

- Connections: discover public servers, including The Boys Hub, alongside saved servers and optional LAN discovery. Enter a custom port in the address; default ports work without a separate field. Clearer saved-profile, new-member and invitation choices help preserve existing membership.

- Plugin Manager: a searchable installed-plugin list, clearer server features and device plugins, readable permission summaries and publisher names, security details and plugin logs. Server administrators choose which features their server offers.

- Optional server plugins: review features, inspect their permissions, then Install, Install All or Decline. Declining keeps voice and chat available; server features stop when you leave that server.

- Plugin reporting: Report plugin opens the Marketplace support form with details of the selected package. Review the information before sending the report.

- Voice Changer: distinct built-in effects, saved custom voices and collections, processed microphone preview, and a direct way to resume effects after capture bypass. Experimental local AI voices have been removed; existing voice effects remain.

- Soundboard: roomier cards, per-sound preview, volume and loop controls, local effect previews and clearer saving. Community Soundboard is an optional server-provided library, with repaired website artwork handling.

- Profiles and images: redesigned profile settings and member profiles, improved banner handling, faster image presentation and right-click Copy image and Save As actions.

- Clips: a grid library, local playlists, bookmarks, favourites, trim and track adjustments, undo and redo, export and optional My Clips retention. Supported shared gameplay clips show their game name and video thumbnail.

- Gameplay recording: automatic game detection, including Unity and Unreal titles, Auto clip naming, recording-quality controls and a clip-saved overlay. Opening a clip starts playback, with improved loading and safer update shutdown.

- Voice and playback: saved audio profiles, per-person listening adjustments, automatic volume balancing, priority-speaker controls, ducking presets and separate preview outputs. Recording still respects channel access and recording consent.

- Screen Share: a workspace for multiple streams, focus and pop-out controls, annotations and viewing-quality controls. Share options and Stream settings are combined into Share settings; presenter approval remains required for scoped requests.

- Workspace: Mini mode, saved layouts, command palette, automatic away, detachable Channels and Quick Chat, and speaking-overlay controls.

- Channels: temporary rooms, reusable templates, knock requests, personal channel tools and scheduled actions. Linked voice has clearer settings, channel labels, on/off controls and speaking shortcuts.

- Chat: compact slash-command suggestions, spoilers, shared checklists, saved and expiring messages, scheduled messages and personal reminders where enabled by the server.

- Administration: clearer group and room editors, join and talk powers, channel ownership, inherited access and effective-permission inspection, module settings, Security Activity, investigations and audit history.

- Server hosting packages use the current instance configuration and preserve the existing direct-connect and HTTPS trust model. Follow the separate Guided and Manual installation guides; preview or unfinished installer features remain labelled Not Released Yet.

- Natter for Windows verifies signed update metadata from GitHub Releases.

## Channel visibility and text-only rooms

Use **Edit category → Access → Visibility** to select members and groups. The audience applies to every descendant. Members with **View hidden channels** can see hidden rooms, but still need the usual permissions to enter them. Set **View occupants power** beside Join and Talk in **Groups & Memberships → Overview**. Blank uses the group rank. Explicit zero remains zero. A separate full occupant-view bypass ignores the threshold.

Create a **Text channel** or switch a non-default channel to **Text only**. Joining opens Chat and the server blocks voice, whispers and voice recording in that room. These channel controls require a 3.16.0 server.

Right-click a member and select **Block messages** to stop new direct messages, pokes and friend requests in both directions. Manage blocks in Friends.

## Marketplace badges and installation

In **Settings → Profile → Marketplace badges**, choose **Link Marketplace account**. Sign in on the Marketplace, compare the approval code with the app and approve the link. Choose separately whether badges appear on your profile or in the channel list. Display requires a 3.16.0 server. Badge cards expire within five minutes and renew periodically while sharing is enabled. You can unlink in the app or revoke a device in Marketplace Account settings. Awards grant no server or plugin permissions.

On eligible Marketplace releases, **Install in Natter** and **Update in Natter** open the exact release in the desktop client. Review the version and publisher in Natter before installing. Review and approve its requested permissions before enabling it.

## Getting started

Open **Browse servers** on the welcome screen or **Connect** in the toolbar to choose a public listing or enter your server address. The Boys Hub is now publicly listed. If you have joined a server before, choose **Connect with saved profile** to keep your existing membership; **Join as a new member** creates a separate server profile. Ordinary HTTPS addresses use port 443; bare IP addresses use direct HTTPS port 3090. Put a custom port directly after the host, for example `voice.example.com:3100`. Server paths such as `/boys-hub` are preserved.

Open **Settings → Plugins** to manage device plugins and optional features offered by the connected server. Server owners enable their offered plugins through **Manage virtual server**. Members independently choose whether to install them on their device. Declining does not prevent ordinary voice or chat. Leaving a server disables its features; server permissions still apply after installation.

## Not Released Yet

Part Two remains separate: unfinished community modules, the new microphone Shared Clip-to-Soundboard workflow and other gated roadmap extensions are not enabled by this update. The in-app community Marketplace catalogue is **Not Released Yet**. The Android preview remains at 3.5.0. Guided server installers retain their existing preview status; public ACME issuance/renewal and unfinished host acceptance must not be presented as verified. Physical-device audio quality, arbitrary game compatibility and older GPU performance are not universal guarantees. Android remains limited to voice, chat and receiving screen shares; desktop recording and clip editing are not Android features.

[Join a server](https://natter.officialgamershub.com/join/) · [Natter features](https://natter.officialgamershub.com/features/) · [Plugin Development](https://natter.officialgamershub.com/plugin-development/) · [Download Natter](https://natter.officialgamershub.com/downloads/)

[Read this guide on the Natter website](https://natter.officialgamershub.com/update-part-one/).
