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

## Current scope

**v0.1.0-alpha.56.29 - Valheim and Palworld** is a testing prerelease for Debian and Ubuntu on x86-64. Game availability depends on the released Blueprints and the Host setup. Console commands, player information, and performance readings depend on what each game and its integration expose.

This repository is the public distribution and documentation repository for Bifrost Server Manager.
