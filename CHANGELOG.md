# Bifrost Server Manager changelog

Bedrock now uses the game's local NetherNet server information when a matching TCP port is published. Supported Linux Minecraft servers can report measured ticks per second. The installer waits for Ubuntu and Debian package locks during automatic security updates.

Use the [project README](README.md) for current installation instructions and [GitHub Releases](https://github.com/troainc/Bifrost-Server-Manager-Public/releases) for published assets. Historical entries describe the state of each version at the time of writing.

## Documentation

- Reorganized the public README, operator guides, release scope, and historical records. Added an overview of SteamCMD downloads and Workshop lookups.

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

## v0.1.0-alpha.56.36 - Independent Host Updates (2026-12-24)

Independent administrators can request a signed panel update from Hosts, confirm it with a fresh authenticator code and follow progress through the recovery checkpoint and restart. Notifications and the footer return to the same update. The installer fixes Debian 12 update compatibility. Earlier independent panels need one terminal upgrade to receive the new controls. Scheduled updates remain optional. Host Agents, games and worlds are unchanged.

## v0.1.0-alpha.56.35 - Independent Setup and Appearance (2026-12-23)

Independent administrators can review available releases in the panel. Fresh Debian 12 and Ubuntu 24.04 installations can install Docker and Compose with permission. Setup reuses current disclosure acceptance while keeping testing check-ins separate. Appearance settings now include workspace backgrounds, a header logo and text, and consistent dialog colors. The sidebar separates Documentation and Donate. Existing games and worlds are unchanged.

## v0.1.0-alpha.56.34 - Host Inventory (2026-12-23)

The Hosts list places connection status beside each name and shows panel versions and update progress in a separate shortcut. Open the Host for the full Agent version and heartbeat time. Search and status filters now update the visible totals. CPU, memory and disk readings, game recipes, ports and worlds are unchanged.

## v0.1.0-alpha.56.33 - Panel Navigation and Updates (2026-12-23)

A notice now tells you when an open tab needs reloading after a panel update. Reload existing tabs once to activate it. Hosts shows the installed panel and Agent versions separately. Update progress follows the current request. Selecting Integrations, Documentation, License management or Server files again returns to its starting view. Browser history protects unsaved changes in tracked forms. Overview shows the setup actions your account can use. This release keeps existing game recipes, ports and worlds.

## v0.1.0-alpha.56.32 - Fleet Navigation (2026-12-23)

Selecting Hosts from a Host opens the inventory. Reselecting a nested Settings, Activity, Backups or Automation page returns to its parent. At the top level the sidebar refreshes the current view. The Game servers badge keeps the fleet total when viewing one Host or paging through a larger inventory. This release also improves narrow-screen scrolling, labels and setup links. It does not change game ports, worlds or recipes.

## v0.1.0-alpha.56.31 - Interactive Consoles (2026-12-23)

The Game console sends native commands through a supported game input channel. Console availability depends on the game, the installed Agent, and any required bridge. The optional restricted Linux container terminal requires a matching Agent and Controller, explicit per-game Host opt-in and administrator MFA. It stays off by default. This update does not install mods or change game ports.

## v0.1.0-alpha.56.30 - Server Controls and Packages (2026-12-23)

Update the Linux Host Agent for installed-recipe port changes and game input. Operators can choose CPU, memory and a disk planning budget within Host policy. Forge publishers must provide current security evidence every 30 days to keep new installations available. Running games keep their worlds. Valheim Plus requires matching clients. Nexus ZIP uploads are staged for review.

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

Changelog clarified 2026-11-30. Matching distribution metadata was delivered through [PR #47](https://github.com/troainc/Bifrost-Server-Manager-Public/pull/47).

Changes:

- Integrated World Designer Studio with a wider Gate workspace and a corrected full-width expanded view.
- Direct 3D movement and resizing for planets, moons, asteroid rings and belts, with numeric controls, fixed centers and Undo.
- Hollow, stone-textured asteroid previews using the same seeded placement plan as construction.
- Real asteroid voxel generation in the isolated Torch worker, including count/diameter controls, overlap rejection, bounded placement, saving and cold-reload verification.
- Optional asteroid size settings retained by the Controller design schema; private world downloads exclude duplicate engine backups.
- Product access checkboxes on the existing owner license, with audited autosave, masked keys and independent donation levels.

Verified locally through the GUI: 128 ring asteroids, 96 tilted-belt asteroids and a 19 km Moon generated, saved and cold-reloaded. All 224 asteroid voxel SHA-256 hashes and six scalar settings matched. The private world ZIP contained 230 canonical world files. Eleven focused checks, three schema/build-label checks and worker/backend/master/customer web builds passed. The customer web output excluded master-only licensing code.

Availability: source and matching candidate metadata are on main. This does not publish a new signed installer or connect a production construction worker. Linux construction, player joins, runtime streaming and maximum-count workload acceptance remain open. Private game assets and generated saves remain outside Git; existing signed Test54 assets remain immutable. Existing accounts, MFA, pairing, original worlds and game servers are preserved.

This public repository contains distribution metadata and operator documentation. Private application source, compiled workers, game/Workshop assets, generated worlds and credentials are excluded. See [World Designer Studio notes](Docs/Alpha-56-World-Designer.md).

## 2026-11-30 - Public changelog reconciliation

- Reconcile the Alpha 56.11 World Designer Studio and asteroid-construction record with the preceding Alpha 56.10 editing and earlier World Studio candidates. Retain their version-specific capability and acceptance notes and keep Alpha 56.11 as the first versioned entry.

- Index public installer/distribution commits separately from release evidence. Source/candidate metadata does not publish a signed installer, enable production world construction or replace immutable Test54 assets and pins.

- No application source, generated world, game/Workshop content, installer script, recipe, signature, release metadata or runtime is changed by this documentation update.

Public history cutoff: [`ee4d3b33a289`](https://github.com/troainc/Bifrost-Server-Manager-Public/commit/ee4d3b33a2893fc4493680937cb53d2dd601542c). See the [complete public commit index](CHANGELOG-COMMITS.md) for dates, subjects and links.

Documentation-only reconciliation. Existing version numbers, release assets and installation state are unchanged.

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

## 2026-11-29 — Alpha point-build verifier alignment

The first Alpha 56.3 public installer check found that the canonical image verifier still rejected point-build tags while embedded copies accepted them. Aligned the canonical verifier to the same bounded version pattern; exact embedded-source equality and digest/image checks remain enforced. No signed release assets are replaced.

## v0.1.0-alpha.56.3 - World Studio (2026-11-29)

Source candidate for normal main builds. Adds World Studio design/import, Steam Workshop planet loading, 3D body dragging, live distances, overlap highlighting and clearer Moon textures/overlays, alongside Gate workspace and license/product-management updates. The World Studio construction service and standalone owner workspace remain an isolated local-review integration; they are not a production-authenticated world-generation endpoint. Runtime/gameplay and Linux construction acceptance remain limited. No signed Alpha 56.3 download has been published; immutable signed releases stay unchanged. Application source, game/Workshop assets, local worlds and publisher secrets are excluded from this public repository. See Docs/Alpha-56.3-World-Studio.md.

## v0.1.0-alpha.56.3 - World Studio (2026-11-28)

Local candidate for the Gate workspace and controller refresh, with route planning, topology views and an isolated Command Studio review. Every participating Torch instance requires the matching Gate companion, with independent hosting supported through separate enrollment and an authenticated controller connection. Gameplay travel remains incomplete.

## v0.1.0-alpha.56 - Settings & Access Overhaul (2026-11-28)

Alpha 56 source candidate for main delivery. Normal main-branch builds are enabled; a source push is not a signed downloadable release or a completed deployment. Existing signed Test54 assets and installer pins remain unchanged.

- Replace the busy Settings tab bar and stacked panels with one flat workspace, grouped navigation, compact form rows and a mobile section picker. Separate Installation, Email delivery, License and Privacy.
- Add a searchable account permission matrix, file-access presets and twelve granular file/game-settings permissions. Preserve existing full-access grants, automatic audit reasons, session revocation and last-administrator protections.
- Add per-server File uploads settings with autosave/toasts, editable Host-approved extensions and a per-file limit up to 32 MiB. Matched Agents enforce the saved private policy; older Agents show an update notice.
- Include native mixed file/folder drop compatibility, nested/empty folder support, visible errors and responsive transfer percentages. The native Windows drop gesture on live Bifrost remains pending; isolated browser checks and prior live picker/hash verification are separate evidence.
- Share the Alpha 56 build identity between Controller and web, match private/public candidate inputs, and enforce version/changelog consistency before builds. No accounts, pairing or existing servers are changed by source preparation.

## 2026-11-25 — Signed native games test add-on published

[Download the Stationeers, Valheim and Palworld package](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/download/v0.1.0-runtime.55/bifrost-native-games.55.1.zip). Includes three master-signed native Linux blueprints, the matched compiled Agent candidate, a guarded Test54 updater and installation instructions. All nine new release assets were downloaded anonymously and hash-verified. Signed catalog handoff and all three signatures independently verify against approved publisher 0c0369412260010ab125acf2f77a922a59aefbdb06d83d21b817bcf2ece8abfd. Exact owner shipping image loads 26 recipes: all 23 existing plus three new, without replacing existing authorities. Actual cold/runtime/SteamCMD/settings/restart/clean-stop checks pass; 23 guarded-updater checks pass using real archives and simulated systemd only. User will perform bfsm tests; bfsm Agent, accounts, pairing, disks and servers remain untouched. Restore/rollback, player joins and longer gameplay remain open. Whole application Test54 assets remain immutable; this controlled add-on is not a new full signed app installer. Private CI billing blockage remains external, with no security checks disabled. Live GUI deployment verification is pending this final catalog commit.

## 2026-11-25 — Published native Linux runtime

- Published the immutable runtime-only prerelease [v0.1.0-runtime.55](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-runtime.55), with verified anonymous download and a clean HIGH/CRITICAL vulnerability and secret scan.
- Corrected managed JSON settings read/save for Valheim and Stationeers. Added independent signed supplemental catalog loading and an operator approval helper that preserves existing identity and trust.
- Signed game catalog activation and the matched Host package are still being prepared; runtime publication alone does not activate an install recipe. Existing signed application releases remain unchanged.

## Unreleased — native Linux survival game candidates

- Added portable Stationeers, Valheim and Palworld Lab preparation templates and operator documentation.
- Recorded actual rootless Podman SteamCMD, settings, saved-world and stop/start verification.
- Runtime URLs are reserved and unpublished; normal signing, matched-build and Host approval gates remain. Existing signed releases are unchanged.

## 2026-11-25 — Alpha 55: UI Overhaul and Bifrost Forge

Candidate version: `v0.1.0-alpha.55`. Application source and distribution inputs are committed to main. The existing signed Test 54 release remains unchanged; these notes do not announce a signed Alpha 55 download or certify every game.

### Server workspaces and live telemetry

- Refresh fleet overview, server inventory, individual server workspaces and Host pages with game banners, clearer status, resource readings and consistent flat layouts. Keep the main menu unchanged.
- Add overall CPU, RAM, storage and player gauges, plus game FPS and simulation speed where an adapter reports them. Distinguish game-process usage from shared Host resources.
- Refresh visible Host and game-server pages through fleet events and bounded polling. Show report time, freshness, offline/reconnecting and paused states; stop background reads when hidden or offline. Unreported FPS and stale measurements are never invented.
- Replace content-area triangle disclosures with named buttons, dialogs and section navigation. Improve blueprint details, readable forms, console presentation and server file workflows.
- Add acknowledged per-file and overall upload progress for drag-and-drop transfers, with separate verification/commit states and retained completion feedback. Remote folder reads still depend on Host responses.

### Blueprints, artwork and installation

- Add branded game banners/logos, cached Steam artwork and administrator artwork replacement/reset controls. New catalog entries can use their own artwork without changing the main navigation.
- Clean up blueprint search and details. Keep definition-only listings separate from executable recipes and show SE2 configuration preparation even when no compatible Host currently approves its package.
- Preserve the guided Host selection, game/server/world settings and installation review flow. Retain selected values while moving between steps and keep readiness, resource, port and vendor-license checks before installation.
- Expand Space Engineers session settings and dedicated-server controls, add a separate Torch settings scope, and improve validated game-specific settings handling. Preserve protected paths, ports, credentials and unsupported-field boundaries.
- Show SE2 server, world and water configuration through its supported setup workflow. The current SE2 local-package loader remains pinned to 0.18.4; this is not an official Keen native Linux server or an automatic 0.18.5 upgrade.

### Players, Analytics and per-server Discord

- Add player search, identity/details, reported Steam IDs, IPv4/IPv6 address detection and optional local approximate geolocation. Kick/ban actions require the corresponding reviewed game bridge and authorization; count-only status queries do not supply moderation.
- Add per-server Analytics with 7/30/90-day ranges, activity timeline, session/player/playtime totals, period comparisons, country map/list, player rankings and detailed daily values. Refresh visible supported adapters automatically and label synthetic previews explicitly.
- Require recorded-session support for real Analytics; player-count polling does not manufacture historical sessions. Preserve authorization and transient-result limits. Do not collect Discord custom status text or chat bodies.
- Add independent Discord connections per server with webhook or bot delivery, bot channel selection, server display names, event preferences, explicit test notifications and delivery history.
- Encrypt stored Discord credentials, keep them out of browser drafts and game files, and distinguish queued/delivered/failed/uncertain sends. Webhooks use their configured Discord destination. Real external delivery still requires operator-provided credentials.

### Settings and feedback

- Add debounced autosave and success/error toasts for supported general, appearance, existing Discord preferences and saved draft workflows. Retain edits after failures and offer explicit retry.
- Keep game-setting drafts isolated by account, Host, instance and configuration scope; restore valid non-secret edits when reopening the editor.
- Keep applying real game changes, replacing credentials, installing games, lifecycle operations and sending external notification tests as explicit actions. Draft autosave does not restart a server or enqueue a Host write.

### Bifrost Forge — master publishing

- Add the master-only Blueprint releases workbench with Build package, Library, Validation, Releases, Delivery and Guide. Customer editions receive catalogs and do not expose publishing endpoints.
- Support one game or batches of up to 32 additions/withdrawals, Lab/Pilot/Stable channels, optimistic draft revisions, autosave, release notes and explicit recipient selection.
- Bind administrator-attested test reports to exact recipe digests and advertised targets. Require install, settings, start, stop/start, backup/restore and rollback evidence before publication; a successful schema check is not a runtime test.
- Sign immutable release envelopes and recipes with a separately configured protected Ed25519 publisher key. Enforce publisher permissions, existing authentication/MFA/CSRF checks and a durable publishing event ledger.
- Add purpose-specific subscriber credentials, authenticated HTTPS pull, recipient/channel/signature/expiry/replay checks, durable acknowledgement retry and offline catch-up within release validity.
- Atomically activate accepted catalog revisions and retain trusted older digests for existing previews/jobs. Withdraw affected recipes from new-install choices and recover through a newly signed higher sequence. Catalog receipt does not install or restart a game.
- Keep game files, private runtime archives, signing keys and production credentials outside public catalog releases. Existing Host policy approval and provider compatibility remain required.

### Bifrost Forge — templates and file preparation

- Add guided new-game and update forms backed by 23 signed recipe sources. Preserve copied runtime/provider fields, persistent-data layouts, ports and adapters; increment ordinary recipe patch revisions for updates.
- Provide reusable Minecraft Java, SE1 Torch and pinned SE2 authoring examples, portable package JSON import/export, an in-app operator guide and downloadable instructions.
- Stream private file uploads in chunks up to 8 MiB, show acknowledged-byte progress, and verify SHA-256 asynchronously. Enforce account isolation, exact offsets, an 8 GiB per-file limit, 20 GiB reserved staging total and 128 receipts.
- Import verified configuration text into safe relative default-file paths. Fill selected vendor-artifact checksums and sizes from verified staging receipts while retaining approved vendor URLs and separate Windows policies.
- Check package structure, runtime identities, resource/path/download policy, placeholder values and common embedded credential patterns before creating a Lab draft.
- Keep uploaded archives inert: staging does not extract or execute files, generate a provider, publish game bytes or make an unsupported runtime installable. Exported templates contain metadata and fingerprints rather than staged archive contents.

### Alpha compatibility, verification and remaining gates

- Continue the prerelease sequence as Alpha 55 while accepting legacy signed `installtest.N` versions. Keep stable users out of prerelease discovery and retain signatures, exact artifact hashes and update-recovery protections.
- Verify local template/configuration upload, checksum receipts, reusable-template and guide downloads, autosaved drafts and Lab draft creation. Focused tests cover authoring, staging authorization, release trust, replay rejection, delivery retry, restart reconstruction, withdrawal and recovery. TypeScript checks cover the shared packages, Controller, web and both Host Agents.
- Treat local demo telemetry, mocked notification delivery and isolated subscriber fixtures as scoped evidence, not real game/Discord/fleet acceptance. Missing adapters and unreported fields remain visible.
- Keep automatic test-Host orchestration, scheduled publication, new providers/settings adapters, signed artwork bundles, customer catalog pin policies and very-long-offline snapshot recovery as remaining work. Releases expire after 90 days.
- Preserve existing accounts, MFA, Host pairing, persistent worlds and volumes. No public vendor binaries, private application source or credentials are added by this distribution update.

[Alpha 55 scope and limits](Docs/Alpha-55-UI-Overhaul.md) · [Forge operator guide](Docs/Bifrost-Forge-Operator-Guide.md) · [Blueprint subscriptions](Docs/Blueprint-Subscriptions.md)

## 2026-11-24 — SE2 installation documentation

- Add exact private asset verification and existing-Host preparation guidance.
- Correct current scope to Test 54, the controlled-testing SE2 blueprint and advisory storage.
- Keep existing signed release assets, installer pins and recipes unchanged; no new target game acceptance.

## Unreleased - Frost, process telemetry and strict game adapters

- Restore distinct Host/game live measurements and full-range resource history; preserve missing/stale/offline states and history selection.
- Correct NULL-telemetry Fleet retention, bounded cold Host observations, shared settings receipts, console unavailable/filter states and owner action spacing.
- Add A2S/Bedrock queries, Source/Rust/Terraria/ARK typed settings, original navigation glyphs and a restrained Frost theme; retain permissions, recovery and canonical branding.
- Expand bounded catalog transport and safe unsigned Steam recipe tooling. 471 definitions/452 launch records do not imply universal automatic provisioning.
- Verification, actual artifact isolation, harsh ratings and remaining acceptance: [candidate audit](Docs/Frost-Telemetry-Audit-2026-11-15.md). No new release/deployment or enrolled Host change.

## Unreleased — November 14 audit remediation verified

- Pin the candidate Host runtime/archive and actual admission floor to Node 24.22.3; reject older patch versions and verify historical upgrade/preservation cases.
- Record shared customer UI/security corrections, measured regression scope, harsh category rerating and remaining real-target/release gates in Docs/Remediation-2026-11-14.md.
- No new signed public build, deployed update, timer change or immutable-release replacement. Installer source b61438f is the checked executable; this entry is documentation only. All owned Ubuntu test resources were cleaned; no paid services used.

## 2026-11-14 - Test43 verification complete, final delivery authorized

Frozen application6b398d7/public3d747f7 correct false cold-sign-in expiry while retaining real expiry/security cleanup. All remote334 enabled application regressions,149Python/66Node,497website units/build/types, both118-case shell matrices/75-73 accessibility states, actual expiry journeys, compiled isolation/scans and two authenticated restores pass. Unchanged Controller/Postgres IDs inherit42 real DB gates explicitly; two rootless cases/manual target acceptance remain open. Fresh encrypted master checkpoint and signed43offline verification pass. Preserve all prior assets/data/accounts/MFA/keys/enrollment. No paid service or PC workloads. Docs/Test-43-Delivery-2026-11-14.md is current; design judgment8.0/8.0 remains scoped.

## 2026-11-13 - Test42 canonical identity and ecosystem shell verified

Final product13a3a2a/public4f69b0c verified on existing bounded TROA capacity; no paid services or PC workloads. Actual TROA pixels preserved in frozen logo/favicon, Data/MH header/rail/typography, original six themes and guarded navigation retained. Final334 enabled application regressions, public149 Python/66 Node, website488, both118-case shell matrices and75/73 accessibility states pass. Earlier brand-name failure is retained; corrected final source passes. Review judgment8.0/8.0, not full production acceptance; two nested rootless and real-target/manual gates remain open. Signed42 offline verification passes. Delivery authorized and proceeding; preserve all data/keys/accounts and older releases. Docs/Test-42-Delivery-2026-11-13.md and Docs/Interface-Ecosystem-Review-2026-11-13.md supersede earlier candidate/identity judgments.

## 2026-11-13 — Verified Test 41 navigation, search and spacing

Both editions gain task-based navigation, responsive section selectors, consistent search/control geometry and flatter forms/inventories; master gains frozen TROA identity/favicon/default theme. Final remote checks and rendered review are recorded in Docs/Test-41-Delivery-2026-11-13.md and Docs/Interface-Production-Review-2026-11-13.md. Debian checkpoint recovery supports Python without extraction filters using validated private file copies. Automatic audit context needs no user-entered reasons. Manual target acceptance remains open; no paid service or PC workload.

## Unreleased — customer navigation/search review continuation

- Record shared-source candidate 2f2f719b9a87e3fed8958b3a44245dded096b98e: joined search control, explicit results, task navigation, consistent local sections, spacing and marked-draft protection.
- Keep customer Bifrost/Aurora separate from the new master TROA Frost identity.
- No higher rating or new passing evidence; verification is pending under no-payment/no-PC constraints.
- Documentation only. Existing public application assets, installation/update commands and tooling are retained.

## Unreleased — customer interface audit record

- Withdraw the earlier 7.9/10 visual rating and record the comprehensive shared-interface review.
- Separate captured geometry, actual screenshot review, synthetic workflows and owner target acceptance.
- Retain selected synthetic evidence and a conservative 6.9/10 rating for the last checked revision; latest source/rendered verification remains pending under the owner no-payment/no-PC constraints.
- Documentation only; published Test 40, installer/updater behavior and website commands are unchanged.

## 2026-11-13 — Signed Test 40 and TROA instructions verified live

Owner-authorized PR26 is merged as e8561996c04ba03d11cf642f1f827e1926b0076b. Signed testing release v0.1.0-installtest.40 (444602042) is published; all 25 anonymous HTTPS assets match exact sizes/SHA-256 and both bootstrap verifiers pass. Frozen application 96dafbca874da495bf9f51aaa48e14735afe97f3/public tooling 514950478f257475eb2635b60976e80431d2185f pass all matched hosted gates. Installer SHA-256 1c0c40ae1d1061d3b16195b3b7f53b1b02aedd320ce2f2f1fc849aae12fb5b36. TROA website PR130/5a8faed deployed; 488 hosted units/build/types and live four-command/password/no-store/no-wipe checks pass. See Docs/Test-40-Delivery-2026-11-13.md. Existing customer state, Agents, games, timers and every prior asset remain unchanged. Manual target/update-interruption/game/assistive-technology/soak acceptance belongs to owner; no stable promotion. No PC test/build/container/WSL work; offline key retained, only small manifest signed, no large local archive. Final docs use [skip ci] [skip cd]. This supersedes earlier candidate delivery holds.

## 2026-11-13 — Test 40 delivery authorized

Owner explicitly authorizes merging both UI review PRs, deploying the master, publishing the updated public build and updating TROA Debian/Ubuntu fresh-install and panel-only update commands for manual acceptance. This supersedes the UI candidate delivery hold. Prepare a new immutable signed Test 40; retain Test 39 and all older assets. Change only the matched release version in installer/updater/environment metadata. Preserve automatic-update opt-in, signatures, data/checkpoints, accounts/MFA, keys, enrollment, Agents and games. All tests/builds remain on hosted runners; owner manual target acceptance follows publication. Record exact evidence and delivery in Docs/Test-40-Delivery-2026-11-13.md.

## 2026-11-13 — Customer UI audit finalized

Customer design score improves from 5.3 to 7.9/10 after the shared-source redesign. Frozen application 914a5e1b8f87ec0d6093ea91a5b2071e687df86e passes all six hosted application workflows, including compiled-only customer packaging/owner isolation/recovery, 150 UI layout checks and 68 accessibility states with zero automated violations. Incomplete criteria and actual target acceptance remain manual. Docs/Operator-UI-Audit-2026-11-13.md records category ratings, source/evidence and a synthetic screenshot. This public change is documentation only; no private application/issuer source, installer/updater changes, Test 39 replacement, publication, deployed instance or timer change. No tests/builds/previews/containers/WSL ran on the owner's PC. Documentation closure uses [skip ci] [skip cd] because executable tooling is unchanged.

## 2026-11-13 — Customer UI redesign review candidate

Owner requests a harsh UI/UX audit, substantial changes and rerating, then will perform manual acceptance. The shared application candidate is built separately for master/customer on GitHub-hosted runners; this public repository receives its customer-facing audit record only. Private application/issuer source and credentials remain excluded. See Docs/Operator-UI-Audit-2026-11-13.md. Current Test 39 assets, installation commands and existing server state remain unchanged. No local testing/build/preview/container/WSL workload. Final hosted evidence and rerating are pending; candidate pushes/draft PRs are authorized, with no release promotion implied.

## 2026-11-13 — Signed Test 39 published and anonymously verified

Owner authorized the matched public testing release and website install/update instructions. PR 25 merged into main as 69b3f1e58622a037dea1cb10eac0ce121be23546. Immutable signed v0.1.0-installtest.39 (release 444484964) is published; all 25 assets anonymously downloaded over HTTPS match exact signed size/SHA-256. Frozen application source is 5d10c56212dcd00ef01d6be7464fd8018242b738, packaging source 5813fc986226135d7e5629c82f7ee9c2c30767c2. Installer SHA-256: 64c6b79b37cac1c55ff87036184a607e8f7958e1c54ba2864d8a5bcab83a28c1. Both exact offline bootstrap verifiers pass before publication. Prior releases stay immutable. Publication does not apply an update to any existing server.

The owner will test the public server manually. No existing customer installation, timer, Agent or game was changed; no stable promotion is implied. Full target updater/interruption/recovery, actual game/player/runtime, screen-reader and long-soak acceptance remain pending. All tests/builds run on hosted runners, with no PC runtime/WSL workload; the existing offline key signed only a small manifest and never left its original location. Large assets stayed off the PC. See Docs/Test-39-Delivery-2026-11-13.md. The prior scored audit records pre-publication history; this new owner-authorized delivery supersedes that hold.

> November 12 source candidate: [opt-in scheduled panel updates](Docs/Automatic-Panel-Updates.md). Testing runs remotely; this is not a published release or enabled setting. Existing Test 38 assets remain immutable.

## 2026-10-23 - Test 38 Node security testing release

- Pin fresh automatic Host setup to official Node 24.22.1 Linux x64 with a verified checksum; require the same patch floor for manual Hosts.
- The matched signed Test 38 package and all 28 assets were anonymously verified; the main-site tester gate serves its install and panel-only update commands.
- Existing Test 37 assets remain unchanged. Real installation and game acceptance remain open. See Docs/Test-38-Node-Security-2026-10-23.md.

## 2026-10-21 - Test 35 delivery verified

Test 35 UI fixes are deployed on the master and published as a new signed customer testing prerelease. Master account/security rows, mounted data, secrets, keys and branding match its retained checkpoint; all six services are healthy. All 33 application/prerequisite downloads match anonymous HTTPS hashes. Rebuilt private tests passed 262 with nine explicit skips; public 43 Node checks and exact-source hosted installer/image-store checks passed. Exact candidate and deployed image scans passed. Private hosted runners remain blocked by GitHub billing/spending limits. Human acceptance and general release approval remain outstanding. Frozen artifact sources and full preservation/verification evidence: Docs/Test-35-Rollout-2026-10-21.md. Documentation-only delivery uses [skip cd] to avoid an unnecessary restart.

## 2026-10-21 - Test 35 UI fixes prepared for authorized testing delivery

Test 35 includes shared scrolling, navigation, responsive registry/field labels, modal focus and inventory-feedback fixes. It preserves existing data, accounts, cryptographic identities and installed runtimes. Prior release assets remain immutable. Publication and deployment evidence, and the remaining human checks, are recorded in Docs/Test-35-Rollout-2026-10-21.md; do not infer successful delivery from this preparation entry.

## 2026-10-21 - Published Test 34 installation testing verified

Test 34 is published with 23 signed payloads and separate signed maintained prerequisites v0.0.0-prerequisites.1. All 33 public release files match GitHub digests and anonymous HTTPS downloads. Frozen application source 5314704a8ee3ee059598666bcc38a80d23d9a84a and final packaging f50e64d3b6c632f361f621f6476f77d22187fe40 remain explicit; later documentation does not change artifact identities. Public main installer and classic/containerd identity hosted checks pass (39685322465/39685322402). Actual twelve-tool signed preparation and retained-file refusal pass without starting a daemon. Fresh installs require explicit USE TEST PREREQUISITES consent with independent review/OS quota limits disclosed. Existing daemons/data are never replaced. Main website Test 34 Debian/Ubuntu version/hash/gate is deployed and verified. Independent security/source-license/privacy/custody, real target-server/game/player/recovery/accessibility and general release approval remain outstanding. Previous releases remain immutable. This record supersedes historical local-only publication status without turning fixture/source checks into human acceptance.
## 2026-10-21 - Authorized Test 34 delivery

The owner now authorizes push/publication of the testing customer release, main-site installation command updates and private master delivery for manual review. Earlier local-only restrictions are superseded for this delivery; general beta/stable approval is not implied. Preserve all existing data, accounts, keys, images and volumes. Existing global Docker is not upgraded. Private Debian database directories require logical restoration into NEW Alpine volumes before selecting them; never bypass the guard. Fresh public installs offer the separately signed maintained baseline only after explicit USE TEST PREREQUISITES consent, with independent review/target OS limits disclosed. See the private Docs/Test-34-Rollout-2026-10-21.md and public prerequisite review for final evidence. Publication/deployment status is recorded only after verification.
## 2026-10-21 - signed prerequisite acceptance complete

Separate local prerequisite v0.0.0-prerequisites.1 binds private tooling 145958b6a0b014e974d1e64077a7c99339cec5d6 and public verifier 678f172f90b219523283af4722d12e3269911121. Five signed payloads/twelve tools verify through both editions before/after Windows copy. Original HIGH findings are remediated; five raw module occurrences remain explicitly classified as four absent-code cases and one tested fixed backport, with zero unresolved findings. Rootless customer/private synthetic restart/restore/upgrade preservation, 97 selected upstream tests, 14 safety tests, full application 258-pass/two-skip Node suite, public 43 Node/97 Python including separately executed root cases and compiled customer browser fixture pass. Production quotas, independent review, fresh OS/game/world/off-host acceptance and external CI/governance remain manual. Installed global runtime, existing real data/keys/volumes and signed application artifacts remain unchanged. Nothing pushed/deployed/published. Later documentation commits do not change these signed source identities.
## 2026-10-21 - local prerequisite remediation

Current authority: resolve Docker/Compose locally and automate remaining safe checks; preserve every installed runtime, real account/database/world/key and volume; no push, deployment or publication. A separate v0.0.0-prerequisites.1 candidate is built from pinned upstream sources with dependency fixes and an upstream manifest-integrity backport. Symbol-aware/raw scans, mandatory upstream units, rootless customer/private synthetic runtime and preservation checks and browser fixture pass. Existing vendor downloads remain paused; independent maintained-build/source-license review and exact target OS systemd/cgroup resource-limit acceptance remain manual. The signed Test 34 application artifacts and their original source identities remain unchanged. Current prerequisite details: Docs/Prerequisite-Security-Review.md; private builder: scripts/prerequisites/README.md.
## 2026-10-21 - verified local follow-up candidate

Frozen private implementation 5314704a8ee3ee059598666bcc38a80d23d9a84a and public packaging 0d4a83a91f83d8b8a08c7d5a2110e7e0eec64e31 produce a new separately retained local Test 34 candidate. All 21 signed artifact hashes verify through installer/updater before and after Windows copy. Private Node regressions: 258 passed, two explicit skips; public: 43 Node and 92 Python including three separately executed root cases. Exact packaged HTTPS/migrations/grants/persisted keyring and edition isolation pass. Host prerequisite advisories remain an OPEN gate, so rollout readiness is 6/10 for each edition. No push, publication, deployment or production/customer data/key changes. Human checklist and independent host security approval remain required. Later documentation commits do not change the frozen signed source identity.

## 2026-10-21 — local release remediation

User authorizes local fixes and repeated automated re-audit for both private master and customer product, preserving all data. No push, deployment, publication, external settings mutation or production key change. Candidate Test 34 is unpublished; historical deployment/test-deferral entries below do not authorize current external actions. Current scope/evidence: Docs/Supported-Release-Scope.md and Docs/Recovery-and-Key-Rotation.md.

## 2026-10-16 - Published matched Test 33

Test 33 is published at https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.33 . Its 17 assets have exact GitHub size/digest matches; the installer, updater, checksum manifest, Linux Host archive and source provenance also match anonymous HTTPS downloads. Installer SHA-256: `57d7147a78a71a32bfa626b5632b1389d0dd40363efa595ba1647925c0a1add5`. Compiled private source: `e429321cfdae171cdd89a732111278e5c0b0fcbc`; immutable public packaging source: `3aca71d87fc4f9651a32175dcb25ea0074fa4d95`.

Controller, web and Linux Host ship the audit fixes and matching signed catalogs; the private owner registry/issuer is excluded from customer artifacts. All three exact customer image scans contain zero HIGH/CRITICAL vulnerabilities and secret findings. Compilation and package-integrity checks completed; test suites, manual UI QA, fresh Debian/Ubuntu installs and game acceptance were explicitly deferred. No new Windows distribution or customer machine update is implied. Prior release assets, production accounts/data and keys remain unchanged. The private master deployment completed on the matched source.

## 2026-10-11 - Test28 tester onboarding repairs

Owner authorizes fixes and verified publication before advancing the TROA Debian/Ubuntu commands. Instance Add host now opens automatic local setup/status and offers manual pairing only when automatic preparation is unavailable. Creation explains the eight-character trimmed reason and every disabling condition without changing server authorization. Manual enrollment validates directory ownership/modes before prompts, checks certificate trust/Controller identity before requesting the five-digit code, refuses certificate URLs with file-path guidance, and reports bounded actionable errors without stack traces. Retain strict TLS/hostname/fingerprint, symlink/ownership/private-state and duplicate Host guards. Existing data and Test27 assets stay unchanged. Fresh distro, compiled CLI/parent regressions, package scans and live publication verification are pending.

## Test27 - independent local Host onboarding and installation audit fixes

Complete standalone local Host approval/heartbeat while retaining license/MFA/CSRF and parent authority controls. Repair manual package extraction, Node24 and certificate trust; prepare restrictive Ubuntu AppArmor by exact runtime path and extract Debian archives without unavailable Python APIs. Explain catalog/Host/capacity errors, pending states and selected player ports. Publication and acceptance evidence remain separate from source verification.

## Install-test 25 release — published

The Ubuntu installer keeps `umask 077` for private credentials and explicitly sets the shipped public config directory to `0755` and regular config files to `0644` after installation. This lets PostgreSQL read its init hook and SQL file and lets non-root Control Plane processes read mounted config files. The matched Linux bundle and installer are published at [the install-test .25 prerelease](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.25). Customer VM acceptance remains pending; stable release is unchanged.

## 2026-10-11 - Publish install-test 24 and normalize checksums

Published the matched Controller/web bundle, installer, updater, and Host Agent as prerelease `v0.1.0-installtest.24`. Corrected the release `SHA256SUMS` asset to use the two-space GNU checksum format required by the Ubuntu installer. Release bundle generation now writes this format explicitly so Git Bash's `*filename` marker cannot break future client downloads. The stable release remains unchanged.

## 2026-10-08 - Torch port helper stopped-workload handling

The helper now stops and verifies the game before stopping its user Agent, while holding the Agent ledger lock. An already exited game skips the redundant stop command. Separate inspection, confinement and stopped-state stages identify the failing check; command failures expose only bounded command names, numeric exit status and timeout flags. Existing private backups, rollback, signed profile validation and world preservation remain enforced.

Twelve non-root disposable checks pass, including an already stopped game, workload-before-Agent ordering, service refusal restoration, startup rollback and the real 25-second child-process shutdown regression. Podman and systemd boundaries are simulated. A manual Host stop succeeded; this does not establish the exact cause of the prior coarse stopping-game refusal. Actual port application, readiness, heartbeat and player joining require separate verification. Existing release assets are unchanged; no customer identifiers, addresses, logs or secrets are published.

## 2026-10-08 - Torch port helper service-wait correction

The port helper now allows120seconds for user-service control, matching the established recovery helper. The original20-second subprocess limit could reject a graceful Agent shutdown while a heartbeat/provider call was still completing. Cleanup now preserves the original failed stage and rollback/evidence metadata, and reports whether service restoration succeeded rather than replacing the useful failure with a generic preflight error.

Ten non-root disposable checks pass. A real25-second child-process stop fixture reproduces refusal with the exact earlier published helper bytes and completes successfully with the corrected helper. Additional service-stop refusal and startup rollback checks verify failure-stage preservation, restored Agent and untouched game/world where appropriate. These fixtures simulate systemd/Podman; actual Host execution and player acceptance remain separate. Existing release assets, profile/image confinement and public-data boundaries are unchanged.
## 2026-10-08 - Preserving committed Torch game-port change

The explicit operator helper `scripts/change-torch-game-port.mjs --set-game-port INSTANCE_UUID APPROVED_BLUEPRINT_DIGEST NEW_PORT` supports the pinned automatic testing21 Host. It validates the committed non-root OCI profile against the existing signed Torch recipe and shipped Agent validators, checks port conflicts and unfinished jobs, retains private configuration backups and the original stopped container, then changes dedicated ServerPort, both host/container UDP bindings and persisted profile metadata together. It gracefully stops the game, recreates only its container with the same immutable image/confinement/resources/data mounts, waits for game readiness, and restarts the original Agent. Existing world, enrollment, Steam port and job ledger are preserved. Original provision request history is retained. Refusal/rollback output is bounded and contains no private configuration or raw logs.

Eight isolated non-root checks pass: production CLI with the shipped validators/catalog, readiness and idempotence; startup rollback; lost-rename-response rollback; unfinished-job/foreign-runtime refusal; XML ambiguity/range checks; consistent package/profile allocation; and port collision refusal. Podman/systemd boundaries are simulated. Actual Host execution, heartbeat and player connection require separate verification. Existing release assets are unchanged. This is an explicit maintenance helper, not a completed Settings UI or a global default-port change; the Controller's historical provisioning reservation is not rewritten. No customer identifiers, network addresses, private application source or secrets are included in public payloads.
## 2026-10-08 - Existing Torch world multiplayer repair

The explicit scripts/enable-torch-world-multiplayer.mjs helper enables PUBLIC in both XML settings of an approved, stopped existing Torch test world. It preserves both originals privately under the game-service account world-multiplayer-repairs evidence directory before replacement, and refuses running/foreign runtimes, active jobs, competing locks or changed state. Start and stop remain Controller operations. Ten local Linux checks pass, with Podman boundaries simulated; actual repair, restart and player joining remain separate. Future seed initialization requires a separately reviewed runtime change. Existing release assets are unchanged.

## 2026-10-08 - Recovery process visibility correction

The stopped-service guard no longer reads every same-account /proc/PID/exe link before checking Agent arguments. Linux ptrace credential checks can deny executable-link reads even when the process directory has the expected effective UID. The guard now checks every same-account command line directly for another Agent main script. Unreadable command lines still refuse; only vanished processes are skipped. No procfs, ptrace, service account or isolation policy is changed.

Eleven complete-path disposable recovery checks and ten unit checks pass. Two real Linux mixed-credential process fixtures additionally reproduce executable-link EACCES with readable command lines: the scanner runs non-root, accepts the unrelated restricted process and rejects an Agent-main-script argument. The local root launcher only creates temporary synthetic credentials; it runs no game service and all children exit. These fixtures establish the permission behavior and corrected guard, not actual Host recovery. Existing enrollment, files, lock archival and non-force network checks remain unchanged; release assets are immutable. Public payload contains no customer identifiers, private application source, keys or credentials.

## 2026-10-08 - Recovery network attachment correction

The recovery helper previously required no network attachments before installer removal. Podman 5.4.2 Init prepares networking before workload start; its network inspection can therefore list the never-started installer. The helper now accepts zero attachments or exactly the full-ID-bound, fully reviewed initialized installer with its expected name. Every foreign, additional, renamed, running or previously started workload still refuses. After removing that installer, network inspection must be empty; stale attachment state refuses and preserves retained files/lock. Non-force network removal uses the verified name after rechecking its full ID, preserving Podman 5.4.2's associated-container guard. Refusals may report only allowlisted failed network check names.

Eleven complete-path disposable Linux fixtures and nine public unit checks pass. The production review/apply CLI fixtures now include the initialized installer attachment, foreign/name/state refusal and stale attachment refusal after removal. The tested image's helper bytes match the final working helper. Podman and systemd boundaries are simulated; real Host recovery and game acceptance remain separate. No customer identifiers, private application source, keys or credentials are included in this correction; release assets are unchanged. This entry supersedes the preceding zero-attachment pre-removal assumption.

## 2026-10-08 - Reviewed never-started installer recovery helper

The separately invoked `scripts/recover-unstarted-provisioning.mjs` supports read-only `--review` and explicit operator `--apply-reviewed` modes for the known automatic testing 21 Host service. It repeats the complete signed-recipe, never-started OCI identity and sandbox review, requires empty installer download/server directories, an idle empty job ledger, the sole retained installer and an unused instance-owned bridge network. Existing ledger locks, custom units, foreign workloads, changed private state and unproved confinement refuse recovery.

Apply acquires the compiled Agent ledger lock, stops and verifies the exact Agent service, repeats review, saves private evidence, removes only the reviewed installer by full ID and its unused network without forcing network removal, then archives retained files, operation state and provisioning lock by same-filesystem rename. Enrollment, token, configuration and ledger bytes are preserved. It restarts the original service and does not queue a game or reconcile Controller reservations automatically. Invoke apply only after operator review and authorization of this scope; a read-only result alone is not cleanup authorization.

Ten complete-path disposable Linux checks passed with the exact shipped compiled validators, signed catalog, private non-root files and production review/apply CLI. Podman and systemd boundaries are simulated. Three additional recovery unit tests cover ledger/network refusal and bounded output. Actual Host recovery, Controller reconciliation and game/player acceptance remain separate and pending. Existing release assets and signed storage policy are unchanged. No customer identifiers, private application source or credentials are included in this helper or its public fixtures.

## 2026-10-08 - Podman initialized PID review correction

The read-only retained-installer reviewer incorrectly required a zero PID for an initialized container. Podman may record its OCI init process PID before workload start. Accept a bounded nonnegative integer PID while retaining initialized status, all three explicit false runtime flags, both zero lifecycle timestamps and every later signed-recipe, identity, confinement, resource, mount, network, game-absence and retained-lock check. Refusals identify only allowlisted failed state field names. CI includes the three reviewer unit regressions.

Five complete-review fixture tests pass using the shipped compiled validators, signed catalog, protected non-root files and production CLI. The fixture reproduces the original rejection and verifies the corrected full path, unsafe-state refusal and preservation of retained file bytes and permissions. Podman replies are simulated; actual Host confinement, update, recovery and game acceptance require separate verification. Release assets are unchanged. A successful read-only review alone does not authorize cleanup.

## 2026-10-08 - Read-only retained-installer review corrected

The tester downloaded and verified the earlier d252cbb helper, then received reviewPassed:false / REVIEW_REFUSED. No state was changed. Source inspection identified a helper bug: canonicalProvision returns an object, but the reviewer called JSON.parse on that object. The reviewer now accepts only the stored request object, preserving the exact UUID/digest, signed recipe, profile, sandbox, never-started state, OCI process, game absence and retained-lock checks. Refusals report a fixed check name and allowlisted code; raw errors, private file contents and child output stay hidden. Three focused tests pass, and a separate round trip using the shipped compiled testing21 canonicalProvision verifies the corrected representation. Actual tester review and testing21 Agent update remain pending. No cleanup/retry or policy change has been performed.

The owner will continue running the PuTTY commands. Codex cannot control the native PuTTY window or inherit its authenticated session. A direct read-only SSH connection reached the server but lacked trusted OpenSSH host/authentication state; no key, account, password or remote access configuration was changed. The owner requested a fresh-chat handoff after the corrected command.

## 2026-10-08 - Testing 21 published; real Host update and retained-state review pending

Published https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.21 from private compiled source 37ff4ad6e85fe956277f72d3785ed923c679ba59 and public packaging source 59c3c35a62487384f676d50ddc932092f7dfe1d4. All 28 published asset sizes/digests, fourteen anonymous downloads and the immutable installer match. Host ZIP SHA256 be6b513956e2c89b0160e4152c87c2b926512e6e36f9e25ad220929763861178; installer 001b430c9547554851c4fe74cee014316a1e84649a7e2a5434226d1d128e1ac7; updater source 5f54bac (full immutable ref in install.sh), SHA256 0e8b7c07bfa6a5b945f0138860bceef318999d02837ec6a25456ecd5255525dd. Earlier release assets are preserved. Unchanged offline Wine runtime remains the exact testing 19 download; existing testing 15 runtime/game review evidence is explicitly reused.

Compiled customer build/isolation, three archive-bound zero HIGH/CRITICAL and secret scans, 33 packaged HTTP/database checkpoints, three compiled non-root Host diagnostics, fresh HTTPS setup, signed join/handover/TLS and authenticated first-heartbeat fixtures passed. The shipped Agent passes two non-root Node 24 OCI-reader regressions in a fixture with /usr/bin/node absent. Eight focused provider/foundation checks passed locally on Windows; the broader historical agent-contract script stopped at an existing Windows filesystem fixture requirement and was not represented as passed. Eleven preserving automatic-upgrade checks pass, including retained manifest/lock preservation, draining/ledger refusal, rollback and concurrent configuration preservation. These checks do not establish real Torch/player acceptance.

The preserving automatic testing 20-to-21 helper is pinned to f38b78c75d7ae4aae66e14a8e89da596b964cc49/scripts/upgrade-automatic-host-testing21.mjs, SHA256 6cb6255c4eb59dd316a4016b945a2fdc90dcc5dd93e8f07d74ada2fd4bd11ee0. It replaces only the known service package and retains enrollment/configuration, old package, game files and provisioning recovery state. Do not use the manual --host --upgrade path for this automatic service. The read-only strict never-started installer review is separately pinned to d252cbb6c27e4aca092e88f4bf0feb6a9af0dfb4/scripts/inspect-unstarted-provisioning.mjs, SHA256 c495b8a5c038510f0f86edc06f59f2b02b47e1966ffad52b56cc57b1ed284f9d; it prints bounded conclusions only and makes no runtime/file changes.

Actual testing 20 heartbeat succeeded. One real Torch test retained an initialized installer with zero start/finish timestamps, no download receipt or activated profile. The missing /usr/bin/node explains the pre-start security-reader failure; the source now invokes its own protected pinned process.execPath. Actual testing 21 Agent update, full retained-installer security proof and operator-reviewed recovery remain pending. Do not remove locks/reservations or retry blindly. The normal 40 GiB plus 0.5 GiB storage rule remains unchanged; the owner's temporary exact-instance exception is bounded and expires. The master version-pin deployment below must be verified separately.

## 2026-10-08 - Automatic Host Node-path correction candidate

The real testing 20 Agent upgrade and authenticated heartbeat succeeded. The historical uncertain attempt was reconciled by a signed fresh absence inspection; the obsolete never-reporting enrollment was revoked with exact owner authorization. One owner-authorized Torch/Wine storage test reached an initialized installer but never started it. The service has no /usr/bin/node: its pinned runtime is /opt/bifrost-node-v24.19.0/bin/node. The OCI security reader incorrectly invoked the missing system path before start and during cleanup, retaining the installer, manifest, network and provisioning lock. No download receipt or activated game profile exists. Preserve this state until reviewed recovery; do not blindly retry or clear locks/reservations.

The Linux OCI reader now uses process.execPath in the existing rootless Podman namespace. Capability, UID/GID, no-new-privileges, image, mounts, network and resource checks remain enforced. Focused provider tests cover initialized containers, log inspection, exact path binding and unsafe confinement/sandbox refusal. Testing 21 packaging and real Host update/recovery are pending. Normal signed Torch storage policy remains 40 GiB plus 0.5 GiB; the temporary exact-instance test exception does not alter that rule. Actual game/player acceptance remains pending.

## 2026-10-08 - Tester Agent upgraded to testing 20; heartbeat and Torch test pending

The tester's screenshot confirms corrected helper source de79c99dc5719cc70c3d473b54c7fdf8c05d84af (SHA256 78a4ff99cc149e385672b202c3cf18537c69c427dfcab8eb8b018dbddfd86718) downloaded and verified, then returned updatedTo v0.1.0-installtest.20, serviceActive true, enrollmentPreserved true, previousPackagePreserved true, gameFilesChanged false and heartbeatVerificationPending true. The earlier helper refusal was a JavaScript URL-name shadowing bug before staging/service stop; ten non-root helper checks and a real pinned Node24 HTTPS download/checksum passed after correction. Do not infer heartbeat/game acceptance from the updater result.

Coolify's visible Bifrost-only row confirms version-pin source 020e2d8 deployed successfully in 1m06s. The refreshed signed-out page displays v0.1.0-installtest.20. The browser session expired and the user is signing in again. Actual updated heartbeat, reviewed inspection/reconciliation of the historical uncertain job, temporary one-UUID storage exception, game creation and player acceptance remain pending. The normal 40 GiB rule and working enrollment remain; no reinstall, credential rotation, blind lock removal or automatic game retry.

## 2026-10-08 - Testing 20 published; storage preflight and reviewed reconciliation verified

Published [testing 20](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.20) from private compiled source 470bfb86dd4edafea1b62e7fefc83a48a1b50023 and public packaging source 34228e676d243d378f9120c786544f3b942c9cc8. All 25 attached asset sizes/digests and thirteen anonymous downloads matched; the immutable committed installer matches the release. Installer SHA256 2ed094fa54a9a312f8c8939bdc7a4e0a0de4ea94a9ec8d9c605cda6c24ad5e90; updater source 94e226972f532103ced1a196496c12c44ae280fc, SHA256 8d035190a2380f8d77d70944dad02768f957d2e4bdac127590f8358badb9b307. Earlier releases are preserved. The unchanged offline Wine runtime archive is referenced from testing 19 (SHA256 7d3475a0831ae340d2fa720bcfe37765ffc84a6926a92ff853a654966d01c428, 1442629789 bytes); published identity matches the reviewed local bytes. The signed immutable GHCR runtime image and six reviewed recipes are unchanged; existing testing 15 runtime evidence is reused explicitly.

Full build/typecheck, four storage contracts, 33 exact packaged Node 24/least-privilege PostgreSQL HTTP/database checkpoints, three compiled non-root Host regressions, signed join/handover/TLS/first-heartbeat fixtures, six matched catalog recipes, fresh verified loopback HTTPS setup, 42 installer regressions and three disposable-root bootstrap checks passed. All three final customer image scans are bound to shipped identities and report zero HIGH/CRITICAL findings or detected secrets. Desktop and 390-pixel synthetic browser fixtures verify the normal capacity refusal, visible bounded waiver and explicit reconciliation form. These checks do not establish actual tester VM or player acceptance.

Normal Torch policy remains 40 GiB plus 0.5 GiB margin. The owner authorized one temporary empty-Linux-Host test exception, bound to a fresh UUID and approved Torch digest, expiring within two hours. Unknown capacity, minimum free-space floor, signatures, download bounds, resources, ports, isolation and recovery protections remain. The exception has not yet been enabled on the tester. A signed read-only exact-instance inspection may conditionally release only the uncertain attempt's reservations after authenticated fresh absence proof; unknown/retained state preserves them. Original job/audit history remains and no replacement game is queued automatically.

Tester screenshots confirm the existing Host service is active/running at /home/bifrost-games/.config/systemd/user/bifrost-host-agent.service with SHA256 1ee6107d873d771999165d505cc4fd2f0911211d29f731151e776b476401f1dd: the exact testing 18 automatic unit using /opt/bifrost-node-v24.19.0/bin/node. Do not use the manual --host --upgrade installer on this automatic installation. Separately pinned helper source 7e87b485581400e56814c65217aff65f46a2c012/scripts/upgrade-automatic-host-testing20.mjs, SHA256 6977b2359cea5912b7c39ade88310adcf2b38db444f422bed756e2b573ccc4af, matches anonymous immutable source bytes. Eight non-root tests using the exact new Agent ZIP and compiled preflight verify preserving update/idempotence, archive/custom-unit refusal, ledger refusal, retained-lock safety, startup rollback, concurrent config preservation, symlink refusal and account/runtime refusal. It changes only the fixed Agent package path, preserves enrollment/config/token and old package/unit backup, and reports heartbeat verification pending. Actual tester execution remains pending.

Coolify deployed compiled source 470bfb8 successfully in z2ulfnrdecjmi9jnk8kharni (2026-10-08 04:59:43 EDT, 1m24s). The following master version-pin deployment requires separate live verification. Actual Host update/heartbeat, reconciliation of job a3e07272-7cea-4287-91ca-5114a5d4927c, temporary waiver, real Torch creation and player acceptance remain pending. No reinstall, re-enrollment, credential rotation, game terms acceptance, blind lock/reservation clearing, disk resize, paid service or billing change. Documentation and version-pin commits do not change the compiled package source identity.

## 2026-10-08 - Preserving automatic Host update helper

The tester's read-only service check confirms ActiveState=active / SubState=running, and its unit hash exactly matches the testing 18 automatic template. That template uses root-owned Node 24.19.0 under /opt and a digest-addressed package; the separate manual --host --upgrade path expects /usr/bin/node and its manual unit. Do not substitute those paths or reinstall/re-enroll the working Host.

scripts/upgrade-automatic-host-testing20.mjs is a narrow non-root helper for that exact managed template. It verifies the immutable testing 20 Host ZIP digest, extracts into a new private digest-addressed package, runs the real compiled upgrade preflight before and after stopping the Agent, preserves credential/config bytes and old package/unit, refuses custom/symlinked/private-mode-invalid state and unresolved ledger locks, then changes only the known Agent unit's package path. Failed startup restores the previous unit when state remains safe. It never removes a lock or changes games, enrollment, catalog policy or the setup worker. Same-version retries are read-only. Eight non-root disposable tests passed, including the exact compiled package, preservation, wrong bytes, custom units, running jobs, retained lock, startup rollback, concurrent state changes and symlink refusal. This is helper evidence, not actual tester upgrade or heartbeat acceptance. Testing 20's already verified immutable packaging revision and assets do not include this later helper; use its separately pinned source/hash only after the release is published.

## 2026-10-08 - Single-instance storage test exception candidate

The existing signed Torch Wine recipe remains unchanged: 40 GiB minimum disk plus the 0.5 GiB Agent margin. The publisher generator derived 40 GiB by doubling the generic 20 GiB download ceiling; this is a conservative recipe policy, not the Torch ZIP size or a measured minimum. Current read-only local measurement of the previously reviewed server tree is 8,548,167,680 allocated bytes; retained staging is about 213 MB, the fresh Wine prefix/world is 2,401,083,392 bytes, and the shipped shared dependency image reports 5,665,526,332 bytes. These final sizes do not establish installation peak usage or current player acceptance.

The tester reports a 32 GiB VM disk, 23,864,893,440 bytes available, working rootless Podman, and no exact installer/game containers, profile, manifest or recovery lock for the historical uncertain attempt. This is consistent with an early storage refusal but does not establish its original error. The working Host stays enrolled; the old never-reporting enrollment does not need recovery. The owner explicitly directed keeping Wine and the 40 GiB rule while waiving that rule temporarily for one test. Do not resize, reinstall, re-enroll, lower the signed catalog floor, clear the uncertain job or blindly retry.

Agents now advertise measured game-filesystem free bytes. Normal Controller preview/submission account for queued installations and refuse unknown/insufficient capacity; Host preflight still checks independently. The Linux test exception is off by default, configured locally for one exact UUID and approved Torch digest, and expires within two hours. Only an empty Host may advertise it. Controller placement binds that UUID, refuses another existing installation, displays the waiver and audits submission. Unknown capacity, the 0.5 GiB free-space floor, signatures, download bounds, resources, ports, isolation and protected recovery state remain enforced. Windows has no storage test exception.

Full build/typecheck, four storage contract tests, thirty-three compiled Node 24/least-privilege PostgreSQL HTTP/database checkpoints and three compiled non-root Host regressions passed. The Host fixture verifies normal refusal, exact-instance exception, expiration and restored default behavior; it creates no real game. Matched release packaging, production rollout, enabling the exception on the tester VM, executing verified reconciliation of the earlier uncertain attempt, and real Torch/player acceptance remain pending. The existing testing 19 release and its assets remain unchanged.

The matched Linux Agent now offers a signed, exact-instance read-only inspection under its existing job ledger lock. Activity requires permission, a reason and explicit conditional-release confirmation. No game files or runtime are modified. The Controller releases only the referenced uncertain attempt's reservations after a fresh authenticated receipt proves no profile, UUID root, operation state, provisioning lock, other ledger entry, exact game/installer container or network; unavailable or retained state preserves everything. Host/old-job locks, current nonce, receipt time/digest/version, prior lease expiry, actor authorization and no competing Host job are rechecked. Original jobs and audit history remain, and no replacement game is queued automatically. Compiled API tests cover permission/CSRF/confirmation, active-job serialization, invalid nonce/digest, stale receipts, retained state and verified absence. The non-root Host fixture covers real protected files and provider refusal. This is candidate/synthetic evidence; no production reconciliation or game acceptance is claimed.

## 2026-10-08 - Testing 19 published; installation visibility and fleet names verified

Published [testing 19](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.19) from private compiled source 1109fbcb9710cec54174fe7deb78118e791ff0e1 and public packaging source 365f186435b8705ce6e03a9616bd9e0af454997c. All 26 uploaded asset sizes/digests and thirteen anonymous release downloads matched; the immutable committed installer matches the release. Installer SHA256: 74de8a7e6c0d7c26420314c32a1b03ba948c4cebc68b13da757510ea91c2b720. Updater is pinned to 4cee2d9a9f22d026291bf8d87781ae19228c5c9a, SHA256 b08410362455454b29978acce78ce659c3efd319809e0edef1cc07ee89be800d. Earlier releases are preserved. The unchanged Torch/Wine dependency archive is byte-identical to the already-public testing 18 artifact; its existing testing 15 runtime evidence is reused explicitly.

Full build/typecheck, five Controller contracts, 28 exact packaged Node 24/least-privilege PostgreSQL HTTP/database checkpoints, compiled non-root provisioning-receipt regression, signed join/handover/TLS/recovery and authenticated first-heartbeat fixtures, six matched signed catalog recipes, fresh verified loopback HTTPS setup, 42 normal installer checks and three disposable-root bootstrap checks passed. All three final image scans report zero HIGH/CRITICAL findings and detected secrets, bound to shipped image locks. Compiled UI checks cover names, stale revocation, uncertain job visibility, preview expiry/refusals/confirmation reset and desktop/390-pixel layouts. These synthetic tests do not establish the tester's actual Torch failure or real game acceptance.

Coolify deployed private source 1109fbc successfully in dngkyy30wdrqd5onnl181mud (2026-10-08 02:59:19 EDT; 1m38s). Authenticated production checks show Bifrost Test under Game servers / Recent installations and expanded Activity diagnostics, Host display-name editing and explicit old-Host revocation validation. The working Host 816f7f1b-0520-4251-835b-884e798cb50a remains online. Old testing 16 Host 5231797a-a500-4748-a283-331cc13e315f remains Never / Awaiting first heartbeat; its dialog was cancelled without mutation. The following version-pin rollout must be verified separately; this publication record does not establish that later deployment.

Torch instance 755552ce-a981-41c6-9227-62821bd9ddd6 / job a3e07272-7cea-4287-91ca-5114a5d4927c is still uncertain: the stored result could not establish a safe final state and reservations are retained. Customer Host diagnostics and actual vendor/game acceptance remain pending. The read-only helper prints bounded identities/state without credentials and does not retry or clear locks. Preserve working enrollment and uncertain files/ledger/reservations; no reinstall, pre-join recovery, credential rotation, blind retry, game terms acceptance, paid service or billing change. bifrost and bifrost-games remain separate non-root service accounts. Documentation/version-pin commits do not change the compiled release source identity.

## 2026-10-08 - Testing 19 workflow candidate

The tester's newer Host 816f7f1b-0520-4251-835b-884e798cb50a now reports heartbeats. Its Torch instance 755552ce-a981-41c6-9227-62821bd9ddd6 remains uncertain under job a3e07272-7cea-4287-91ca-5114a5d4927c. The older never-reporting Host is a separate stale enrollment, not a reason to repeat onboarding. Authenticated master and Bifrost-only Coolify inspection verify testing 18 deployment; Controller request logs establish the job identity but do not establish its failure cause. No production Host credential, job, reservation or game was changed.

This candidate keeps named provisioning jobs visible in Activity and Recent installations before an Agent profile is reported, shows permission-scoped diagnostics and stable references, and adds specific expired/heartbeat/catalog/resource/port/recovery preview refusals. The review displays expiry, offers an explicit new preview and resets confirmation after rejection. Host and game display names are audited Controller metadata; game aliases survive empty/replacement heartbeats without changing hostname, UUID, profile, paths or credentials. Revoke accepts online or database-stale Hosts and uses an explicit identity/reason/confirmation form. Uncertain jobs and reservations remain preserved.

The matched Agent reports bounded installation phase/code diagnostics without forwarding child stderr, URLs, paths or credentials. Legacy receipts remain accepted only under the existing exact identity/digest/version and execution-evidence checks. Unverified outcomes remain uncertain. The public read-only diagnose-provisioning.mjs helper inspects the existing bifrost-games configuration, ledger, retained manifest and fixed runtime/installer container names; it does not print tokens, environment or commands and cannot reset, retry or delete.

Full build/typecheck, five Controller contract tests, public diagnostic redaction checks and 28 Node 24/least-privilege PostgreSQL HTTP/database checkpoints passed. Isolated compiled UI browser checks verify names, stale revocation validation, visible uncertain jobs, expired-preview refresh, specific recovery refusal and reset confirmation; desktop and 390-pixel layouts fit their viewports. These synthetic UI diagnostics are not the tester's actual failure. A compiled non-root receipt regression and matched package/image/HTTPS verification remain pending at this entry, as do release publication, current production rollout and actual Torch/vendor/VM acceptance. No reinstall, pre-join recovery, blind retry, paid service or billing change.

## 2026-10-08 - Testing 18 published; approved automatic Host recovery verified

Published [testing 18](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.18) from private compiled source 4c16d8f65ec9bbf87cbcd1481b5116e93665be1f and public packaging source 9ff6857c780b645769c217e7e6ee80018f4d812f. All 25 uploaded asset sizes/digests and twelve cookie-free release downloads matched; the immutable public installer matches the release. Installer SHA256 is 1d57696892fb0a38a37b00b2783fccf286cc3f41359a57c17a97cf9cf397b2e1. Updater source remains pinned to 8d013df35f94e9ea8997aa025313fc97f2e2592a, SHA256 fece4382431c35556ed6751f7fed8b16cdb1471dbdfd9c0907da790d6f70463f. Earlier assets and contributor histories are preserved.

The redacted tester diagnostic confirmed an approved request with no automatic setup ticket and no Host config/token/receipt/ledger. Fresh requests now retain their encrypted ticket regardless of bootstrap preparation timing. Private-capability POST recovery reuses the same still-approved fresh request under authority/row locks, preserving the master's issued Host credential; concurrent recovery returns one saved ticket. GET remains read-only. Existing Host files, paired nodes and unresolved jobs refuse recovery.

Full build/typecheck, 42 normal installer checks, three separately executed disposable-root bootstrap checks, three non-root managed-service upgrade checks, 25 exact packaged HTTP/database checkpoints, compiled non-root signed join/handover/TLS/recovery and authenticated first-heartbeat fixtures, six signed catalog checks and fresh verified loopback HTTPS setup passed. All three final image scans have zero HIGH/CRITICAL findings or detected secrets and are bound through archive identities to the shipped image locks. Unchanged Torch runtime evidence is explicitly reused from testing 15 and unchanged responsive UI evidence from testing 17; this release does not claim fresh visual browser acceptance.

For this prepared pre-join VM, use the matched installer's --update followed by root --resume-local-host --upgrade. The update preserves panel data/accounts/keys/TLS/bootstrap; the explicit Host mode validates both fixed service templates, backs up their bytes and changes only the matched package paths before restarting setup. bifrost and bifrost-games remain separate non-root service accounts. No wipe, parent re-enrollment, game/EULA acceptance, paid service or billing change is needed. Actual inaccessible tester VM/systemd/heartbeat/game acceptance remains pending. Master production rollout was not verified during this recovery release; source/release verification alone is not deployment evidence. These documentation commits do not change the compiled release identity.

## 2026-10-08 - Approved automatic Host ticket recovery candidate

The tester's redacted diagnostic confirms local HTTPS 200, approved request, correctly protected bootstrap, no saved setup ticket and no Host configuration/token/receipt/ledger. Testing 17 persisted the encrypted automatic ticket only if VM Host preparation was already enabled at browser submission. Fresh joins now retain that ticket regardless of preparation timing; same-request retries preserve it. The worker uses an explicit private-capability POST to recover a missing ticket for the same still-approved, incomplete fresh request. Recovery is locked, audited and idempotent, preserves the parent approval, Host credential and machine identity, and refuses paired nodes, existing local Hosts or unresolved jobs. GET diagnostics remain read-only. Existing Host files/receipts are not overwritten, and the worker refuses ticket recovery when a Host configuration exists.

Preparing matched testing 18 with the earlier release-version, administrator PATH and neutral-working-directory fixes. Its explicit root --resume-local-host --upgrade mode updates only prepared pre-join managed service package paths after validating both fixed templates and preserving prior unit bytes; it refuses existing Host enrollment/job state. The panel updater preserves database, administrator, keys, TLS and bootstrap capability. No panel wipe, parent re-enrollment, credential rotation or service-account privilege grant. Local build/typecheck, isolated HTTP/database and non-root signed join/first-heartbeat regressions are the evidence; release packaging/publication and inaccessible tester VM acceptance remain separate pending steps. Six reviewed Java/Torch Wine recipes and vendor terms gates are unchanged. No paid services or billing changes.

## 2026-10-08 - Read-only automatic Host diagnostics

The tester's Instance reports approval received but automatic setup needs attention; the journal contains only the deliberately generic worker error. Added scripts/diagnose-local-host.mjs to inspect private bootstrap/config/receipt/ledger presence and ownership, then GET the exact local HTTPS setup endpoint with its existing capability and pinned public certificate. It prints only HTTP status, allowlisted stage and ticket/parent-identity presence; no credential, ticket, receipt contents, raw response/error text, POST, credential claim, file write or service action. Root pipes reviewed source to Node running as bifrost-games from /, preserving service-account/private-home boundaries. Two disposable Node tests verify missing-ticket classification and secret/remote-payload redaction; the existing check workflow includes them. This diagnostic does not alter the installed testing 17 runtime or prior release assets. Actual tester diagnosis/recovery is pending; a missing approved join ticket is a hypothesis until the diagnostic output confirms it.

## 2026-10-08 - Private administrator working-directory recovery

The tester reached matched Host downloads, then rootless Podman refused its inherited /home/troa working directory. Root preparation now selects / before switching to either non-root panel or game accounts; all target paths are absolute. No home-directory permission expansion, root game runtime, panel wipe or service-account privilege change is needed. A network-disabled disposable container with a real non-root account reproduced EACCES from a mode-0700 administrator home, then passed using the actual corrected preparation prefix; the home remained 0700. All 39 normal installer checks and shell syntax pass, with three separate disposable-root configuration checks skipped in this run. Reviewed remaining runuser calls: their absolute paths, fixed service environments and automatic worker WorkingDirectory remain intact. Existing exact-byte package/bootstrap/unit retry guards preserve the already prepared files. Resume interrupted pre-join Host preparation as the VM administrator; real tester heartbeat/game acceptance is pending. Existing testing 17 assets remain immutable.

## 2026-10-08 - Non-login administrator recovery PATH correction

The tester authenticated as root through non-login su, but inherited a PATH without /usr/sbin; Host recovery stopped at visudo before downloading the Agent. Local read-only reproduction confirms visudo is hidden by /usr/bin:/bin and resolves at /usr/sbin/visudo with the administrator PATH. Automatic Host preparation now normalizes trusted administrator command directories for both fresh and resumed setup, and checks for visudo before writing game-account sudo policy. The existing release-version correction is retained. All 39 normal installer regressions pass; three disposable-root-only tests remain skipped in this run. Existing root/non-root boundaries, installed panel data, Host credentials, games, catalog and immutable release assets remain unchanged. The bifrost panel and bifrost-games Agent are non-root service accounts; only one-time OS preparation runs as the VM administrator. Resume interrupted pre-join preparation instead of reinstalling the healthy panel. Actual tester Host/game acceptance is pending.

## 2026-10-08 - Testing 17 administrator bootstrap correction

- Read the Debian/Ubuntu OS identifier in a subshell; keep the matched Bifrost release version for the automatic Host package and checksum URLs after panel installation.
- Added executable regression coverage with Debian/Ubuntu version descriptions containing spaces, retained caller variables and unsupported/missing OS identifiers.
- Keep original testing 17 release assets, package digests, catalog/runtime approvals and immutable updater unchanged. Corrected installer source can resume interrupted pre-join Host preparation as root with `--resume-local-host`; no panel wipe or game reset is required.

## Testing 16 candidate

- Master-side reviewed connection requests with explicit administrator Accept/Deny and reasons.
- Distinct pending approval, accepted Host setup, signed connection and heartbeat states.
- Private resumable enrollment requests; explicit self-signed Instance public-certificate trust without TLS bypass.
- Separate status-poll and code-attempt rate buckets; legacy remote clients require a matched update.
- Preserve six signed Java/Torch Wine targets and all earlier immutable releases. Publication pending final verification.

## 2026-10-07 - Testing 15 published; simpler pairing and Torch Wine

Published testing 15 from private application source f6f9c35fefdcd42188c3d4f9c48ab1b3c9613df5 and public packaging source 58e1c5ef2b8de638b2243ded6344877292aee672. All 22 release asset sizes/digests and nine cookie-free latest downloads match; public main installer is byte-identical. Fresh verified loopback HTTPS/database/first-admin setup, 33 installer checks, six signed catalog checks, 15 HTTP authorization/pairing checkpoints, compiled non-root fresh join and handover/recovery passed. Final customer image scans are archive-bound and report zero HIGH/CRITICAL findings or detected secrets; sharp is patched to 0.35.5.

Instance setup shows its actual Node ID and Copy, accepts HTTPS hostname or IP/port and a parent five-digit code, and collapses advanced identity/recovery. The code is encrypted, Controller-bound and expires; no browser persistent storage holds it. A signed Host receipt remains required before Connected. Licensing, node joining, Host enrollment and game creation are separate.

The six-target catalog adds reviewed Torch Wine and preserves all five Java signatures. Public immutable runtime ghcr.io/troainc/bifrost-game-torch-wine@sha256:20149486ed2836668432e4f311fdc22ca92172c428c05f3a2e3e4320a9f891bd was published by free public workflow 37578562603 and pulled anonymously. Official Steam build 24675709 and Torch v1.3.1.347-master reached Game ready under fresh non-root, read-only Wine policy with actual 64 MiB tmp/PID limits. Real customer player, lifecycle, backup/recovery acceptance remains pending. Palworld, Bedrock, vanilla SE and signed Windows distribution remain separate. No private key/source, paid service, billing change or remote VM update is implied. Prior release assets remain immutable.

## Public operator documentation expansion - 2026-10-06

- Added a detailed Controller and Host Agent operator guide under `docs/` and linked it from the README.
- Documented role-specific prerequisites, enrollment, safe update/recovery, routine operations, and the boundary between test evidence and real host/game acceptance.

## 2026-10-06 - Testing 14 published and deployed; Controller connection guide verified

Published [controlled testing 14](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.14) from private runtime source 577cb6692c8ae7cc8fb4a08b43544f14548fb8aa and public packaging source 225286b0f8fe0e7d4125015a856e8931b636b476. All fifteen uploaded sizes/digests and seven full anonymous latest downloads matched; public main bootstrap matches the release. Prior assets remain immutable and both main histories retain other contributors' commits.

Instance Welcome now uses independent/Controller management cards, separate from its installed role. Step 04 collects the parent panel URL and requires independent public identity confirmation; editing the URL clears trust. The public draft survives license step 05 in the wizard; reloading requires rechecking, and no pairing credential is stored in the browser. Step 06 prepares the private Instance ticket and explicitly directs fresh parent Host code entry in the separate game-service account's setup terminal. Address preview does not enroll a Host, grant fleet ownership, activate licensing or delegate local game authority. Only this authenticated administrator/MFA/CSRF-protected read-only lookup is allowed before agreement; pairing preparation and fleet actions retain their gates.

Full build/typecheck, focused agreement/node/onboarding checks, bounded source-map regression, 33 public installer checks, 14 least-privilege HTTP/database checkpoints, compiled desktop/mobile guide and role-aware panel verification, fresh package migrations/locked Instance setup over verified local HTTPS, final packaged non-root join/handover recovery and signed catalog policy passed. Three final customer image scans reported zero HIGH/CRITICAL findings and no detected secrets, bound through verified archives to configuration locks. Disposable QA database/container volumes were cleaned up. No paid services, signup, billing/spending changes, legal/EULA acceptance or customer machine mutation.

Coolify deployment xmldvazszkk78q8wy3sohkde for 577cb66 succeeded in 1m15s. Fresh signed-in master reads show Controller role, stable Node ID cd76b82e-dd5f-4765-aace-1ee5d5058e1d and footer testing 14. Anonymous licensing and parent identity routes returned 200 JSON without browser credentials. The separate non-root Node.js 24/rootless Podman/user systemd account remains required. This is guide/pairing verification, not inaccessible customer VM or real game/player/lifecycle acceptance. Existing five-target signed Java catalog is retained; new Palworld/Space Engineers/Wine/Bedrock/Windows runtime acceptance, AMP integration, hypervisor provisioning and historical inventory migration remain separate. Earlier candidate records below are superseded.

## 2026-10-06 - Testing 14 onboarding candidate

Fresh Instance setup now separates installed role from independent/parent management cards. Step 04 collects the parent panel URL and public identity confirmation; destination changes clear trust and the public draft survives step 05 within the wizard. No credentials are stored in the browser. Step 06 retains the verified join ticket and terminal entry of a fresh parent Host code after activation. A narrow authenticated administrator/MFA/CSRF-protected identity preview is available before agreement; topology writes and fleet controls stay gated. Matched testing 14 publication and deployment verification are pending. No paid service, real customer Host mutation or game acceptance.

## 2026-10-06 - Testing 13 published; direct Instance joining verified

Published [controlled testing 13](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.13) from private runtime source 43ef3e48f4389af80371d70c09e68fdef04dbdc7 and public packaging source e6148a98970e53dd9969df10b7ce9c95de3bad05. All fifteen uploaded sizes/digests and seven full anonymous latest downloads matched; public main bootstrap matches the release installer. Prior release assets remain immutable. Both main branches preserve previous contributor commits.

Fresh Instance onboarding now offers independent management or explicit joining to a verified parent Controller. The installed role is text, and the joining step does not create a local Host code. Its private setup ticket and a parent-generated Host code bind the Instance Node ID to the chosen parent. The matched Linux CLI verifies identity/signature, saves durable recovery state, resumes interrupted completion without a second enrollment, and refuses existing Host/game state. Existing handover remains available and preserves profiles, paths, ledger and backup keys. Licensing does not grant fleet ownership.

Full build/typecheck, 33 public installer checks, five node-policy checks, 13 least-privilege HTTP/database checkpoints, compiled non-root fresh join and handover recovery, independent/parent and role-aware desktop/mobile browser checks, fresh migrations/locked Instance setup over verified local HTTPS, and final packaged catalog policy checks passed. Controller and Host signed catalog bytes match. Three final image scans reported zero HIGH/CRITICAL vulnerabilities and no detected secrets, bound through archive identities to configuration locks. No paid service, signup, billing/spending change or real game EULA acceptance was used.

Coolify deployment bub15bmo7emsxnqmvcskcyo2 for 43ef3e4 succeeded in 1m18s. The freshly reloaded master remains a Controller with stable node cd76b82e-dd5f-4765-aace-1ee5d5058e1d; anonymous licensing discovery and Agent public parent identity work without browser cookies. Current footer links testing 13. Separately prepared Node.js 24/rootless Podman/user systemd under a non-root game account remain required. No inaccessible customer VM was changed. Actual customer/game/player/lifecycle acceptance, Palworld native startup, Space Engineers/Wine, Bedrock runtime publication, Windows handover distribution, AMP integration, hypervisor provisioning and historical inventory migration remain separate. Preparation notes below are historical and superseded by this verified record.

## 2026-10-06 - Direct Instance onboarding and testing 13 preparation

Instance setup now distinguishes independent local management from joining an existing Controller. Installer-fixed role is plain text; step summaries and buttons follow the actual role. The parent URL lookup is administrator-only, TLS verified, bounded and redirect-free, with independent identity confirmation and a verified-paste alternative. Fresh joining requires no prior Hosts, locks local authority and uses a private Instance ticket plus a Host code generated on the parent. The compiled non-root join CLI verifies live parent identity and the exact signed receipt, saves a durable recovery record and completes delegation before Agent startup. Existing Host/game state must use the preserved handover path. Licensing never chooses a parent. Preparing matched testing 13; publication/deployment and real customer/game acceptance are separate. No paid services, private key distribution, game EULA acceptance or customer Host mutation.

## 2026-10-06 - Testing 12 published and deployed; node roles verified

Published [controlled testing 12](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.12) from compiled private source b0e1a2d9f9246f7b95c7ab6d2753464fdceddb51 and public packaging source 61795cd9e3bb7a731fd94f7784c876bb3e2ba258. All fifteen uploaded assets matched size/digest readback; seven full cookie-free latest downloads and public main/install.sh matched the release bytes. Testing 10 and 11 remain immutable. Public main now selects explicit Controller, standalone Instance, Hybrid or Host Agent-only roles; existing fleet updates preserve configuration.

Free local workspace build/typecheck, 32 installer checks, five node policy checks, ten least-privilege two-panel HTTP/database checkpoints, compiled non-root interrupted-handover recovery and isolated desktop/mobile browser checks passed. Final packaged fresh migrations, locked Instance setup and verified loopback HTTPS passed. The exact packaged Host verified the five signed Java recipes and preserved prior policy. All three final image scans reported zero HIGH/CRITICAL vulnerabilities and no detected secrets, bound through verified archive identities to image configuration locks. Exact source-map-js 1.2.2 and its bounded regression passed; GitHub alert 3 was recorded fixed at 2026-10-06T04:05:08Z, without dismissal or a paid feature.

Coolify reports successful b0e1a2d deployment (1m06s). A fresh signed-in Hosts read shows Controller role and stable node cd76b82e-dd5f-4765-aace-1ee5d5058e1d. Host pairing, node identity, licensing registration and game creation remain separate. Local Instance/Hybrid game account and runtime preparation are explicit. No customer Host was changed, no EULA accepted, and no real game/player/lifecycle acceptance is claimed. AMP integration, hypervisor provisioning, Windows handover distribution, historical backup/schedule inventory migration, Palworld native startup, Space Engineers/Wine and Bedrock runtime publication remain separate. No paid service, subscription, signup or billing/spending change was used. Earlier candidate notes below are historical and superseded by this record.

## 2026-10-05 - Matched node-role testing 12 candidate

Testing 11 published with fifteen verified assets; seven anonymous latest downloads and public main bootstrap matched. Testing 12 carries the same verified node/pairing implementation and corrects the remaining Hosts guide and fleet card to explain Instance-local and Hybrid-local/remote setup. The private master deployed d062016 successfully and its signed-in Controller identity was verified. Testing 11 remains immutable. New exact-source package/scan/download verification is pending; no customer Host, game, paid service or signing key changed.

## 2026-10-05 - Testing 11 node-role installer candidate

Adds explicit Controller, standalone Instance node and Hybrid panel roles; Host Agent-only installation remains separate. The chosen role and machine hostname are recorded in new panel configuration. Existing updates preserve configuration and do not convert a fleet. The immutable updater pin is 04645cb2f98a4401f2cfd8f1618427631e430df6 with SHA-256 ec2509175a7f1d56a182fbafdb150e52eac5804cff2a89a72f4f0604352d86d6. Matched compiled panel/Host build, scans, HTTPS verification and publication are in progress. Preserve testing 10 assets and the public main bootstrap until testing 11 assets have been verified. No private source/signing keys or paid service is distributed.

## 2026-10-05 - Final testing 10 delivery verified

Public PR #14 merged as 3e2433ee30637f91a3569b7d60c86c9b088aeb7e. Exact head 03f3f4836cce14455b4938c355df6f420b0030b4 passed installer workflow 37380067525 and actual published testing 10 archive workflow 37380067486 in both Docker 29.8.2 classic/containerd stores. Public config archive modes and non-root nginx readability also passed. Cookie-free main/install.sh is byte-identical to the verified release installer (SHA-256 86eb1257c8ceccefb21407a4990ef9232c25aaee57f43ea79d7539c20c525322). All fourteen published asset sizes/digests and five anonymous latest downloads match. This final documentation record does not alter the immutable release or verified executable source. No paid services/signup/billing changes; no remote customer VM or game acceptance is implied. The signed automatic catalog is the five controlled-testing Java 1.21.1 variants described below.

## 2026-10-05 - Published matched testing 10 using free local verification

Testing 10 is published at https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.10. Private source 4c1a32b7a1010dc81770afcffebe509c821265d6 has the exact same tree as merged private main c30118b5dcea05b0008be3fe264be416547c2e9f; public build source is c5b0bd24e446d8ba259cf32fe30941ef002523e0. Free local Ubuntu WSL Docker Engine passed compiled-only isolation, all three zero HIGH/CRITICAL vulnerability/secret scans, image archive identity/config locks and fresh HTTPS database migrations/first-admin setup. The compiled Linux Host verified the real signed five-target Java catalog as non-root, installed protected policy/backup keys and preserved existing policy. All 14 uploaded asset sizes/digests and five anonymous latest downloads matched. Public source checks 37378786091/37378786180 passed; actual testing 10 classic/containerd acceptance now targets the new immutable archive. Private hosted Actions were blocked before steps by account billing/quota; no paid services/signups/billing changes were used. The dedicated private publisher key is outside Git and distribution. Testing 9 assets and inaccessible customer VMs remain unchanged.

The signed controlled-testing automatic catalog covers Minecraft Java 1.21.1 vanilla/Paper/Fabric/Forge/NeoForge. Real game/player/lifecycle/recovery acceptance, Palworld native readiness, SE Wine/.NET, Bedrock bytes and trusted Windows distribution remain pending. Historical preparation notes below are superseded by this record. Existing installations retain their local catalog/policy on --update; fresh-Host approval and existing-policy migration are distinct.

## 2026-10-05 - Free local release verification and public template permissions

Private hosted Actions are blocked before execution by the account billing/quota state. Edward explicitly prohibited paid services and account changes; verification uses existing Ubuntu WSL with free Docker Engine instead. The local three-image build, scans and compiled isolation checks passed. A restrictive-umask source export also revealed unreadable mode 0600 public database-init/config templates: PostgreSQL could initialize its database, skip the failed hook on restart, and then fail migrations because bifrost_app was missing. The builder now normalizes only public config files in its new staging tree to 0644; customer credentials/installed files are untouched. Fresh empty-volume HTTPS validation must pass before publication. Testing 9 remains unchanged.

## 2026-10-05 - Preparing matched testing 10

Testing 10 is being prepared for the merged automatic-download filename, bounded Steam bootstrap restart, Forge launcher and Torch inventory corrections. The new Controller and compiled Linux Host Agent must receive the same verified publisher catalog. Dedicated publisher identity/signing and the matched customer build/release remain pending; this preparation does not enable games on testing 9. Preserve all existing release assets. Real game start, player connection, lifecycle/recovery, Bedrock/Wine and signed Windows acceptance remain separate. No remote installation has been changed.

## Prepared - reviewed publisher catalog handoff

- A future bundle build can accept a signed public catalog and an independently approved publisher key ID.
- Verify exact-byte handoff signatures/hashes and copy only three public data files.
- Reject wrong publisher, forged signature, altered bytes, private-key material and existing catalog replacement.
- Testing 9 remains immutable; a real reviewed/signed catalog and matched release are still pending.

## 2026-10-05 - Published matched testing 8

[Customer testing 8](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.8) is published. Compiled private source 418753acfc9e0618810eaa7bc900f5f0a5640952, public installer/environment source efe2dbe900019bd1fa96217b0dac4dbef028a3e5, final workflow 37262001155. Downloaded artifact SHA-256 59cecfbe436d47485601139873fea9f1b0e3d48126a14f2d92a3ba0c9fe3128e matched GitHub; all eleven uploaded sizes/digests and five anonymous latest downloads matched. Three image scans contained zero HIGH/CRITICAL findings; compiled-only Controller/Agent isolation, deployed public key and fresh HTTPS/database setup passed. The downloaded Agent preparer produced compatible synthetic SE and Minecraft manifests without private repository access. Main CI/security/generic Host operations passed. Runtime approval and actual game/player/lifecycle/recovery acceptance remain pending; signed Windows distribution is not included. Earlier pending notes are historical. Testing 7 assets are unchanged.

## 2026-10-04 - Testing 8 preparation

Preparing a matched Controller/Linux Host Agent download for Space Engineers vanilla/Torch, Palworld and Minecraft Java/Paper/Fabric/Forge/NeoForge/Bedrock Host-approved package review. All nine choices require reviewed local packages and runtime/service policy; vendor downloads, game acceptance and Windows signed distribution remain separate. Testing 7 assets stay immutable. Publish and verify testing 8 assets before merging this bootstrap to main.

## 2026-10-04 - Publish matching testing 7 customer download

- Publish verified compiled Controller/Host packages and matching installer/updater with immutable updater pins, role selection, archive-backed image identity and preserving-data upgrades.
- Include signed generic Linux OCI placement, forward schema repair, bounded operations, Host upgrade/re-enrollment, MFA and mobile-navigation fixes; preserve operator catalog/trust with empty defaults.
- All eleven asset digests and anonymous download bytes verified. Actual game/customer-host acceptance remains separate; older Debian PostgreSQL upgrade guard retained.

# Changelog

## 2026-10-04 — Fix Host installer heredoc terminator

- Closed the Host Agent ZIP extraction Python block with its matching `HOST_ZIP_PY` delimiter. Bash can now parse the complete installer after download.
- No QA or VM execution performed per owner direction.

## 2026-10-04 — Make role choice installer step one

- Presented Controller versus Instance Host selection as step 01 of the interactive installer; Controller setup stages now follow as 02–06.
- Kept role selection inside the installer process; no standalone role-selection page was added.

## 2026-10-04 — Controller and Instance Host installer roles

- Added explicit `--controller` / `--host` selection and an interactive role chooser. Existing noninteractive setup must name a role; administrative bootstrap, reinstall, and resume modes retain their existing behavior.
- Instance Host mode downloads the Host Agent ZIP and checksum for the installer's matching release, verifies the digest, safely unpacks bounded regular files under the user's home, and runs Host enrollment as the regular operator account.
- Host setup requires existing Node.js 24, rootless Podman, and a systemd user manager. It does not create another Controller or install a game server.
- Public release assets are unchanged. Use maintained `main/install.sh` source until a future tagged installer release includes this support.

- 2026-10-04: Repair configuration-versus-manifest image identity checking in both standalone scripts. Derive portable configuration locks from the saved archive. Bind accepted OCI manifest IDs to hashed archive metadata and the exact locked configuration; keep rejection of other IDs. Add negative regression cases and an actual testing 6 package/Docker 29 classic/containerd reproduction workflow. Recover a prepared Alpine testing 6 installation through the corrected preserving-data updater rather than another wipe. Published testing 6 attachments remain unchanged; use the current repository bootstrap. Hosted configuration run 37178051407 passed all 17 regression tests and updater-pin verification; image-store run 37178051391 reproduced the old containerd failure and passed both repaired scripts on classic and containerd.

- 2026-10-03: Published v0.1.0-installtest.6 with the current agreements, compiled customer isolation, patched dependency runtime, matched public signing key, three image scan reports and a separate Linux Host Agent ZIP. Final merged hosted bundle and anonymous latest download/checksum verification passed. Real host/game acceptance remains pending.

- 2026-10-03: Clarify separate Linux support boundaries for the automatic Debian/Ubuntu x86_64 Controller installer and the prerequisite-based Linux Host Agent. Record distro/version-specific tests before claiming broader support.

## 2026-10-02
- Rebuilt Linux QuickStart as a single bootstrap script and short interactive wizard.
- Bundled application images in release assets instead of depending on private GHCR visibility.
- Added generated HTTPS for VM setup and image checksum/identity verification.
- Preserved non-root installation and existing data.

## 2026-10-02 — Automatic non-root prerequisites
install.sh now downloads rootless Docker 29.8.2 and Compose v2.39.4 automatically, starts the user service, and downloads/extracts missing Python, OpenSSL and iptables packages under the user's home using Debian/Ubuntu package sources without APT installation or sudo. It saves the Docker environment for subsequent logins and includes the TROA welcome/support/project message. System UID mapping helpers, assigned subordinate ID ranges, enabled user namespaces, package indexes and an active user systemd login must exist in the VM image; missing requirements are listed precisely. Unattended operation requires user lingering provisioned in that image. This is not a claim of zero host prerequisites or completed clean-VM acceptance.


## 2026-10-02 — Dedicated service account
The explicit --prepare-account mode performs only administrator-owned account preparation: creates bifrost with its own group and initially locked password, checks UID and privileged memberships and sudo policy, protects its home and enables user lingering. It refuses an existing privileged account without altering its groups or grants. Set a login password with passwd bifrost and log in directly as bifrost. Normal installation now requires bifrost and rejects sudo/wheel/docker/lxd/incus-admin membership and discoverable sudo grants. Application installation and services remain non-root; administrator preparation does not install or run the application. Bash syntax checked; real VM account acceptance pending.


## 2026-10-02 — Automated VM bootstrap (supersedes manual preparation)
Run the normal one-line installer as the current VM user. It requests administrator authentication using sudo, or su when sudo is unavailable/denied, prepares Debian/Ubuntu system prerequisites and nf_tables, creates/checks the non-privileged bifrost account, enables lingering and starts its user manager, then drops privileges with runuser and continues automatically. New service accounts have locked passwords; no passwd command or manual SSH switch is needed. The legacy --prepare-account option now invokes the same complete bootstrap. Existing installations and privileged account memberships remain fail-closed. Only host preparation is elevated; application setup/runtime remain non-root. Bash syntax passed; clean VM end-to-end acceptance pending.


2026-10-02: Set the administrator bootstrap PATH explicitly to include /usr/sbin and /sbin. Fixes modprobe command not found after successful package preparation when elevation inherits a normal user PATH. Shell syntax passed; VM retry pending.

2026-10-02: Fixed sudo -l exit-status false positive. Account preparation installs an explicit bifrost ALL=(ALL:ALL) !ALL policy validated with visudo, checks listed command permissions for conflicting grants, and retains privileged-group rejection. Existing bifrost account is reused. Shell syntax passed; real VM retry pending.

2026-10-02: Handle null Docker IPAM Config during subnet selection. Added --resume for an interrupted install before .env creation: require existing package/credentials and ownership, retain credentials, skip redownload and credential generation, continue configuration. Completed installations remain protected. Bash syntax passed; VM retry pending.

2026-10-02: v0.1.0-installtest.2 includes current customer onboarding UI. Added update.sh with checksum/image checks, configuration backup, preserved volumes/secrets and optional HTTPS licensing URL/public-key configuration. Compose now mounts the license verification key. License connectivity is pending the real reachable licensing-service endpoint and matching key; localhost:8081 is the master panel, not the remote VM's license server. Backend code is unchanged from the preceding packaged build. Shell/build validation passed; VM update acceptance pending.

2026-10-02: Corrected updater administrator PATH to include /usr/sbin and /sbin before runuser. Checks runuser availability explicitly. Fixes Debian su inheritance causing exec: runuser: not found before any application update. Bash syntax passed; VM retry pending.

2026-10-02: Linux test release v0.1.0-installtest.3 refreshes customer UI and installer/updater. install.sh --update downloads the release updater and verifies its checksum before preserving-data update. Master configuration UI/service settings remain private, excluded from customer builds. Existing VM: download current install.sh and run bash install.sh --update. Fresh VM: bash install.sh. Localhost API and UI restarted.

2026-10-02: Styled installer/updater terminal presentation: TROA banner, readable numbered sections, cyan/gold/green status output, progress-bar downloads, health-based task completion and concise final panel summary. NO_COLOR, non-TTY and dumb terminals use plain text. Package/image/service output is captured in mode-private temporary logs, retained with a diagnostic tail on failure. No fabricated progress percentages; underlying installation/update semantics preserved. Bash syntax passed; live VM presentation acceptance pending.

2026-10-02: Added explicit --reinstall for the requested disposable TROA VM reset. Requires typed WIPE, validates the standard canonical user-home target and ownership/configuration, then removes that Compose stack including volumes and its installation directory before reinstalling. Other locations and symlinked targets refused. This destroys the test panel database/admin/credentials; --update continues to preserve them. No VM wipe was executed remotely.

2026-10-02: Fresh install/reinstall completion URL always ends in /install and opens the existing first-run onboarding route.

2026-10-02: Corrected the installer welcome-banner project URL to therealmsofasgard.com. Bash syntax passed.

2026-10-02: v0.1.0-installtest.4 customer UI includes five-step onboarding and redesigned License & privacy activation/disclosure/status panel with explicit connection and MFA errors. Licensing/consent gates preserved. No master configuration UI is distributed. Existing data preserved with --update; --reinstall requires typed WIPE and resets test data.

## 2026-10-03 — Customer licensing setup

- Fresh installs now offer an explicit optional licensing-connection step, with https://bifrost.therealmsofasgard.com/api as the suggested TROA endpoint. Supply the matching issuer public PEM file obtained through a trusted channel; no issuer private key or owner credential is needed or accepted. Skipping leaves management gated until licensing is configured.
- Installer and updater validate the HTTPS root or /api URL and the issuer P-256 public key before replacing license settings. Invalid URLs, private keys, missing/oversized keys and wrong curves preserve the previous license URL/key. Other environment settings, including privacy-review fields, are preserved. This checks key type, not that the operator obtained the correct trusted issuer key.
- Three focused test groups passed across both embedded configuration paths (valid setup, eight invalid endpoints and four invalid-key inputs); both Bash syntax checks passed. Tests used disposable files and generated test keys. Initial Git OpenSSL/Bash execution was blocked by the Windows sandbox runtime; the same isolated checks passed outside it. No installer was run, public release uploaded, customer VM changed or live activation accepted. These changes are local on codex/customer-license-setup-20261003 and require packaging/release verification.

## 2026-10-03 - Hosted installer checks

- Added a read-only pull-request/manual workflow checking install.sh and update.sh syntax and the disposable licensing configuration tests on Ubuntu. It does not install Bifrost, publish packages, access issuer credentials or modify customer machines. Draft PR #1 remains unmerged. Hosted Ubuntu run 37134758662 at 7e5fa0c passed both shell syntax checks and all three licensing configuration test groups across installer/updater paths; this is not a customer installation or live activation test.

## 2026-10-03 - Customer testing release preparation

Version v0.1.0-installtest.5 adds a compiled-image bundle builder, defaults to the bundled TROA P-256 verification public key when licensing setup is chosen, and lets the local operator explicitly enable license testing while review details remain pending. Normal template remains BIFROST_LICENSE_TEST_INTAKE=false. Optional analytics, owner administration and private issuer/source are not enabled or distributed. The PostgreSQL image stays on major 17, versioned with the bundle. Updates preserve existing keys, accounts, secrets, review facts and testing setting unless explicitly changed. No Ubuntu/game-host acceptance claimed. Three disposable license-setup test groups and Bash syntax passed; hosted packaging, image scans, public release and actual host tests remain pending.

The patched Debian 12 PostgreSQL image still reported 16 CRITICAL and 102 HIGH findings without available fixes. The new customer testing bundle uses patched Alpine PostgreSQL 17 under its non-root postgres account. This changes libc/locale and runtime ownership; old Debian bundles are therefore refused by the updater before download or file/database mutation. A fresh installation or independently verified backup/restore migration is required. New Alpine installations carry BIFROST_POSTGRES_RUNTIME=alpine17-v1. The existing master database/runtime is unchanged. Clean-host and game acceptance remain deferred.

## 2026-10-03 - Published customer testing download

v0.1.0-installtest.5 was published at 19:02:06Z: https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-installtest.5 . Hosted build run 37146002967 verified compiled issuer/source isolation, three zero HIGH/CRITICAL vulnerability and secret scans, actual bundled fresh database migrations and first-admin setup over verified disposable HTTPS, and a separate Linux Host Agent archive without application source maps. The downloaded build artifact digest and all 11 uploaded release asset digests were checked; anonymous latest installer and SHA256SUMS match. Bundled public issuer key is readable by the non-root Controller.

This is a fresh-install testing download. Home Ubuntu installation, enrollment, game lifecycle, backup/recovery and failure acceptance remain for the owner to perform. Linux Host Agent is unsigned testing only. Earlier Debian database runtimes are refused by the updater before mutation; use a fresh install or separately verified backup/restore migration. No private issuer, private application source, credentials or private signing keys are distributed.

## 2026-10-03 - Disclosure v5 customer integration refresh

Prepare v0.1.0-installtest.6 for the creator's current Controller features and disclosure version 5. Personal user agreement acceptance is separate from administrator installation-license consent. The customer Controller cannot enable owner registry/configuration/recovery APIs, even through environment flags. Customer privacy identity and location belong to the local operator and default blank. The Alpine 17 update compatibility guard and data/key preservation remain unchanged. Hosted packaging, fresh migrations, image scans and licensing flow must pass before publishing; real Ubuntu and game-host acceptance remain pending.

## 2026-10-05 — Automatic creation testing 9 candidate

Prepare a matched immutable testing 9 Controller/web/database and compiled Linux Host Agent from PR #44's verified source. Update installer/environment and pin updater e9ffc7d6af53aeddbcd1cb612bb2181e48f7968f with SHA-256 44a6488824ef221166dd06a48a1c82bc1be3167e8315b37c1cde850c816103ff. Keep testing 8 assets and main bootstrap intact until the new build, scans, hashes and draft assets are verified, then promote this candidate. A newer package does not approve unsigned runtime recipes, certify real vendor games or include public Windows distribution. Hosted release build/publication remains pending at this entry.

## 2026-10-05 — Matched testing 9 published

Published testing 9 from private source fde51044090de7f786d78d6902d9c2ffecba59b5 and public installer/environment source 00514ebd23fae447030a790ec039b86980eb0572; workflow 37273201450 succeeded. The downloaded artifact SHA-256 af05705e877a07db36aabd29626a3049633728c8f8930ca275ab3c9c9cc4aff9 matched GitHub. All eleven uploaded asset sizes/digests and five cookie-free latest downloads match. Three image scans have zero HIGH/CRITICAL findings; compiled-only customer/Agent packaging, fresh HTTPS migrations/setup and deployed public licensing key passed. Updated Host archive includes the automatic installer and generated Java launcher. Public Docker classic/containerd checks now target the actual testing 9 package. Testing 8 assets remain unchanged. Real signed game catalog/runtime preparation and vendor acceptance remain pending; no Windows public distribution or remote customer update is implied.

## 2026-10-16 - Test 33 audit remediation release preparation

The owner authorized a matched master/customer release and website Ubuntu/Debian command update. Test 33 will include the compiled Controller/web/Linux Host audit fixes for refresh, heartbeat freshness, bounded Fleet reads, account-scoped local drafts and operational security. Customer packages continue to exclude the private issuer and owner administration. Earlier assets, installed data, keys and game/runtime catalog approvals remain unchanged. The updater is pinned to its exact source commit and SHA-256. Compilation and package-integrity checks are release work; manual QA and test suites are deferred. Publication and downloaded-asset evidence are recorded separately when complete.
