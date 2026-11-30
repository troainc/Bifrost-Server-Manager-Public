# Alpha 56.11 — World Designer Studio

This source candidate expands Bifrost Gate’s integrated web workspace. It is separate from a published, signed application installer.

## Included changes

- Move and resize planets, moons, asteroid rings and belts in 3D; numeric editing and Undo remain available.
- Preview hollow asteroid bands with stone textures, selected positions and distances. Rock previews are enlarged for visibility.
- Set the asteroid count, band radius/width and minimum/maximum diameter. Existing density records remain compatible.
- Generate persistent asteroid voxels through the prepared, isolated Torch construction worker, then save and cold-reload the world with identity, geometry and voxel-hash verification.
- Use the wider Gate workspace and full-width expanded canvas with object/property drawers.
- Assign product access using checkboxes on the owner’s existing license, with audited autosave and independent donation levels.

## Construction bounds and verification

Custom asteroids use integer diameters of 16–512 metres, defaulting to 64–256 metres. Each world permits at most 2,048 custom asteroids; the band must be at least twice the maximum asteroid diameter. Seeded placements follow the plane normal and reject overlaps. Generated downloads retain the canonical world and Workshop references, while private engine backup copies stay in the construction job.

Actual local GUI acceptance generated a 19 km Moon, 128 ring asteroids and 96 tilted-belt asteroids. The saved world cold-reloaded with all 224 asteroid voxel hashes and six scalar settings matching. A separate asteroid-only world also passed. These are local Windows Torch construction checks. Linux construction, player joins, runtime streaming and the maximum-count workload are not certified by them.

## Availability

The live Controller continues to require a supported construction worker before it can build playable worlds. This update does not add a production worker connection or publish new signed release assets. Private visual libraries and owner-authorized game files stay outside GitHub. Accounts, pairing, worlds and existing server configuration are preserved.
