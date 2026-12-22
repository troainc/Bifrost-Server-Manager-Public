## v0.1.0-alpha.56.29 - Valheim and Palworld (2026-12-22)

This testing build includes Valheim 1.0.2 and Palworld 1.0.3 with the signed runtime 57 catalog. New Valheim passwords avoid option prefixes that can prevent a restart. Existing installations retain their worlds and runtime pins. Review recipe changes on each Host before use.

## v0.1.0-alpha.56.28 - Game Placement and Stationeers (2026-12-22)

Server setup now accounts for existing CPU, memory, slot and port reservations before recommending a Host. The updated Stationeers recipe keeps its mod configuration in a dedicated writable file. Existing worlds and server layouts are preserved. New game recipes require matching Host approval.

## v0.1.0-alpha.56.27 - Game Server Controls (2026-12-22)

Testing release with inventory power controls, interactive game prompts, stopped-server Host port changes on compatible Linux Agents, Discord embed settings and live game telemetry. Game commands depend on the installed adapter. Changing published ports does not adjust firewall rules, router forwarding or game discovery settings.

## v0.1.0-alpha.56.26 - Dependency Security Update (2026-12-20)

This testing release updates semver to 6.3.2 for Babel and 7.8.6 for Fastify and Sharp. The panel update introduces no schema migrations, pairing changes or changes to game settings.

## v0.1.0-alpha.56.25 - Active Installations and Archive (2026-12-20)

Master lists valid licenses in Active installations and moves revoked and deactivated licenses into a separate searchable Archive. Existing license records and check-in history are preserved. The testing bundle version advances for Controller-to-Instance updates.

## v0.1.0-alpha.56.24 - DB-IP Licensing Workspace (2026-12-20)

Matching source metadata for the Master DB-IP licensing workspace. The signed testing release remains Alpha 56.23.

## v0.1.0-alpha.56.23 - Installation Reservation Recovery (2026-12-20)

Master and the Linux Host Agent check the failed game instance before releasing its reserved resources. Unrelated game profiles stay in place. Activity still requires authenticated inspection evidence, and blueprints show when a Host needs recovery before another installation.

## v0.1.0-alpha.56.22 - Palworld Install Recovery (2026-12-18)

Updates the controlled-testing recipes for Palworld (27199143), Valheim (27032955), and Stationeers (27493590). Each passed managed settings, restart, and stop checks on an enrolled Ubuntu Host. Host operators can approve a publisher-signed recipe revision using its current and proposed digests. Long downloads get one bounded retry after a transient job-lease renewal failure. The panel advertises managed Valheim and Stationeers settings and pins Linux Host commands to this release. Player join still needs a live client test.

## v0.1.0-alpha.56.21 - Recovery and Game Catalog (2026-12-18)

Master shows activity while waiting for an Instance to acknowledge an update, confirmed milestones during application, and a support reference for failed updates. Reviewed Linux game recipes now include Palworld, Valheim and Stationeers on newly approved Hosts. Game restores preserve existing runtime files.

## v0.1.0-alpha.56.20 - Update Recovery (2026-12-17)

This testing candidate keeps the expected file modes for known Compose credentials during checkpoint recovery and rejects an unusable localhost address during setup. Master shows the last confirmed update milestone while the Instance restarts.

## v0.1.0-alpha.56.19 - Operator Feedback (2026-12-16)

The signed updater can report verified execution milestones through an existing linked Instance bridge, including from Alpha 56.17. Reporting a milestone cannot authorize an update and an unavailable bridge does not interrupt the verified update. Debian and Ubuntu continue to use the same signed testing bundle.


## v0.1.0-alpha.56.17 - Operator Workspaces (2026-12-16)

Testing candidate metadata for the shared Master and customer panel layouts. The update status panel follows the paired Instance’s reported stages. Existing checkpoint verification, approval and recovery rules apply.

