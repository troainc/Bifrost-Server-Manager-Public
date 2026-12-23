# Bifrost Server Manager

Bifrost Server Manager is a self-hosted web panel for dedicated game servers, built by The Realms of Asgard (TROA). It competes directly with game server managers such as AMP. The goal is to give server owners one place to install games, keep them running, and share day-to-day administration with their team.

Bifrost is designed for community owners running a single server and operators managing several games across multiple machines. A community can run the panel and its games on one machine, then enroll more machines as it grows. Operators use the same web panel to see where each server runs, who can manage it, and what needs attention.

## What you can do

- **Install and configure games.** Choose a game Blueprint, review its settings and adjust resource recommendations, and select the machine that will run it. For supported Steam games, SteamCMD retrieves the dedicated-server files from Steam.
- **Operate servers from the browser.** Start, stop, or restart an instance, follow its console, and check CPU and memory usage. Compatible game integrations can report player counts, FPS, and simulation speed.
- **Manage files and backups.** Browse server files, upload content, edit supported configuration, and manage backups from the same workspace.
- **Share administration.** Assign permissions for tasks such as controlling servers or managing files. Review jobs and their results in the activity history.
- **Keep your community informed.** Configure Discord notifications per server through a webhook or bot where the integration is available.

## How it works

The **Controller** runs the web panel and coordinates work. A **Host Agent** runs on each approved game machine and handles permitted operations on that machine. One Controller can manage several Hosts. In a standalone installation, the Controller and Host run on the same machine.

A **Blueprint** describes how to install and run a particular game. It defines the runtime, ports, settings, and persistent files. When creating an instance, an operator chooses the Blueprint and Host, reviews the proposed configuration, and follows the installation in the panel. A Blueprint also determines which game-specific controls are available after setup.

## What sets Bifrost apart

### Bifrost compared with AMP and AMP 3

AMP 2 and Bifrost both cover the day-to-day work of hosting a game server, including settings, consoles, files, and backups. CubeCoders' AMP 3 public beta continues that work with improvements to multi-machine management, snapshots, file management, and access control. Bifrost's distinctive workflows are publishing an exact game recipe through Forge, approving that signed revision on each Host, and designing Space Engineers worlds in the same panel that manages the servers.

| Workflow | AMP 2 | AMP 3 public beta | Bifrost |
| --- | --- | --- | --- |
| Add or maintain a game recipe | Uses built-in and community templates. Administrators can add their own template repositories. | Uses the AMP template library and supports templates written for AMP 2, with compatibility varying by template. | Authorized publishers can build a recipe in Forge, attach test evidence to its exact revision, sign it, and distribute it to selected subscribers. |
| Control when an installation recipe reaches a Host | Administrators select a template from the panel's configured sources when creating a server. | Administrators deploy from templates and choose the game's version where the template exposes it. | Catalog delivery and Host approval are separate. An operator can see the proposed recipe revision and approve it for installation. Existing jobs keep the exact recipe they were issued with. |
| Prepare a Space Engineers world | CubeCoders documents running Torch and importing configuration from a prepared world. | Public beta documentation describes template-driven game installation and configuration. | The experimental World Designer Studio imports supported world data, edits planets and asteroid belts in 3D, and checks spacing and overlaps before a world is built. The Gates Command Map adds sector assignments and route planning alongside the fleet. |

For example, a publisher updating a Valheim recipe can record the install and restart results for that revision, send it to a pilot group, and publish it more widely after review. The receiving Controller verifies the release, and the Host operator decides when to approve the new recipe. Servers already running keep their existing recipe until an operator changes it.

### Signed Blueprints · Available in the current testing release

Bifrost can verify who published a game recipe and that it matches the signed revision. A Blueprint records the runtime, game files, ports, and setup rules for that revision. The Host still has to approve the recipe before it can install a game. Receiving a catalog update leaves running servers on their existing recipes until an operator takes action.

### Bifrost Forge · Available to authorized publishers

Forge is where Bifrost publishers build game recipes, record tests, sign releases, and send one game or a batch to subscribed installations. A publisher can test a revision with a pilot group before offering it more widely. Customer Controllers receive the signed catalog, and their operators decide what to approve and install. Automation for running those tests and scheduling releases remains in development.

#### Monthly maintenance for Forge releases

