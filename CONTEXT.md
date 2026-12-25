# Distribution scope and release context

## v0.1.0-beta.1 - Beta 1

Beta 1 is the first Bifrost beta release. Updates are available from Hosts. On prepared local Hosts, the Agent and bundled blueprints follow the healthy panel.


## v0.1.0-alpha.56.41 - Beta Update Compatibility

This transition release lets the panel and local Agent recognize beta releases. Existing installations must refresh the local Agent updater once before moving to Beta 1.


## v0.1.0-alpha.56.40 - Unified Updates (2026-12-24)

Update Bifrost from Hosts. On prepared local machines the Agent and signed bundled blueprints follow the healthy panel when jobs are idle. Create game server opens installable blueprints. Archive keeps the world. Delete permanently removes a stopped server and its world, with an optional backup.


## v0.1.0-alpha.56.39 - Settings and Notifications (2026-12-24)

Save configuration changes explicitly, including edits to existing Discord connections. Failed saves keep edits available for retry. Background refresh failures share one reconnecting notice that clears on recovery.


## v0.1.0-alpha.56.38 - Fleet and Appearance (2026-12-24)

Choose a custom accent color, adjust card transparency and select a Fleet overview banner. Browse older activity, notifications and backups. Panel and Host Agent versions are shown separately. With the matching Linux Host Agent, verified stopped games release CPU and memory while retaining ports and slots. Administrators can archive stopped games to release ports and slots. Files stay on the Host and recovery requires Host access.


## v0.1.0-alpha.56.37 - Panel Appearance (2026-12-24)

Choose a color theme, edit the header title and subtitle, or upload a logo in Settings > Appearance. The frozen TROA helm is the default. Workspace images are optional and sign-in uses a plain background. Hosts, installation progress and footers have clearer spacing. Existing games, worlds and Host Agents are unchanged.


## v0.1.0-alpha.56.36 - Independent Host Updates

Independent administrators can request a signed panel update from Hosts, confirm it with a fresh authenticator code and follow progress through the recovery checkpoint and restart. Notifications and the footer return to the same update. The installer fixes Debian 12 update compatibility. Earlier independent panels need one terminal upgrade to receive the new controls. Scheduled updates remain optional. Host Agents, games and worlds are unchanged.

Independent administrators can review available releases in the panel. Fresh Debian 12 and Ubuntu 24.04 installations can install Docker and Compose with permission. Setup reuses current disclosure acceptance while keeping testing check-ins separate. Appearance settings now include workspace backgrounds, a header logo and text, and consistent dialog colors. The sidebar separates Documentation and Donate. Existing games and worlds are unchanged.

## Independent Host updates · earlier local checks · 2026-12-23

The candidate enables an unprivileged listener for one administrator-authorized update from Hosts. This is independent of the daily schedule and the linked Controller policy. Ship together with the matching panel and refresh distribution metadata and digests before signing. Alpha 56.34 and 56.35 need a terminal upgrade to the future release. The published 56.35 update script fails on Debian 12 Python builds without tarfile extraction filters. The candidate reuses the installer’s validated regular-file copy.

## Local installer candidate

The dedicated Debian 12 and Ubuntu 24.04 VM path offers opt-in signed Docker packages and starts a rootless Compose project. The published v0.1.0-alpha.56.34 installer and signed assets are unchanged. Use the [standalone guide](Docs/Standalone-Installation.md) to distinguish the paths.

The Hosts list places connection status beside each name and shows panel versions and update progress in a separate shortcut. Open the Host for the full Agent version and heartbeat time. Search and status filters now update the visible totals. CPU, memory and disk readings, game recipes, ports and worlds are unchanged.

A notice now tells you when an open tab needs reloading after a panel update. Reload existing tabs once to activate it. Hosts shows the installed panel and Agent versions separately. Update progress follows the current request. Selecting Integrations, Documentation, License management or Server files again returns to its starting view. Browser history protects unsaved changes in tracked forms. Overview shows the setup actions your account can use. This release keeps existing game recipes, ports and worlds.

Selecting Hosts from a Host opens the inventory. Reselecting a nested Settings, Activity, Backups or Automation page returns to its parent. At the top level the sidebar refreshes the current view. The Game servers badge keeps the fleet total when viewing one Host or paging through a larger inventory. This release also improves narrow-screen scrolling, labels and setup links. It does not change game ports, worlds or recipes.

The Game console sends native commands through a supported game input channel. Console availability depends on the game, the installed Agent, and any required bridge. The optional restricted Linux container terminal requires a matching Agent and Controller, explicit per-game Host opt-in and administrator MFA. It stays off by default. This update does not install mods or change game ports.

Bedrock now uses the game's local NetherNet server information when a matching TCP port is published. Supported Linux Minecraft servers can report measured ticks per second. The installer waits for Ubuntu and Debian package locks during automatic security updates.

The public repository contains Bifrost installers, deployment templates, release metadata, and operator guides. The current metadata identifies **v0.1.0-alpha.56.35 - Independent Setup and Appearance**, which is also available as a controlled-testing prerelease.

| Record | Purpose |
| --- | --- |
| [Project README](README.md) | Product overview and published installer links |
| [Release metadata](release.json) | Source identity used by the public packaging checks |
| [Supported scope](Docs/Supported-Release-Scope.md) | Platform and game boundaries for operators |
| [Changelog](CHANGELOG.md) | User-facing changes by version |
| [Verification records](LOGS.md) | Release-specific evidence and acceptance boundaries |

Earlier maintenance notes are preserved in the [historical context snapshot](https://github.com/troainc/Bifrost-Server-Manager-Public/blob/5c3ccddf57081739af014f792016abb90af952dd/CONTEXT.md).