The public package contains the installer and compiled release artifacts. Use the signed testing release when it has been published and verified. Debian and Ubuntu use the same signed bundle. Existing Instances use an in-place panel update, and Host Agents update separately.


## v0.1.0-alpha.56.16 - Checkpoint Management (2026-12-14)

Paired Instances report release checks and blockers. From Hosts, administrators can check for updates, view recovery points, archive an older checkpoint or change the active limit from 2 to 10. The default is 3. The Instance verifies encrypted checkpoints and moves older ones to its local archive as needed before an update. Archives still use disk space.

Use the [Debian and Ubuntu testing instructions](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager#testing-installation). If an older updater has reached its previous checkpoint limit and offers no update, use the signed in-place update once. Keep the existing pairing, recovery data and keys. Host Agent and game updates remain separate. See [linked update controls](Docs/Automatic-Panel-Updates.md).

## v0.1.0-alpha.56.15 - Operator Workflows (2026-12-14)

This testing release adds searchable game and Host selection, scoped schedules, clearer backup and file operations, and guided Instance pairing and license setup. It also updates content provider actions. Minecraft package lookup does not install server packs.

Use the [TROA testing instructions](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager#testing-installation) for fresh Debian and Ubuntu installations. For an existing paired Instance, use the panel update option when it offers this signed release. Host Agent updates remain separate.

## v0.1.0-alpha.56.14 - Integrations Workspace (2026-12-10)

Matched installer candidate for the shared Integrations redesign. Both Bifrost editions use the new Workshop lookup, TROA project library, provider directory, and extension consent views. This commit supplies build metadata for customer packaging.

## v0.1.0-alpha.56.13 - Instance Panel Updates (2026-12-10)

Local candidate for opt-in panel updates from a paired Controller. The Instance verifies the exact signed update request and uses the installer recovery workflow to apply the release. The current public signed installer remains Test 54.

## v0.1.0-alpha.56.12 - Blueprint Gallery (2026-12-10)

Build metadata for the private Blueprint Gallery source candidate. The gallery adds full game covers, variant selection in a dialog, separate game and variant favourites, and a games-per-page selector. The signed Test 54 installer remains the available customer download.

## v0.1.0-alpha.56.11 - Asteroid Construction (2026-11-29)

Matched Alpha 56.11 candidate metadata and documentation for World Designer Studio editing, hollow asteroid rings/belts, bounded voxel construction, the wider Gate workspace and existing-license product checkboxes. Local Torch acceptance generated and cold-reloaded 224 asteroids plus a Moon with matching voxel hashes.

This repository contains distribution metadata and operator documentation. Private application source, game/Workshop assets and generated worlds are excluded. This source update does not publish a new signed installer or enable production world construction; signed Test54 release assets remain unchanged. See [World Designer Studio notes](Docs/Alpha-56-World-Designer.md) for capabilities and limits.


## v0.1.0-alpha.56.10 - World Editing Tools (2026-11-29)

Asteroid rings/belts now use seeded, instanced stone-textured rocks with hollow centers. All body kinds support direct 3D dragging. Selected planets, moons, rings and belts have drag resize handles, live size preview, bounded size policies, fixed centers, Escape cancellation and Undo; ring radius and width scale together. Existing numeric fields remain available. Local native-GUI and build verification only; original saves, accounts, pairing and game servers are preserved. Asteroid materialization remains unavailable, and this candidate is not pushed or deployed.

Local review candidate: asteroid rings and belts no longer inherit planet terrain, water, atmosphere or Planet view. Legacy saved rings with planet definition names render as hollow annuli with ring-shaped selection guides; new rings use the Asteroids definition and no planet diameter. The editor shows asteroid controls and the full ring span. Existing planetary bodies and original saves remain unchanged. Asteroid materialization remains unsupported; this fixes the design preview only. No push or deployment.

## v0.1.0-alpha.56.9 - License Product Access (2026-11-29)

Local review candidate: assign Bifrost products with checkboxes on the owner’s existing license. Product access and donation levels autosave through the existing authenticated, audited endpoint; unassigned products default off and failed saves restore the prior choice. No additional license key is created. Previous Gate workspace refinements remain included. No push, deployment or live license change.

## v0.1.0-alpha.56.8 - Gate Workspace (2026-11-29)

Local review candidate: Gate now fills the available workspace, with a compact page heading, consolidated editor tools, independent object/property panes and readable 3D distance columns. The global navigation is unchanged. Existing accounts, pairing and game servers are preserved. No push or deployment of this candidate is authorized; local verification and owner review come first.

## v0.1.0-alpha.56.7 - World Studio (2026-11-29)

Matched candidate metadata for authenticated visual streaming, embedded image loading and Studio toolbar layout repairs. Visual content stays in operator-owned private storage and is not included in this repository or public downloads. Existing accounts, pairing and game servers are preserved. Playable-save construction still requires a supported worker; no new signed installer or gameplay acceptance is claimed.

## v0.1.0-alpha.56.6 - World Studio (2026-11-29)

Live integration follow-up: a wider Studio canvas, complete Studio form styling and isolated editor state during autosave and draft recovery. Global navigation and existing server state are preserved. Matched candidate metadata only; no game/Workshop assets, private application source or new signed release is included. Playable save generation still requires a supported construction worker.

## v0.1.0-alpha.56.5 - World Studio (2026-11-29)

Matched candidate metadata for the authenticated Gate World Studio integration: revisioned saved designs, autosave, import/export and the full 3D authoring workspace. Visual content remains in operator-owned private storage, outside this repository and public downloads. A supported construction worker is still required for playable voxel-save generation; this metadata does not publish a new signed installer or claim gameplay acceptance. Existing accounts, pairing and game servers are preserved.

## v0.1.0-alpha.56.4 - World Studio (2026-11-29)

Matched source candidate for the World Studio Docker build-input repair. Both web build stages now receive their shared domain sources. This changes image build inputs only; existing settings, accounts, pairing and persistent volumes are preserved. Normal main builds may run. No new signed download or completed deployment is claimed by this metadata.

## v0.1.0-alpha.56.3 - World Studio (2026-11-29)

Source candidate for normal main builds. Adds World Studio design/import, Steam Workshop planet loading, 3D body dragging, live distances, overlap highlighting and clearer Moon textures/overlays, alongside Gate workspace and license/product-management updates. The World Studio construction service and standalone owner workspace remain an isolated local-review integration; they are not a production-authenticated world-generation endpoint. Runtime/gameplay and Linux construction acceptance remain limited. No signed Alpha 56.3 download has been published; immutable signed releases stay unchanged. Application source, game/Workshop assets, local worlds and publisher secrets are excluded from this public repository. See Docs/Alpha-56.3-World-Studio.md.

## v0.1.0-alpha.56.3 - World Studio

Local source candidate with a refreshed Gate controller and a companion plugin for every participating Torch instance. Independent hosting is supported by separate enrollment and authenticated reports/configuration previews. Direct gameplay remains unfinished. Existing signed releases remain immutable.

## 2026-11-28 — v0.1.0-alpha.56 - Settings & Access Overhaul

Prepared the local Alpha 56 source candidate: flat Settings workspace, granular file permissions, Agent-enforced upload settings and consistent build identity. Private/public source metadata and changelog checks are matched. Main delivery enables normal builds; actual build/deployment outcomes and signed public publication remain separate. Test54 assets/pins, accounts, pairing and existing servers remain unchanged. See Docs/Alpha-56-Settings-Access.md.

## Native Linux game install test package

[Download Stationeers, Valheim and Palworld](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/download/v0.1.0-runtime.55/bifrost-native-games.55.1.zip) · [Install guide](Docs/Native-Survival-Install-Test-Package.md). Three signed blueprints, matched compiled Host candidate and guarded upgrade path; runtime and official SteamCMD downloads are automatic during game installation. This controlled test add-on preserves the current full signed application release. Existing Hosts need the included reviewed update and catalog approval before GUI installation.

## Previous candidate: Alpha 55 — UI Overhaul

Alpha 55 introduced the UI overhaul and Forge. [Changes and limits](Docs/Alpha-55-UI-Overhaul.md) · [Forge operator guide](Docs/Bifrost-Forge-Operator-Guide.md). The signed Test 54 download remains unchanged until a newer Alpha release is independently built, signed and verified.

Test54 replaces the storage waiver with installation disk-space recommendations. [Behavior, verification and limits](Docs/Test-54-Storage-Recommendations-2026-11-23.md). Disk estimates are advisory; signatures, resource policy and fleet isolation remain enforced. Prior releases remain immutable.

Current main includes the [SE2 Host preparation guide](Docs/SE2-Host-Preparation.md)
for new candidate packages. Main-branch build results are separate from the
published signed Test 54 download; rebuilding does not replace its release assets.

Test 53 consolidates browser onboarding and safely recovers an explicitly approved empty revoked local Host. [Onboarding and pairing](Docs/Test-53-Onboarding-and-Pairing-2026-11-22.md).

Test 52 repairs automatic local Host checksum parsing and canonical release checksum bytes. [Repair and recovery](Docs/Test-52-Installer-Repair-2026-11-22.md).

Test 51 adds the compiled SE2 Online blueprint and explicit Linux Host preparation. [Prepare the Host and install SE2](Docs/SE2-Host-Preparation.md) · [Release scope and prerequisites](Docs/Test-51-SE2-2026-11-22.md). Full all-Steam/AMP3 scope remains unfinished.

Older delivery notes below are historical.

Test49 is delivered for owner acceptance: readable Frost glass, shared action toasts and corrected AMP multiline entry. [Delivery record](Docs/Test-49-Delivery-2026-11-15.md) · [Full harsh audit and ratings](Docs/Readability-Feedback-Audit-2026-11-15.md). Older release notes below are historical.

> **Test47 is delivered; Test48 readability/toast fixes are in verification.** [Current delivery and limits](Docs/Test-47-Delivery-2026-11-15.md) · [Follow-up](Docs/Test-48-Delivery-2026-11-15.md) · [Original artwork/prompts](Docs/Bifrost-Artwork-2026-11-15.md). No Test48 delivery or full production certification is claimed.

Historical records below retain their original release dates/status; they do not represent current artwork approval.

> **Test45 is published and verified.** [Delivery evidence and manual acceptance](Docs/Test-45-Delivery-2026-11-15.md). Use the matched [Debian/Ubuntu install and update instructions](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager#testing-installation). Includes the Explorer, retained Console and game-management workflows. Host Agent updates remain separate; Gate stays opt-in experimental.

Historical release records below retain their original dates and status. That Test45 report describes its historical delivery.

> November 14 unreleased remediation candidate: [verified changes, harsh category ratings and remaining acceptance](Docs/Remediation-2026-11-14.md). This supersedes historical 8.0 judgments. Source changes remain local/unpublished; Test43 downloads and deployed services are unchanged. No paid services; owned Ubuntu test resources cleaned.

> Current Test43: [verified correction, delivery status and manual limits](Docs/Test-43-Delivery-2026-11-14.md). The [canonical TROA/ecosystem category review](Docs/Interface-Ecosystem-Review-2026-11-13.md) remains8.0/8.0. No paid service or PC workloads. Historical records follow.

> Test42 canonical TROA identity and shared Data/MH shell: [review and category ratings](Docs/Interface-Ecosystem-Review-2026-11-13.md), [exact automated evidence and delivery status](Docs/Test-42-Delivery-2026-11-13.md). Master/customer8.0/8.0 is a scoped design judgment; real-target manual acceptance remains open. No paid services or PC tests/builds. Historical records follow.

> [Historical Test 39 delivery and acceptance status](Docs/Test-39-Delivery-2026-11-13.md).

## 2026-11-13 — Signed Test 39 published and anonymously verified

Owner authorized the matched public testing release and website install/update instructions. PR 25 merged into main as 69b3f1e58622a037dea1cb10eac0ce121be23546. Immutable signed v0.1.0-installtest.39 (release 444484964) is published; all 25 assets anonymously downloaded over HTTPS match exact signed size/SHA-256. Frozen application source is 5d10c56212dcd00ef01d6be7464fd8018242b738, packaging source 5813fc986226135d7e5629c82f7ee9c2c30767c2. Installer SHA-256: 64c6b79b37cac1c55ff87036184a607e8f7958e1c54ba2864d8a5bcab83a28c1. Both exact offline bootstrap verifiers pass before publication. Prior releases stay immutable. Publication does not apply an update to any existing server.

The owner will test the public server manually. No existing customer installation, timer, Agent or game was changed; no stable promotion is implied. Full target updater/interruption/recovery, actual game/player/runtime, screen-reader and long-soak acceptance remain pending. All tests/builds run on hosted runners, with no PC runtime/WSL workload; the existing offline key signed only a small manifest and never left its original location. Large assets stayed off the PC. See Docs/Test-39-Delivery-2026-11-13.md. The prior scored audit records pre-publication history; this new owner-authorized delivery supersedes that hold.

> November 12 source candidate: [opt-in scheduled panel updates](Docs/Automatic-Panel-Updates.md). Testing runs remotely; this is not a published release or enabled setting. Existing Test 38 assets remain immutable.

> Signed Test 38 Node security testing assets and gated main-site commands are published and verified. Real installation and game acceptance remain open; see [release evidence and remaining checks](Docs/Test-38-Node-Security-2026-10-23.md).

> Test 37 public package and main-site Debian/Ubuntu install/update commands are live and verified. [Delivery evidence and manual acceptance](Docs/Test-37-Rollout-2026-10-22.md). Panel updates preserve data and leave enrolled Hosts/games running; no real customer update was performed.

> Test 36 testing delivery is verified. See [release evidence, in-place update command and remaining testing checklist](Docs/Test-36-Rollout-2026-10-22.md). Existing data and prior releases are retained. Host updates and stopped-game Console plugin installation are separate; general release and real-game acceptance remain pending.
> Local October 22 candidate: continuous Console, separately delegated Torch commands and stopped-server mod/plugin ZIP installation are implemented and tested locally. [Scope, evidence and target acceptance](Docs/Live-Console-and-Content-2026-10-22.md). Published installation assets remain unchanged.

> Local October 22 follow-up is unpublished. The modified working-tree installer must not replace the signed Test 35 asset. See [local validation and remaining checks](Docs/UI-UX-Remediation-2026-10-22.md).

## 2026-10-21 - Test 35 delivery verified

Test 35 UI fixes are deployed on the master and published as a new signed customer testing prerelease. Master account/security rows, mounted data, secrets, keys and branding match its retained checkpoint; all six services are healthy. All 33 application/prerequisite downloads match anonymous HTTPS hashes. Rebuilt private tests passed 262 with nine explicit skips; public 43 Node checks and exact-source hosted installer/image-store checks passed. Exact candidate and deployed image scans passed. Private hosted runners remain blocked by GitHub billing/spending limits. Human acceptance and general release approval remain outstanding. Frozen artifact sources and full preservation/verification evidence: Docs/Test-35-Rollout-2026-10-21.md. Documentation-only delivery uses [skip cd] to avoid an unnecessary restart.

## 2026-10-21 - Test 35 UI fixes prepared for authorized testing delivery

Test 35 includes shared scrolling, navigation, responsive registry/field labels, modal focus and inventory-feedback fixes. It preserves existing data, accounts, cryptographic identities and installed runtimes. Prior release assets remain immutable. Publication and deployment evidence, and the remaining human checks, are recorded in Docs/Test-35-Rollout-2026-10-21.md; do not infer successful delivery from this preparation entry.

# Bifrost Server Manager — customer distribution

Bifrost manages customer Controllers, explicitly approved Hosts and game instances through signed jobs and reviewed local policies. The private TROA licensing/owner master is a separate deployment and is excluded from these packages.

## Current status

For testing releases, use the [TROA tester page](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager#testing-installation) for the checksum-pinned Debian and Ubuntu commands to install a fresh instance or update an existing panel in place.

Test 51 retains 22 signed download targets and adds the separately signed SE2 local-package blueprint. See the [release notes](Docs/Test-51-SE2-2026-11-22.md) for supported games, Host policy approval and the remaining acceptance checks. Gate remains opt-in and experimental.

The historical published prerelease is [Test 33](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.33). Its earlier acceptance and signature limitations remain historical; it is not evidence for this candidate. [Earlier delivery records](Docs/History/README-before-release-readiness-2026-10-21.md) are retained.

Read [supported scope and acceptance](Docs/Supported-Release-Scope.md), [update recovery and key rotation](Docs/Recovery-and-Key-Rotation.md), and [standalone installation](Docs/Standalone-Installation.md). The initial beta promise is Linux x64, one Controller replica, reviewed exact game recipes and explicit operator ownership. Native Windows packages, SE2, no-Wine SE1 and optional Gate/bridge integrations are outside this candidate's beta support promise pending their own acceptance.

## Artifact and update policy

Installer/updater code pins the candidate release signer and verifies a signed version/source/artifact manifest before executing a downloaded updater or loading customer packages. Customer code never downloads a private signing key. Initial bootstrap instructions must pin the exact installer checksum through an independently reviewed channel. Offline signatures authenticate bytes; they do not approve publication, manual acceptance or privacy policy.

Updates require the existing non-root service account and retained keys, stop platform writers, verify an encrypted PostgreSQL checkpoint, and journal configuration/schema changes. Recovery authenticates the checkpoint, creates a new database, restores exact configuration and keys, and preserves the original failed database. Escrow the separate recovery key and retain old images. Normal update/recovery never resets worlds, removes databases or runs a volume wipe.

## Verification and release

Run shell syntax/bootstrap synchronization, Python installer/signature/recovery regressions and Node diagnostic tests before packaging. The private build pipeline compiles matched public-only Controller/web/Host artifacts, verifies owner exclusion and exact image identity, records dependency/SBOM and scan evidence, and signs only source-bound local candidates with passing automated gates. Exact target OS/game/player, accessibility, production configuration/key escrow, qualified privacy review and external repository/CI approvals remain explicit requirements before rollout.

Use [AGENTS.md](AGENTS.md), [CONTEXT.md](CONTEXT.md) and [LOGS.md](LOGS.md) for current local work. Do not replace earlier release assets or describe source/fixture checks as customer machine acceptance.

Host prerequisite approval is an open release gate. Missing Docker/Compose are no longer downloaded automatically; see [prerequisite security review](Docs/Prerequisite-Security-Review.md). Existing host runtimes/data are preserved.

Use the [manual acceptance checklist](Docs/Manual-Acceptance-Checklist.md) to record the exact candidate's OS, upgrade, game/player, recovery, accessibility and approval evidence. It is also included in the compiled bundle alongside the read-only prerequisite inventory script.

### Additional native Linux game candidates

Stationeers, Valheim and Palworld have tested rootless Podman preparation templates. See [candidate status and requirements](Docs/Native-Linux-Game-Candidates.md). These do not change the current signed release or activate automatic installation.


## Changelog and public history

See the [changelog](CHANGELOG.md) for version/status notes and the [public commit index](CHANGELOG-COMMITS.md) for the exact history reviewed on November 30, 2026. Documentation updates do not by themselves publish or install a release.
