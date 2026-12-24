# Independent, scheduled and linked panel updates

## Independent Hosts button in Alpha 56.36

The published Alpha 56.34 and 56.35 installers predate this button. Use the existing manual panel update procedure to install the signed 56.36 release or later. Keep the release channel and installation directory unchanged. Use the manual fallback only when an update is not already running.

On an independent Instance with the service installed, open **Hosts → your local Host → Panel updates**. Review the installed version, target and release notes. Save open work and back up important data. Choose **Update now**, enter a fresh six-digit administrator authenticator code and confirm. Wait through the recovery checkpoint, panel restart and health check. Reload the panel and confirm the new version and local Host. Check the recovery status before retrying a failed update.

The local listener runs as the panel service account. It checks the local panel about every 15 seconds for one administrator-approved request. It does not turn on unattended scheduling. The web service only has a read-only updater directory. An active request must match the current standalone Host, panel version, release channel and signed release. Pairing authority and the administrator account are checked again immediately before applying. A pending request expires after five minutes or a panel restart. Update progress is recorded separately from the signed release and automatic scheduling policies.

For troubleshooting, run `systemctl --user status bifrost-local-panel-update.timer` as the panel account. To disable the listener, use `systemctl --user disable --now bifrost-local-panel-update.timer`. This stops future polls. Let any active update finish. The existing daily schedule and paired Controller each use their own separate authorization.

## One-time upgrade from 56.34 or 56.35

For an independent testing panel on the standard installation path, save your work and check your backup first. The panel briefly disconnects. On Debian 12 skip 56.35 and go directly to 56.36.

1. Open a terminal on the server and run `sudo -iu bifrost`. Enter your Linux password if asked. If you already use the panel service account, stay in that shell.
2. Run the following block as `bifrost`. It downloads the 56.36 installer, verifies the file, then starts the signed update.

```bash
(
  set -eu
  installer=$(mktemp)
  trap 'rm -f -- "$installer"' EXIT
  curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 https://github.com/troainc/Bifrost-Server-Manager-Public/releases/download/v0.1.0-alpha.56.36/install.sh -o "$installer"
  printf '%s  %s\n' 26505c6db02a245d7849c43c67cae4e8e48f9cf7507974d3ca7eb63bf6dca9cf "$installer" | sha256sum -c -
  bash "$installer" --update
)
```

3. Look for `OK` from the checksum check. Press Enter at the license testing and Master license URL prompts to keep your existing settings. If verification or recovery fails, stop and review the error before retrying.
4. When the update finishes, refresh the panel at the same address. Open **Hosts**, select the local Host and check **Panel updates**. Confirm version 56.36. **Update now** requires a newer eligible release.

## Existing installations

The supported Alpine PostgreSQL panel layout already supports a signed in-place update. It preserves accounts, MFA, configuration, credentials, database volumes and Host enrollment. A Controller update restarts panel services; it does not update or restart enrolled Agents or game processes. Earlier Debian PostgreSQL layouts still require separately reviewed backup/restore migration. Source-managed TROA master deployments use their deployment platform.

## New candidate

`automatic-panel-updates.py` adds an optional local systemd user timer. It is disabled until the local service account explicitly enables it. It checks once daily at 04:00 server time with up to ten minutes of jitter; missed windows are skipped. Stable is the default channel. Installation-testing users must explicitly select testing. Switching a testing installation to stable requires a manual reviewed transition; scheduling cannot downgrade or change channels.

The helper selects only a newer matching-channel release in the installed compatibility family from the fixed public repository. Stable major-version transitions and 0.x minor-version transitions require explicit manual review; a newer family does not hide a compatible update that remains available. It authenticates the pinned Ed25519 publisher, signed version-bound and expiring manifest, verifier bytes and exact updater bytes before execution. It refuses unverified files, unsupported unattended updates, insufficient space, unsafe checkpoints, interrupted recovery, changed policy or competing updates. The updater preserves encrypted checkpoints, image versions, databases and game data.