Authorized publishers must document security updates for every target at least every 30 days. The earliest deadline in the release applies to the entire batch. A missed deadline pauses new installs until the publisher submits current evidence and publishes a fresh signed revision. Existing servers can keep running.

#### Global catalog · Planned

Once a Forge Blueprint is approved for general release, it will be listed in the global Bifrost catalog. The creator will be responsible for submitting a security update every month. If the Blueprint misses its monthly update deadline, Bifrost will automatically move it to **Holding** and remove it from new installation choices. It will return to the global catalog after a security update is submitted, reviewed, and approved. Existing game instances will keep running on their installed revisions, and Hosts will continue to approve the recipes they install.

### Bifrost Gates · Experimental Space Engineers workspace

Gates is Bifrost's browser-based workspace for planning a network of Space Engineers servers. The Command Map shows which servers own each sector, how travel routes connect them, and where sector boundaries overlap. Operators can review their map and server assignments in the same panel they use to manage their fleet.

#### World Designer Studio · What you can do today

- **Start with a new layout or inspect an existing world.** Import supported Space Engineers save data, including SBC files, to see the world's layout and plan how to divide it across servers.
- **Edit the system in 3D.** Move and resize planets, moons, asteroid rings, and belts. Enter exact coordinates and dimensions, inspect distances as you make changes, and use Undo to revise the layout.
- **Review and save the plan.** Check object overlaps in Studio and sector conflicts in the Command Map. Save or export the design for another editing session.
- **Build a playable save with a compatible worker.** A prepared Torch construction worker can write game-native voxel data. Local Windows Torch tests generated a moon, an asteroid ring, and a tilted belt, then reopened the save and verified the asteroid data. Linux construction and general worker availability remain in development.

#### Bifrost Gates and Nexus V3

| | Bifrost Gates | Nexus V3 |
| --- | --- | --- |
| Administration | Browser workspace built into Bifrost Server Manager | Separate Nexus Controller for a network of Torch servers |
| World preparation | Integrated 3D world authoring, save import, and sector and route planning | Cluster and sector configuration, including import from an existing world save |
| Live gameplay | Local prototypes have transferred a player, inventory, and a grid using a reconnect. Continuous movement during the handoff remains in development. | Supports live travel and synchronizes shared game data such as factions, identities, and economy across servers. |

The public Gates preview focuses on world design and network planning. Seamless player and grid handoffs between separate servers, broader shared player data, and production travel validation are still being built.

## System requirements

The current Linux installer targets **Debian and Ubuntu on x86-64 (AMD64)** with systemd. You can run the Controller and game Host together or place them on separate machines.

| Role | Requirements |
| --- | --- |
| **Controller** | Rootless Docker with the Docker Compose plugin, persistent storage for PostgreSQL and recovery checkpoints, and a browser-accessible HTTPS endpoint. The bundled setup uses TCP 8443 by default. |
| **Linux game Host** | Rootless Podman, a dedicated non-root service account with subordinate UID and GID ranges, a working systemd user session, and Node.js 24.22.3 or later in the 24.x line. The Host must be able to reach its Controller over HTTPS. |
| **Standalone installation** | Both sets of requirements on one machine. Plan separate capacity for the panel, container images, and the games you intend to run. |

For a **small Controller-only VM**, start with **4 vCPUs, 8 GiB RAM, and 40 GiB of free persistent storage** as a sizing recommendation. Game Hosts need resources based on the selected Blueprint, player count, mods, and worlds. The panel shows the proposed resource reservations and game ports during setup.

| Example Blueprint | Game CPU | Game RAM | Install disk estimate |
| --- | ---: | ---: | ---: |
| Valheim | 2 cores | 4 GiB | 13 GiB |
| Stationeers | 4 cores | 12 GiB | 21 GiB |
| Palworld | 4 cores | 16 GiB | 41 GiB |

Disk estimates are rounded up from the recipe values. Allow extra space for cached images, world growth, and backups. Hosts need outbound access to the relevant download providers. Players connect through the selected game and query ports on the Host, using the protocol defined by the Blueprint.

## Current scope

**v0.1.0-alpha.56.30 - Server Controls and Packages** is a testing prerelease for Debian and Ubuntu on x86-64. Game availability depends on the released Blueprints and the Host setup. Console commands, player information, and performance readings depend on what each game and its integration expose.

This repository is the public distribution and documentation repository for Bifrost Server Manager.
