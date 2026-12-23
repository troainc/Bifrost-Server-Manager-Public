# Bifrost Server Manager

Bifrost Server Manager is a self-hosted web application from The Realms of Asgard (TROA) for installing, operating, and maintaining dedicated game servers. Administrators use one browser interface to manage enrolled Hosts, install supported games, work with server files, and track jobs and backups.

[Installation guide](Docs/Standalone-Installation.md) · [Download Alpha 56.29](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-alpha.56.29) · [Documentation](docs/README.md) · [Changelog](CHANGELOG.md)

## How Bifrost is deployed

| Component | Responsibility |
| --- | --- |
| **Controller** | Runs the web panel, manages accounts and permissions, and coordinates jobs across approved Hosts |
| **Host Agent** | Runs on the machine that hosts games and applies the Controller's authorized jobs within local policy |
| **Blueprint** | Defines the game version, runtime, persistent files, ports, and actions for a reviewed installation |

A standalone Instance can host the panel and games on one machine. A Controller can also manage separate enrolled Linux Hosts. This repository is the public distribution for installers, deployment templates, and operator documentation. Bifrost application source and the TROA licensing service are maintained separately.

## Get started

1. Review the [supported platforms and game scope](Docs/Supported-Release-Scope.md).
2. Follow the [standalone installation guide](Docs/Standalone-Installation.md) for Debian or Ubuntu on x86-64 and verify the installer against the published release checksum.
3. Create the administrator account, configure MFA, and approve the machine that will run games.
4. Choose a compatible Host and signed Blueprint in the panel. Review the game-specific requirements and verify a player connection after startup.

For an existing installation, follow the [in-place update and recovery guide](Docs/Recovery-and-Key-Rotation.md). Panel, Host Agent, and game updates have separate procedures.

## Release status

The published customer prerelease is **v0.1.0-alpha.56.29 - Valheim and Palworld**. It is intended for controlled testing. Game compatibility depends on the exact Blueprint, runtime, and Host configuration. The [runtime 57 add-on](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-runtime.57) covers Valheim and Palworld. Stationeers and Space Engineers have [separate preparation requirements](docs/README.md#game-specific-guides).

## Third-party services

For reviewed Steam games, SteamCMD retrieves dedicated-server content through Steam. The optional Workshop lookup queries public item metadata for an item selected by an operator. Game downloads and content changes follow the applicable publisher requirements and the Host's approved Blueprint. See the [integration overview](Docs/INTEGRATIONS.md) for request scope and operator controls.

## Support and security

Report installation or documentation issues with the Bifrost version, operating system, game or Blueprint, and the exact error. Remove credentials, license keys, and personal data from logs before sharing. Report security issues privately through [GitHub Security Advisories](https://github.com/troainc/Bifrost-Server-Manager-Public/security/advisories/new) when available. [Public issue tracker](https://github.com/troainc/Bifrost-Server-Manager-Public/issues)
