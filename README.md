# Bifrost Server Manager

Bifrost Server Manager is a self-hosted web panel for dedicated game servers, built by The Realms of Asgard (TROA). It competes directly with game server managers such as AMP. The goal is to give server owners one place to install games, keep them running, and share day-to-day administration with their team.

Bifrost is designed for community owners running a single server and operators managing several games across multiple machines. A community can run the panel and its games on one machine, then enroll more machines as it grows. Operators use the same web panel to see where each server runs, who can manage it, and what needs attention.

## What you can do

- **Install and configure games.** Choose a game Blueprint, review its settings and resource requirements, and select the machine that will run it. For supported Steam games, SteamCMD retrieves the dedicated-server files from Steam.
- **Operate servers from the browser.** Start, stop, or restart an instance, follow its console, and check CPU and memory usage. Compatible game integrations can report player counts, FPS, and simulation speed.
- **Manage files and backups.** Browse server files, upload content, edit supported configuration, and manage backups from the same workspace.
- **Share administration.** Assign permissions for tasks such as controlling servers or managing files. Review jobs and their results in the activity history.
- **Keep your community informed.** Configure Discord notifications per server through a webhook or bot where the integration is available.

## How it works

The **Controller** runs the web panel and coordinates work. A **Host Agent** runs on each approved game machine and handles permitted operations on that machine. One Controller can manage several Hosts. In a standalone installation, the Controller and Host run on the same machine.

A **Blueprint** describes how to install and run a particular game. It defines the runtime, ports, settings, and persistent files. When creating an instance, an operator chooses the Blueprint and Host, reviews the proposed configuration, and follows the installation in the panel. A Blueprint also determines which game-specific controls are available after setup.

## What sets Bifrost apart

### Signed Blueprints · Available in the current testing release

Bifrost can verify who published a game recipe and that it matches the signed revision. A Blueprint records the runtime, game files, ports, and setup rules for that revision. The Host still has to approve the recipe before it can install a game. Receiving a catalog update leaves running servers on their existing recipes until an operator takes action.

### Bifrost Forge · Available to authorized publishers

Forge is where Bifrost publishers build game recipes, record tests, sign releases, and send one game or a batch to subscribed installations. A publisher can test a revision with a pilot group before offering it more widely. Customer Controllers receive the signed catalog, and their operators decide what to approve and install. Automation for running those tests and scheduling releases remains in development.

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

## Current scope

**v0.1.0-alpha.56.29 - Valheim and Palworld** is a testing prerelease for Debian and Ubuntu on x86-64. Game availability depends on the released Blueprints and the Host setup. Console commands, player information, and performance readings depend on what each game and its integration expose.

This repository is the public distribution and documentation repository for Bifrost Server Manager.
