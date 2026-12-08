## Inspect channel permissions from an integration

1. Register the application on the server and share the channel with it. Grant the **channels.permissions.read** scope. The app also needs authority to inspect the channel.
2. Extract the [API 1 developer SDK](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Developer-SDK-API-1.zip). Open `plugin-development/integrations.html` and find **Inspect a member’s channel permissions**.
3. Set `NATTER_SERVER`, `NATTER_TOKEN`, `NATTER_CHANNEL` and `NATTER_USER` in your environment. From `plugin-sdk/`, run `node inspect-channel.mjs`. It asks the server whether that member can rename the selected channel and prints the permission trace.

| Method | Path under `/v1/integrations` | What it does |
| --- | --- | --- |
| GET | `/channels/{channel}/permissions` | Returns channel access state and the revision to use for a write. |
| POST | `/channels/{channel}/permissions/inspect` | Evaluates the supplied `user` and `permission` on the server. |
| POST | `/channels/{channel}/permissions` | Applies a batch of channel operations at the supplied revision. |

Send the app’s bearer token and an `Idempotency-Key` for POST requests. Writes require **channels.permissions.write**. Descendant changes also need **channels.permissions.inherit** and explicit app access to each affected channel. If the server returns a revision conflict, reload the state, review the changed permissions and submit the new intended batch. The [HTTP reference](https://officialgamershub.com/Natter/plugin-development/http-reference.html) includes the current request schemas and [OpenAPI download](https://officialgamershub.com/Natter/plugin-sdk/integration-openapi.json).

## Use the desktop plugin workflow

Request **channels.permissions.read** for `channels.permissions.list` and `channels.permissions.inspect`. To inspect whether a user can rename a channel, pass the channel and user IDs and the permission `channel.name`. The returned trace uses the same server calculation as **Effective Permissions**.

For a write, request **channels.permissions.write** and call `channels.permissions.apply` from a user gesture. Pass the channel ID, the revision from the list action and a `changes` string containing the JSON array of operations. The server checks the connected user’s authority for each operation and commits the batch together. The plugin API stays at **1**. Existing permissions do not grant the new capabilities automatically.
