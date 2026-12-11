# SHADOW SHOOTER — Android-first starter

A small Godot 4 offline 3D prototype intended as the starting point for an Android game.

## Included
- Dark/cyan lobby UI with a large **START MATCH** button
- Store, Character, Vault, Weapon, Missions and Events menu labels
- MP5 and MP40 listed in the lobby loadout
- Procedurally generated training arena with cover blocks
- Third-person camera and placeholder capsule player
- Eight simple bot opponents
- Health, ammo, kills and shrinking safe-zone timer
- Touchscreen FIRE, RELOAD and JUMP buttons

## Open in Godot
1. Install Godot 4.x Standard (not .NET).
2. Clone or download this repository.
3. Open Godot Project Manager → Import.
4. Select this repository's `project.godot`.
5. Run the project.

## Android export
Install Godot export templates and configure Android SDK/JDK paths in Editor Settings → Export → Android. Add an Android export preset and export an APK.

## Current limitations
This is **not a finished Free Fire-style game**. Player and bot characters are capsule placeholders. MP5/MP40 are currently loadout labels, not finished 3D weapon models. Proper mobile movement joystick, weapon inventory, weapon models/animations, sound, vehicles, squads, matchmaking, online multiplayer, server infrastructure and 100-player matches are not included yet. Test on a real Android phone and optimize for its hardware before release.
