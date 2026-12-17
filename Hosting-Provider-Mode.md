# Hosting Provider Mode

Hosting Provider Mode lets a hosting company provide Natter servers with different service packages. The provider sets the plan's limits and available features. The customer can manage their own community using Natter within those limits. Use a [compatible server release](https://github.com/daneleo35/Natter/releases/latest) that supports version 1 hosting policies. A normal self-hosted server does not need a provider policy.

## How managed plans work

The provider supplies a version 1 JSON policy from a directory outside the customer's writable instance data. The server uses it to enforce plan limits, including when a customer has the Server Owner role.

- Fixed limits lock the setting to the provider's value.
- Maximum limits let the owner choose a lower value up to the provider's ceiling.
- Disabled features cannot be activated from the customer's client or integration API. Omitted settings use the normal server behaviour.

In the client, open **Manage virtual server → Hosting Plan** to see your package details and usage. Other server settings show when the provider manages a value. Contact your host to request a different plan.

## Provision a server and policy

1. Give each customer a separate unprivileged server process and PostgreSQL database. Use a certificate-verified connection to a remote PostgreSQL service and keep the credentials under provider control.
2. Keep the executable, updater, launch arguments and policy under provider control. Customers must not be able to replace the executable, edit the policy or run arbitrary commands as the service account.
3. Create the provider-owned JSON outside the customer data directory. Give the Natter service read access only. For example, `/etc/natter-provider/customer.json` on Linux, or a protected directory with NTFS read permissions on Windows.
4. In the provider-controlled service or container configuration, set `NATTER_HOSTING_MODE=managed` and `NATTER_HOSTING_POLICY` to the absolute path of the policy.
5. Start the compatible server and check **Manage virtual server → Hosting Plan** after claiming ownership in Natter.

## Create a hosting package

This example permits up to 25 connected users, including two reserved slots. The customer can choose a lower connection maximum. The reserved slots remain fixed.

```json
{
  "version": 1,
  "provider": "Example Hosting",
  "plan": "Starter",
  "limits": {
    "connectedUsers": { "mode": "maximum", "value": 25 },
    "reservedSlots": { "mode": "fixed", "value": 2 },
    "concurrentScreenShares": { "mode": "maximum", "value": 2 },
    "screenBitrateKbps": { "mode": "maximum", "value": 3000 }
  },
  "features": {
    "serverPlugins": { "mode": "disabled" }
  }
}
```

Providers can also configure voice and channel capacity, per-file uploads and total file storage, soundboard and shared clip storage, the number of integrations, automation, the public server directory and an allowlist of eligible server plugins. The server's ordinary permissions still apply. Local recordings stored on a member's device are outside server storage limits.

Download the [version 1 policy schema](https://natter.officialgamershub.com/hosting-provider/policy.schema.json), the [Starter plan](https://natter.officialgamershub.com/hosting-provider/starter.json) or [Community plan](https://natter.officialgamershub.com/hosting-provider/community.json) as examples for your provisioning system.

## Upgrade or downgrade a customer's slots

To increase a Starter package from 25 to 100 connections, change the `connectedUsers` value to 100 in the provider-controlled JSON. Choose `fixed` to lock the limit at 100, or `maximum` to allow the customer to choose a lower number.

1. Check that reserved slots remain smaller than the total connection limit. They count as part of the total.
2. Validate the new JSON and replace the provider file atomically.
3. Restart the affected instance. Its **Hosting Plan** will reflect the updated package.
4. On a downgrade, review media and storage usage first. Existing uploads are retained and new allocations may be refused if the package is full. A reduced integration allowance can prevent excess integrations from operating until the owner removes enough entries.

A provider's billing or provisioning system can generate this policy and restart the customer's instance after an upgrade.

## Screen-share limits

Limit the number of concurrent shares and the measured bitrate of each screen-video producer. `screenBitrateKbps` uses the media worker's measured received RTP bitrate across the share's video layers. The server stops a share that exceeds the configured ceiling. Members can choose a lower quality to fit inside their plan.

The relay cannot verify the resolution or frame rate of protected video. Short bitrate bursts can occur between samples. Apply network traffic shaping separately when your service requires a hard bandwidth limit.

## Docker and Pterodactyl hosting

For Docker, use a provider-controlled compatible image, a dedicated database service, a read-only mount for the policy and separate persistent TLS and customer data volumes. Back up all of them in their appropriate protected locations. The [managed Compose example](https://natter.officialgamershub.com/hosting-provider/compose.example.yaml) shows the environment variables, mounts and ports for that setup.

For Pterodactyl, configure the launcher and image from the provider side. Expose policy variables only to the provider, mount the JSON read-only using node-managed storage and keep the writable TLS directory in a separate mount. Use a dedicated external PostgreSQL connection. The complete managed Docker setup has been tested. The managed Pterodactyl panel and Wings workflow is still being tested.

## Returning to independent hosting

Use a compatible server build, back up the instance, then remove the provider-controlled managed startup settings and restart. Existing community data, including chat, remains in the instance. Keep the old policy separately if you intend to restore the managed package later. Older server builds without policy version 1 must not be used to enforce a managed plan.

[Read this guide on the Natter website](https://natter.officialgamershub.com/hosting-provider-mode/).