The updater retains licensing and disclosure settings in unattended mode. The signed existing recovery helper takes an encrypted checkpoint before applying changes. Failed or interrupted apply requires explicit recovery review; scheduling does not force rollback, remove a lock, replay an uncertain operation, or re-enroll a Host. Status is a bounded local JSON record and history is retained in the systemd journal. No inbound port, Controller Docker socket, master-initiated execution, credentials or arbitrary command interface is added.

## Use after a new signed release containing this helper is published and accepted

Run as the existing non-root `bifrost` service account. The helper is included at the fixed installation path in fresh bundles and installed by the matching in-place updater.

```sh
python3 "$HOME/.local/share/bifrost/scripts/automatic-panel-updates.py" enable --channel stable
python3 "$HOME/.local/share/bifrost/scripts/automatic-panel-updates.py" status
python3 "$HOME/.local/share/bifrost/scripts/automatic-panel-updates.py" check
python3 "$HOME/.local/share/bifrost/scripts/automatic-panel-updates.py" disable
```

Testing installations use `enable --channel testing` after explicitly choosing to accept future signed testing releases. `check` verifies a plan without applying it. `run` uses the saved local policy and applies at most one newer release. Disabling prevents future scheduled starts; it does not kill an update already applying. Inspect `journalctl --user -u bifrost-panel-update.service` for outcomes and the retained recovery journal before retrying after interruption. The administrator controls checkpoint escrow and disk maintenance.

This source candidate does not modify Test 38 assets, install/enable any timer, update a remote machine, publish a new release or add automatic Host/game updates. Test 38's immutable updater lacks the new unattended marker and is refused by the helper. A new matched signed release is required.

## Validation

No checks execute on the owner's PC. Hosted Python tests use temporary signed fixtures to exercise channel/consent, exact-version apply, substitution, signature/signer/expiry refusal, downgrade, interruption, storage/checkpoint bounds, destinations and cleanup. Existing installer, recovery and image-store suites remain required. Real systemd timer execution, concurrent manual update, lost network/power, preserved accounts/MFA/keys/Host/game state and operator recovery acceptance must pass on the designated server before production approval.

## Operator failure codes

Local status/journal diagnostics contain bounded codes rather than exception text, credentials or paths. `storage-low` requires free space; `checkpoint-review-required` requires reviewing/escrowing retained checkpoints; `recovery-required` requires the existing explicit recovery procedure. `manual-update-required` means the signed target predates unattended support. `channel-mismatch` requires a reviewed channel transition. Publisher/signature/artifact errors refuse all execution. Timer setup failure revokes saved automatic-update permission. An `update-apply-failed` outcome requires checkpoint/journal review before another attempt.

`version-family-review-required` means the available newer release changes the stable major version, or the minor version of an initial 0.x release. Review the new release and upgrade explicitly; scheduled consent covers compatible-family updates only.

Release discovery follows up to five 100-release pages, bounding each response. If that history is still truncated, `release-discovery-limit` refuses the check instead of claiming the installation is current. Review release history explicitly; no asset is executed on an incomplete discovery.

## Checkpoints and release diagnostics

After upgrading both sides to a release with checkpoint management, open **Hosts → Instance panel updates** on the paired Controller. Existing local linked-update consent and the pinned Controller key are required. The Instance polls outbound about once a minute. The Controller never connects to the machine directly.

