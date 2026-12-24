# Bifrost Server Manager

**Self-hosted game server management for Debian and Ubuntu x86-64**

Bifrost Server Manager gives gaming communities one web panel to install dedicated servers, protect their worlds, and share administration. Run everything on one machine or connect several Hosts and decide where each game runs.

**[Beta launch](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager)** · [Release status](#release-status) · [Games](#games-and-platforms) · [CurseForge integration](#curseforge-integration) · [Getting started](#getting-started) · [Support](#support-and-feedback)

[The Realms of Asgard (TROA)](https://therealmsofasgard.com/) develops Bifrost and publishes its installers, release packages, and [operator guides](docs/README.md) here. Bifrost requires a free installation license. You provide the machines and any accounts or licenses your games require.

## Release status

**Beta is scheduled for December 25, 2026 at 10 AM Eastern.** Follow the [launch page](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager) for beta access and installation updates.

**Controlled testing.** [v0.1.0-alpha.56.35 - Independent Setup and Appearance](https://github.com/troainc/Bifrost-Server-Manager-Public/releases/tag/v0.1.0-alpha.56.35) includes the current testing installer, checksums, and release notes. Separate runtime packages provide game-specific updates.

Already testing Bifrost? Read the [changelog](CHANGELOG.md) and [update guide](Docs/Automatic-Panel-Updates.md) first. Back up any existing world and test that you can restore it before upgrading.

## What you can do

Your community wants to try Palworld this weekend while your Valheim world stays online. Bifrost helps you find a machine with capacity for both games and pick unused ports. You can let moderators restart Palworld while reserving file access and restores for administrators.

- **Set up a game.** Choose a Blueprint, the recipe Bifrost uses to install and run a server. Review settings and ports, then adjust CPU, memory and storage estimates for your server before installation.
- **Run the server.** Start, stop, or restart it from your browser. Follow the console and respond to supported game prompts.
- **Monitor performance.** Track CPU and memory use alongside player counts, frame rates, or simulation speed where the game reports them.
- **Protect your worlds.** Browse files, edit supported settings, create backups, verify archives, and restore a saved world.
- **Schedule routine work.** Run a task once, at regular intervals, or when a machine reports an event.
- **Share administration.** Assign permissions by task. Open **Activity** to see who requested a change and how the job finished.
- **Keep players informed.** Send server updates to a Discord channel through a webhook or bot on supported games.

## Games and platforms

Each machine that runs game servers is a **Host**. Open **Blueprints → Ready to install** to see what’s available on your Hosts. The list depends on their approved Blueprints and installed software.

| Game | What to expect |
| --- | --- |
| [Valheim, Palworld, and Stationeers](Docs/Native-Survival-Install-Test-Package.md) | Linux server recipes use SteamCMD to retrieve dedicated server files. Review each game’s settings and ports before installation. |
| Minecraft | Java and Bedrock require separate server packages. Check your Host for the exact edition, game version, and loader you need. |
| [Space Engineers with Torch](docs/Torch-Wine-Controlled-Testing.md) | The Linux testing workflow runs Torch through Wine. The [Gates preview](#bifrost-gates) adds world design and sector planning. |
| [Space Engineers 2](Docs/SE2-Host-Preparation.md) | Experimental setup requires a compatible Host and game files you supply from an authorized source. |

See [supported release scope](Docs/Supported-Release-Scope.md) for platform limits and experimental features.

## Mods and integrations

| Provider | How it fits into Bifrost |
| --- | --- |
| SteamCMD | Retrieves dedicated server files from Steam for supported installs and updates. Some titles require an authorized account. |
| Steam Workshop | Look up an item by its published file ID. Supported game integrations can apply eligible content to a server. |
| TorchAPI | Find a plugin release and install eligible plugins on a stopped Space Engineers Torch server with administrator approval. |
| Modrinth | Look up Minecraft mods and modpacks, inspect release and loader information, and open the project page. |
| [CurseForge](#curseforge-integration) | API access requested. The first lookup covers Minecraft. Plans include discovery, installation, and updates across games. |

Read [how Bifrost uses Steam services](Docs/INTEGRATIONS.md) for details about provider requests and game downloads.

## CurseForge integration

**TROA has applied for access to the [official CurseForge API](https://docs.curseforge.com/rest-api/).** Bifrost works without CurseForge. Our goal is to help administrators choose community content for a specific game server, understand what players will need, and manage compatible installs and updates from the panel.

### What the panel does today

The first integration is a read-only lookup for Minecraft mods and modpacks. It requires an approved API key on the Controller. Without a key, the panel shows **API key required**.

With access enabled, an administrator can enter a project link, slug, or ID to check stable releases, game versions, loaders, and whether a dedicated server pack is listed. **View on CurseForge** opens the creator’s original project page. The lookup does not download or install any mod files.

- **Requests start with the operator.** The Controller sends the project ID or slug to CurseForge and requests release details for a matching project. Each lookup makes at most two API requests and shows up to eight releases.
- **Traffic stays limited.** The panel rate-limits lookups, requests results on demand, and marks responses to the browser `no-store`. It does not crawl the catalog, mirror projects, or prefetch files.
- **Credentials stay private.** The Controller reads its API key from a server-side file. Bifrost does not bundle a key in the installer, send it to the browser, or include player data, server files, or Bifrost license keys in a project lookup.

### Plans for multiple games

We want to support mods, modpacks, maps, and other server content wherever CurseForge permits access and Bifrost supports the game. The examples below illustrate planned checks, subject to approval and testing for each game.

| Example | What an operator needs to know |
| --- | --- |
| [Minecraft modpacks](https://www.curseforge.com/minecraft/modpacks) | Can we update the server pack without changing loaders? Which dependencies need to change with it? |
| [Palworld mods](https://www.curseforge.com/palworld) | Does this mod run on a dedicated server, and what does the Host need to load it? |
| [7 Days to Die mods](https://www.curseforge.com/sdtd) | Can the server apply the change on its own, or do players need matching files? |
| [Terraria maps](https://www.curseforge.com/terraria) | Can we start a new world from this map while keeping our existing world intact? |

### Planned installation and updates

1. **Find a project** by game, category, or name. See the creator, original listing, available files, and release notes.
2. **Check compatibility** with the selected server. Review game versions, dependencies, loader requirements, and any changes players need to make.
3. **Review the proposed change.** Compare releases, see which files would change, and plan for any restart.
4. **Approve the install or update.** Bifrost would back up the affected world and settings, retrieve only permitted files through official channels, check their integrity, and verify startup. Operators could restore the previous setup if a change fails.

### Creator credit and distribution

We plan to display creator credit and link to each project’s CurseForge page and author support options. [CurseForge explains](https://support.curseforge.com/support/solutions/articles/9000207877) that third-party downloads don’t count toward its download totals or Reward Program earnings. Operators will always have a direct route to the original listing.

For any future in-panel download, the author’s distribution choice applies to **every file, including dependencies**. If a required file is restricted or its permission cannot be verified, the installation will stop. Bifrost will not scrape pages, use alternate download links, or rehost files to bypass that choice.

Bifrost is independent of CurseForge and Overwolf. Access is subject to [Overwolf’s third-party API terms](https://support.curseforge.com/support/solutions/articles/9000207405-curse-forge-3rd-party-api-terms-and-conditions) and the permissions granted for each game and use.

## How Bifrost works

The **Controller** runs the web panel and coordinates jobs. A **Host Agent** on each game machine carries out approved jobs and reports the results. One Controller can manage several Hosts, or you can run both roles on one machine.

### Signed Blueprints and Bifrost Forge

Each **Blueprint** defines the runtime, installation steps, ports, settings, and files that must survive an update. Authorized publishers use **Bifrost Forge** to build and sign these recipes. The Forge catalog distributes Bifrost server recipes and contains no CurseForge mod files.

For example, a publisher who fixes a Valheim restart problem can attach test results to the revised recipe and release it to a pilot group. Your Controller verifies the signed revision. You decide when to approve it on each Host. Receiving a catalog update leaves running worlds on their existing recipes.

[Forge publisher guide](Docs/Bifrost-Forge-Operator-Guide.md) · [Subscribe to signed Blueprints](Docs/Blueprint-Subscriptions.md)

<details>
<summary>Monthly security updates for Forge releases</summary>

Authorized publishers must document security updates for every target at least every 30 days. The earliest deadline in a signed release applies to the entire batch. A missed deadline pauses new installations until the publisher submits current evidence and publishes a fresh signed revision. Existing servers keep their installed revisions. The global catalog is still planned.

</details>

### Bifrost Gates

**Experimental · Space Engineers.** Enable Gates under **Experimental features** to plan a world across multiple servers.

- In **World Designer Studio**, start from a blank layout or import supported save data. Move planets and moons, shape asteroid rings and belts in 3D, and check distances and overlaps. Save or export the design.
- In the **Command Map**, assign sectors to servers, plan routes between them, and find conflicting boundaries.

Building a playable save requires a compatible Torch construction worker. The preview focuses on design and planning. Seamless movement of players and grids between live servers remains in development.

## System requirements

Use a Debian or Ubuntu **x86-64 (AMD64)** machine with systemd. For a small Controller-only VM, start with **4 vCPUs, 8 GiB of RAM, and 40 GiB of free persistent storage**. Add capacity for the games you plan to host.

| Role | Requirements |
| --- | --- |
| Controller | Rootless Docker with the Compose plugin, persistent storage for PostgreSQL and recovery checkpoints, and browser access over HTTPS. The bundled setup uses TCP 8443 by default. |
| Game Host | Rootless Podman, a dedicated non-root service account with subordinate UID and GID ranges, a systemd user session, Node.js 24.22.3 or later in the 24.x series, and HTTPS access to the Controller. |
| Standalone | Both sets of requirements on one machine, with room for the panel, runtime images, game files, and backups. |

### Example game sizing

| Blueprint | CPU | Memory | Estimated install space |
| --- | ---: | ---: | ---: |
| Valheim | 2 cores | 4 GiB | 13 GiB |
| Stationeers | 4 cores | 12 GiB | 21 GiB |
| Palworld | 4 cores | 16 GiB | 41 GiB |

These estimates cover the game installation. Leave additional space for growing worlds, mods, cached runtime images, and backups. Review the reservations shown for your selected Blueprint before confirming.

## Getting started

For controlled testing, a **standalone installation** puts the Controller and game Host on the same machine.

1. Download the installer for your [release](#release-status), verify its checksum, and follow the [standalone installation guide](Docs/Standalone-Installation.md).
2. Open the HTTPS address printed by the installer. Choose **Run independently**, create your administrator account, set up multi-factor authentication, and save your recovery codes.
3. Review the installation terms and privacy notice, activate the free license, and approve your local Host and signed game catalog. Wait for the Host to come online.
4. Open **Blueprints → Ready to install**. Choose a game, review its settings, resources, and ports, then confirm the installation.
5. Follow the job in **Activity**. When the server is ready, join from a game client using the Host’s address and game port. The panel’s HTTPS address is for administrators.

To add another machine later, create a one-use enrollment code on the Controller and approve the new Host’s request. See the [operator guide](docs/USER_GUIDE.md) for deployment roles and enrollment.

## Licensing, privacy, and recovery

TROA offers Bifrost free of charge. Donations are voluntary. You can activate an installation and use the server management features without donating. Server administrators control their own team’s permissions.

Review the privacy notice in your installation for the data used in registration and license checks. **Optional product analytics are off by default.** Keep credentials, license keys, and recovery codes private.

Back up game worlds separately from the panel. Before a panel update, keep the verified recovery checkpoint and store its recovery key separately. Host Agent and game updates have their own procedures.

[Panel updates](Docs/Automatic-Panel-Updates.md) · [Recovery and key rotation](Docs/Recovery-and-Key-Rotation.md)

## How Bifrost compares

<details>
<summary>Game server management with AMP 2, AMP 3, and Bifrost</summary>

[AMP 2](https://cubecoders.com/AMP) and Bifrost both provide web-based game server administration. CubeCoders supports [community templates](https://discourse.cubecoders.com/t/about-community-contributed-configurations/2230), and the [AMP 3 beta](https://discourse.cubecoders.com/t/amp-3-beta-neptune-v3-0-4-release-notes/43842) adds multi-machine management and snapshot controls while continuing support for AMP 2 templates.

In Bifrost, you can trace a game recipe from the publisher’s test results through signing, delivery, and Host approval. That matters when you want to try a revision on one machine before offering it to the rest of your community.

</details>

<details>
<summary>Space Engineers world planning with Bifrost Gates and Nexus V3</summary>

[Nexus V3](https://se-nexus.net/docs/nexus-capabilities) divides a Space Engineers world into sectors across Torch instances and synchronizes shared data. Bifrost Gates brings world design and sector planning into the same panel that manages your servers. For a community that needs live travel between servers today, Gates is still a preview.

</details>

## Support and feedback

[The Realms of Asgard, Inc.](https://therealmsofasgard.com/) is a nonprofit organization bringing people together through gaming, mental health advocacy, and education.

- **Need help?** Visit the [Bifrost project page](https://therealmsofasgard.com/gaming-hub/bifrost-server-manager) or [join TROA on Discord](https://discord.com/invite/troainc).
- **Found a bug?** [Open an issue](https://github.com/troainc/Bifrost-Server-Manager-Public/issues). Include the Bifrost version, operating system, game, Blueprint revision, and steps to reproduce it. Remove credentials and personal information from screenshots and logs.
- **Reporting a security or privacy concern?** [Contact TROA privately](https://therealmsofasgard.com/contact) to arrange a secure way to share details. Keep sensitive reports out of public issues.
