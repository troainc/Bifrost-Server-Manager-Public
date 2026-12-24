# Standalone installation and first game server

Use Debian or Ubuntu x86-64 with systemd. Open the [published release](../README.md#release-status) you intend to install, download its installer, and verify its checksum before running it. Follow the installation instructions for that release.

The bootstrap uses administrator access to prepare approved prerequisites. The panel runs as `bifrost` in rootless Docker. Game services run separately as `bifrost-games` in rootless Podman.

## Docker and Compose on a dedicated VM

For existing independent panels, use the [panel update guide](Automatic-Panel-Updates.md). Older panels need one terminal upgrade to get the Hosts button. On Debian 12, go directly to 56.36 or later.

**Published Alpha 56.34** needs a working rootless Docker installation with the Compose plugin. The separate testing prerequisite bundle has expired. Stop if its verification fails. Leave signature verification and the system clock intact. An administrator can prepare the tools from Docker’s official [Debian](https://docs.docker.com/engine/install/debian/) or [Ubuntu](https://docs.docker.com/engine/install/ubuntu/) repository following its [rootless guidance](https://docs.docker.com/engine/security/rootless/).

**Alpha 56.36 guided installation.** The steps below apply only when the installer offers this prompt.

1. Start with a dedicated Debian 12 or Ubuntu 24.04 amd64 VM. Use the verified release installer with `--instance`. It manages the Compose project, certificates, service accounts and protected configuration.
2. At **Install Docker and Compose on this VM? [y/N]**, review the package changes. Type `y` and press Enter to allow Docker’s signed repository and packages. Enter alone declines. The system Docker service and socket stay masked. Bifrost uses its own rootless daemon.
3. If it detects existing runtime data or another package source, stop and review the message. Preserve existing containers and files. Ask your administrator to provide rootless tools or use a clean VM.
4. Wait for **Prerequisites ready**, **Panel services healthy**, **Local Host prepared** and finally **Installation ready for browser setup**. Open the HTTPS address it prints. Normal installation asks about license testing in the browser. A changed installation disclosure still needs review.

## Independent standalone machine

1. Install with `--instance`. Keep the terminal open through **Local Host prepared**. Default panel HTTPS is `https://YOUR-HOST:8443/install`. Verify the server's generated public certificate before trusting it in a browser.
2. Select **Run independently**. Create the first administrator, configure MFA and save recovery codes. Review the platform terms/disclosure, then activate the free license. In an installation-test build, separately authorize the disclosed testing check-ins when requested; analytics remains optional and off.
3. At **Connect your hosts**, approve the isolated local Host and the bundled signed game catalog, then select **Set up local Host**. No pairing code, external master membership or copied Host command is needed for this prepared standalone path.
4. Wait for **Local Host online · reviewed catalog approved**. This requires the real Agent's authenticated heartbeat; an enrollment request alone is not readiness. If you entered the panel early, the same completion step remains under **Hosts → Local Host setup guide**. On an Instance, **Add host** also opens this automatic setup/status; manual pairing is offered only when no automatic Host was prepared.
5. Open **Blueprints → Ready to install → Choose a host and install**, or **Game servers → Create instance**. Choose a reviewed recipe, online compatible Host, resources and game ports. Review that game's terms, preview placement, confirm and create it. The action is recorded automatically in the audit log. Draft/candidate definitions cannot be accepted into an executable catalog from the browser.
6. Follow the installation job until readiness, then test the player connection. An online panel/Host or startup marker alone does not prove a player can join.

## Capacity and player access

The reviewed Torch recipe reserves 6 GiB of game RAM and 3 CPUs and estimates 20 GiB of game-data storage plus a 0.5 GiB margin. Budget separately for the panel, cached images, saves, and backups. The creation screen shows the Host's effective limits and free-space report. CPU and memory reservations are enforced by Host policy. Storage estimates are advisory. Filesystem errors still stop the affected operation.

Game ports are operator choices. Torch defaults remain UDP 27016 (game) and 8766 (Steam); 2750 is one site's selection, not a global requirement. The selected Torch game port is used internally and on the Host. Players connect to the Host's LAN IP and chosen game port. Allow additional disk for runtime image cache and extraction, beyond the game storage floor. Remote players need its public address and a matching router/firewall forward; panel HTTPS does not transport game UDP. Keep the Agent/database private.

## Connecting to a separate Controller

Choose **Connect to a Controller** only if a fleet administrator supplies that panel's HTTPS address. Verify its Node ID/signing identity, activate this Instance's own license, then use a fresh one-time code from that Controller's **Hosts → Add host**. The parent administrator approves the connection request. The prepared worker completes the signed join and starts its Agent after approval. Create games in the parent panel after the heartbeat. The TROA licensing-service URL is not the fleet pairing address.

## Manual / remote Host-only installation

Use `--host` as a dedicated non-root game-service account with a protected Node.js 24 executable, rootless Podman, subordinate IDs and a working user systemd bus. It installs no panel. The downloadable x86_64 catalog has no arm64 game recipes; do not infer game support from generic Agent architecture support.

Use the matched checksum-pinned Host command shown by this release's panel. `curl` is available from administrator bootstrap. A custom protected runtime can be selected with `BIFROST_NODE_BIN=/absolute/path/to/node`; it must be Node 24. Do not run the Agent as root, share the panel Docker account/socket, or grant the game account sudo.

Account/path preflight runs before connection prompts. Enter the exact panel HTTPS origin (including its port). Certificate trust and Controller identity are checked before the five-digit Host code is requested; this is separate from six-digit MFA. For a self-signed Controller, securely obtain its **public** certificate PEM, provide its path at the CLI prompt, and compare its SHA-256 fingerprint independently on the panel server. Do not supply a private key or disable TLS verification. Enrollment and the ongoing Agent retain that certificate trust. System-trusted HTTPS can leave the certificate prompt blank. The prompt needs a readable local file path (for example `/home/game/panel-cert.pem`), never the panel URL. The standard panel public certificate is `/home/bifrost/.local/share/bifrost/secrets/panel-cert.pem`; its directory is private, so the panel administrator must provide only this public PEM copy to the game-service account using their authenticated administration channel. Compare `openssl x509 -in PATH-TO-PUBLIC-PEM -noout -fingerprint -sha256` on the panel and game machine. Never copy `panel-key.pem`. A filename alone does not establish trust; the independently verified fingerprint must match, and the HTTPS address must match the certificate hostname/IP.

Explicitly approve the bundled signed catalog in the terminal to enable game creation; skipping it leaves an enrolled monitoring-only Host. Existing policy and game profiles are preserved instead of replaced. A Controller/Hybrid remote request also needs that Controller administrator's acceptance. Codes expire after ten minutes and are one use; a saved pending request/receipt must be resumed rather than discarded.

## Diagnose / recover without wiping

The prepared local services run as `bifrost-games`. A VM administrator can inspect them without granting that account sudo:

```bash
su -s /bin/bash -c 'cd /; games_uid=$(/usr/bin/id -u bifrost-games); /usr/sbin/runuser -u bifrost-games -- /usr/bin/env HOME=/home/bifrost-games XDG_RUNTIME_DIR=/run/user/$games_uid DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$games_uid/bus /usr/bin/systemctl --user --no-pager status bifrost-instance-setup.service bifrost-host-agent.service' root
```

On Ubuntu, an administrator may use `sudo` for this OS/account invocation; that does not run the Agent itself as root. Use the same account environment with `journalctl --user -u bifrost-instance-setup.service -u bifrost-host-agent.service --no-pager -n 60` for diagnostics. Preserve secrets, receipts, ledgers and worlds. Never post credentials or full config files.

### Update Bifrost and its local game Host

Use **Hosts → your local Host → Updates**. Bifrost applies the selected signed release to the panel first. After the panel is healthy and the recovery checkpoint is complete, the installer-managed local Agent follows the same release when its jobs are idle. Bundled Blueprint catalogs follow the release. Custom catalog policies, existing game installations and worlds stay in place.

For a local Host prepared by an earlier installer, use the verified installer from the new signed release once as the VM administrator. Run `sudo bash ./install.sh --resume-local-host --upgrade`, or run `bash ./install.sh --resume-local-host --upgrade` from a root shell. This upgrades the local Agent and enables follow-up updates. View `systemctl status bifrost-local-agent-update.timer` and `journalctl -u bifrost-local-agent-update.service` if the Agent is behind. Separately installed Host Agents have their own update schedule.


Ubuntu 24.04 namespace restrictions are handled by a path-specific profile for `/home/bifrost/bin/rootlesskit`. Global AppArmor/sysctl protection remains enabled. A differing existing profile is preserved for administrator review. The bootstrap diagnoses unavailable rootless/user-systemd prerequisites instead of disabling protections.

Apply the same signed release to each component. A prepared local Host can enroll later or keep its current enrollment through an in-place upgrade. A full wipe is a separate destructive operation with review and `WIPE ALL`; ordinary reinstall is not a clean Host/database reset. See the public reset guide for incomplete versus enrolled setup. Bifrost does not provision hypervisor VMs; Windows public installation remains preview.

## Install from a verified local release bundle

Provision independently reviewed rootless Docker/Compose and OS prerequisites first; automatic Docker/Compose downloads are paused by [prerequisite security review](Prerequisite-Security-Review.md). The Bifrost asset mirror is not an air-gapped OS or vendor-game installer.

Copy only the frozen signed customer release assets to a physical absolute directory readable by the selected service account. Do not copy the offline private signing key, production secrets or a private master archive. Check both source revisions printed by verification against the approved candidate record.

```sh
bash /path/to/local/install.sh --verify-release /absolute/signed-customer-release
BIFROST_RELEASE_DIRECTORY=/absolute/signed-customer-release bash /path/to/local/install.sh --controller
```

Use `--instance`, `--hybrid` or `--host` only for the corresponding disposable test role. For a preserved-state test upgrade, use the matched local installer with `--update` and the same environment variable. Verification-only mode also exists on `update.sh`; it changes no accounts, installation, services or database. Every payload and the verifier remain signature/hash checked. Missing or unsafe local assets fail without fallback to GitHub. The local directory is carried explicitly across the installer's account switch; its public files must be readable by that service account. Normal Node/Docker/Podman/vendor prerequisites may still need their approved sources.

Complete [the customer acceptance checklist](Manual-Acceptance-Checklist.md) before any release approval. Do not run wipe/reinstall/reset options on retained data.