- **Check for updates** queues a fresh release check. The dialog distinguishes last contact from the last successful check and explains blocked checks. Checks normally reuse results for 15 minutes or 5 minutes after failure. Requesting a check bypasses the cache and leaves the active checkpoint set intact.
- **Archive** verifies one selected checkpoint on the Instance, then moves its directory into `archived-update-backups` on the same filesystem. Only the active list and the number of archives in this directory are reported. Older manually escrowed folders are outside this count. The newest checkpoint and the one named by the recovery journal remain protected.
- **Change retention** sets a local active limit of 2–10 (default 3). The next update verifies the oldest eligible checkpoints and archives enough of them to reserve one slot. Lowering the limit does not move anything immediately. Standalone installations can set the same integer in a private service-owned `checkpoint-retention.json` file under the installation root.
- The Instance verifies the encrypted envelope HMAC and SHA-256 before and after each move. It refuses untrusted paths, conflicting archive names or an incomplete recovery journal. The archive preserves all files. It **does not free disk space** or replace an independent backup. Keep the recovery key separately escrowed. Restore, deletion and external backup transfers remain local operations.
- Every request is scoped to the paired Instance, installed version and channel, signed, and expires after 15 minutes. Archive and retention requests require fresh administrator MFA. The Instance checks the expected policy before acting and rejects replayed requests. A missing receipt after an interruption requires checking the inventory before retrying.

Older updaters can still apply an offered compatible panel upgrade. If the previous three-checkpoint limit prevents any offer, use the signed in-place update for the first compatible release from the Instance console. An older updater cannot receive a remote maintenance request. Keep the existing pairing and all recovery data.

## Controller-requested updates for a paired Instance

From Alpha 56.18, the signed updater reports download, verification, checkpoint, image load, and restart milestones through the authenticated Instance bridge. The parent accepts milestones only for its matching applying request. Alpha 56.17 Instances can report these milestones while installing the new release. Local and scheduled updates do not report linked progress unless they are executing that approved request. If the bridge is temporarily unavailable, the update continues and Master retains the last reported milestone. A completed receipt and the matching installed version confirm success.

When candidate image tags are distinct from the installed stack, the updater imports and verifies the new images before it pauses the panel. If the tags overlap or cannot be established, it creates the recovery checkpoint before importing images. During checkpoint creation and restart the local updater bridge is offline, so Master retains the last confirmed stage until the replacement panel reports its health. The checkpoint still contains the database, configuration and keys.

Use a release that includes the linked updater on both the parent Controller and the Instance. Existing installations first need the normal signed installer update. Have a newer signed release on the same channel for the acceptance test.

On the Instance, the local Bifrost service account enables linked updates and supplies the paired Controller's Ed25519 fingerprint. In the Controller panel, find it under Deployment in the public pairing identity.

```bash
python3 "$HOME/.local/share/bifrost/scripts/linked-panel-updates.py" enable --channel testing --controller-key-id ed25519-sha256:<fingerprint>
```

After the Instance checks in, open **Hosts → [Instance name] → Instance panel updates** on the parent Controller. Review both versions, choose **Request panel update**, then confirm with a fresh authenticator code. The Instance must find and verify the selected release on its configured channel. Watch the dialog for the result and check the new panel build on the Instance once it is healthy. The Host Agent and games use their existing lifecycle.

Run the same helper with `status` to check the Instance's local consent and last request receipt, or with `disable` to stop receiving requests. A panel restart can interrupt status delivery. The next check reports the saved result. If the local updater reports a failed or interrupted change, examine its journal and retained checkpoint before submitting a new request.

Linked updates use the existing signed release and recovery checks. The Instance approves the Controller key locally and independently checks the signed request, exact target and expiration. Its helper communicates outbound through the existing pairing and never accepts a URL or executable command from the Controller.

## Recover an interrupted 56.19 panel update

Download the installer for the signed maintenance release and verify its SHA-256 against the release instructions. Use a terminal on the affected Instance. Run the verified installer with `--recover-panel` as the existing `bifrost` account, for example `sudo -u bifrost -H bash /readable/path/install.sh --recover-panel`. The installer authenticates the standalone recovery helper against the pinned publisher before running it. The existing journal shows the checkpoint ID. Confirm that exact ID by typing `RECOVER` followed by a space and the ID. Keep the original database and checkpoint available until the panel is healthy.
