## Install a .natter plugin

1. Open **Settings → Plugins → Import .natter plugin** and select the package.
2. Review the publisher, signing status, plugin version, API compatibility, dependencies and permissions. Select the capabilities you want the plugin to use. Natter checks the signatures of signed packages. Download plugins from a source you trust.
3. Choose **Install plugin**, then **Enable plugin**. A plugin that adds a workspace tab appears beside **Soundboard**, **Music and Video** and **Screen Share**. Other plugins add settings, actions or providers.
4. Return to **Settings → Plugins** to revoke a permission, disable the plugin, uninstall it or import an update. A server action also checks the connected account’s permissions. Each website connection asks for its own approval.

## Build an API 1 plugin

[Download the developer SDK](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Developer-SDK-API-1.zip) · [Download its SHA-256 checksum](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Developer-SDK-API-1.zip.sha256)

1. Extract the ZIP. Open `plugin-development/index.html` for the developer handbook, workflow reference, server HTTP reference and examples. Open `plugin-sdk/` for the editable source archives and installable `.natter` files.
2. Extract an editable project such as `starter-tab-source.tar.gz`. With Node.js 24 or later, open a terminal inside its project directory, alongside `build.cjs` and `manifest.json`.
3. Build and inspect a new package, then import that file in Plugin Manager.

```sh
node build.cjs build . my-starter.natter
node build.cjs inspect my-starter.natter
```

Keep `api.min` and `api.max` set to `1`. To install your own project alongside the example, give it a different manifest ID. To update an existing plugin, keep its ID and increase its package version. Signed updates also need the original publisher name and signing key.

## Server plugins and Marketplace

- **Optional server plugins** are available in Natter 3.16.0 on compatible servers. A server owner enables an approved module in **Manage Virtual Server → Plugins**. Members can choose **Install** or **Decline** and keep access to voice and chat either way.
- **Report plugin** is available in Natter 3.16.0. Open an installed plugin’s three-dot menu in **Settings → Plugins**. Sign in to the [Marketplace support form](https://natter.officialgamershub.com/marketplace/portal/support/), check the prefilled package details, and submit the report when ready.
- Eligible **Install in Natter** and **Update in Natter** links open a specific release in Natter 3.16.0 when enabled. Review the release and approve its requested permissions in the client.
- **Not Released Yet** for the in-app community Marketplace catalogue.

See [Build, sign and update](https://natter.officialgamershub.com/plugin-development/packaging.html) for the full handbook and [API availability](https://natter.officialgamershub.com/plugin-development/workflow-status.html) for supported interfaces. The Marketplace support email is **Natter@officialgamershub.com**.

## Read or change channel permissions

Use the read-only SDK example to inspect a member’s permissions or register explicit write and inheritance scopes for a channel-management tool. [Channel permissions in API 1](Channel-permissions-API)
