# Distribution scope and release context

The Game console sends native commands through a supported game input channel. Console availability depends on the game, the installed Agent, and any required bridge. The optional restricted Linux container terminal requires a matching Agent and Controller, explicit per-game Host opt-in and administrator MFA. It stays off by default. This update does not install mods or change game ports.

Bedrock now uses the game's local NetherNet server information when a matching TCP port is published. Supported Linux Minecraft servers can report measured ticks per second. The installer waits for Ubuntu and Debian package locks during automatic security updates.

The public repository contains Bifrost installers, deployment templates, release metadata, and operator guides. The current metadata identifies **v0.1.0-alpha.56.31 - Interactive Consoles**, which is also available as a controlled-testing prerelease.

| Record | Purpose |
| --- | --- |
| [Project README](README.md) | Product overview and published installer links |
| [Release metadata](release.json) | Source identity used by the public packaging checks |
| [Supported scope](Docs/Supported-Release-Scope.md) | Platform and game boundaries for operators |
| [Changelog](CHANGELOG.md) | User-facing changes by version |
| [Verification records](LOGS.md) | Release-specific evidence and acceptance boundaries |

Earlier maintenance notes are preserved in the [historical context snapshot](https://github.com/troainc/Bifrost-Server-Manager-Public/blob/5c3ccddf57081739af014f792016abb90af952dd/CONTEXT.md).
