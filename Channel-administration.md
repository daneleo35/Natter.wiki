Open **Tools → Server administration**. The channel tree sets the scope of the changes you make. The sections available to you depend on the permissions your server has granted you.

## Give a group access to a branch

Suppose your community has a **Tournament** room with a subchannel for each team. You want referees to see and join all the team rooms.

1. Select **Channel Access & Ownership**, choose **Tournament** in the tree, then open **Access Grants**.
2. Select **Add room grant**, choose the referees’ group, and select **Channel Guest**. Review the individual permissions in the preset.
3. Choose **This channel and all subchannels**. For just the team rooms, choose **Subchannels only**. Choose **This channel only** for a grant that stops at the selected room.
4. Select **Stage grant**, then **Save Changes**. Read the review and choose **Apply changes**.
5. To check the result, select a team room under **Effective Permissions**, choose a referee and a permission, then select **Inspect**. The server shows where each applicable rule came from and which one won.

A branch grant follows the current tree, including future children. Moving a channel into or out of the branch changes its inherited grants. Private room restrictions, explicit denials, bans, temporary restrictions and participant limits still apply. An ordinary access or owner preset does not give out a password bypass.

## Delegate room management

1. In **Channel Access & Ownership**, select the room and open **Ownership & Management**.
2. Choose the users or groups who should manage the room and the actions they need. Renaming a channel, changing audio settings and moving a subchannel have separate controls.
3. Choose the scope, stage the assignment, then use **Save Changes → Apply changes**.

A room may have several owners or managers, or none. Assigning an owner requires server-level ownership authority. A local manager can exercise only their granted actions within scope. Inherited assignments show their originating room. Use **Manage at originating channel** to edit one if you have authority there.

## Edit existing password access

Right-click the room, choose **Edit channel → Access** and use the password/join-power access card. An existing assignment has an **Edit existing access grant** button. Select the people or groups and the scope, then choose **Stage grant → Review changes → Apply changes**. To remove the assignment, choose **Revoke** on its card and review the change. Existing grants retain their original room-only scope until you change it.

## Preview and save permission changes

1. Choose **Group Permissions** or **User Permissions**, select the subject and scope, then search by permission name or identifier.
2. Select **Allow**, **Deny** or **Inherit**. Expand **Power and inheritance** to edit an override’s power or a channel rule’s scope. An individual override must exceed the subject’s highest applicable group rank to take precedence.
3. Use **Effective Permissions → Inspect** to preview the pending changes for a particular user, channel and permission.
4. Select **Save Changes → Apply changes**. The server validates and commits the whole batch. If another administrator saved first, your pending edits remain available to review. **Discard changes** reloads the latest state.

Under **Permission Inheritance**, disabling positive inheritance stops inherited positive grants at that channel. Inherited denials and server restrictions still apply.

## Manage groups, moderation and defaults

- **Groups & Memberships** lets you search members, stage bulk additions or removals, edit a custom group’s appearance, duplicate a group or delete it. Direct and inherited memberships are shown separately. Deleting a custom group removes its memberships and direct access references.
- **Channel Access & Ownership → Channel users** offers local actions within your authority, including invitations, moves, removal and timed restrictions with a scope and reason.
- **Audit Logs** lets you filter by date, actor, target user, group, channel or category. Expand an entry to see before and after values where recorded. Entries from one save share a batch ID.
- **Server Defaults** lets you select the default and AFK channels from the channel tree.

For plugin actions, external integration scopes and request examples, see [Channel permissions in API 1](Channel-permissions-API).
