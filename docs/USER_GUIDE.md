# Bifrost Server Manager operator guide

## Choose a deployment role

| Role | Use it when |
| --- | --- |
| **Controller** | You want a web panel that manages separately enrolled game Hosts |
| **Standalone Instance** | You want the panel and a prepared local Host on the same Linux machine |
| **Host only** | You already have a Controller and want to add a game machine |

Choose the checksum-verified installer for your [published release](../README.md#release-status). The automatic Debian and Ubuntu x86-64 setup uses separate unprivileged accounts for panel and game services. A separately prepared Linux game Host needs the supported Node.js runtime, rootless Podman, and a working user systemd session. [Installation and prerequisites](../Docs/Standalone-Installation.md)

## Set up the panel and Host

1. Open the panel at the HTTPS address displayed by the installer. If the certificate is self-signed, verify its fingerprint through your server administration channel before trusting it.
2. Create the first administrator, configure MFA, and store the recovery codes securely.
3. For a standalone Instance, approve the prepared local Host in the browser. For a remote Host, generate a one-use enrollment code in the intended Controller and confirm the Host's request there.
4. Wait until an authenticated heartbeat shows the Host online. Confirm that it has approved the signed catalog needed for the game.

## Install a game

Open **Game blueprints**, choose the game and a compatible online Host, and review the proposed CPU, memory, storage, ports, and vendor requirements. Follow the specific job in **Activity**. Test the player connection at the Host address and the game's selected port after startup. Panel HTTPS and game traffic use separate endpoints.

## Maintain an installation

- Review logs and job records for the affected Host or game before repeating a failed action.
- Use the matched in-place updater for panel updates. Read the release notes first and retain the verified recovery checkpoint and its key.
- Follow the release-specific procedure for Host Agent or game updates.
- Confirm backups can be restored to an isolated environment before relying on them in daily operations.

[Recovery and key rotation](../Docs/Recovery-and-Key-Rotation.md) · [Release acceptance checklist](../Docs/Manual-Acceptance-Checklist.md)
