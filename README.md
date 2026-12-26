# JUST DON'T.

**YOU WERE WARNED.** A Roblox physics sandbox and story adventure about suspicious instructions and unreliable worlds.

## Current milestone

Milestone 1 is implemented in source: a facility test chamber, a suspicious button, warning signs, a server-controlled anomaly, and a reset interaction. Studio execution has not been verified because Roblox Studio and a Studio connection are not available in the inspected environment.

## Setup and launch

This project uses [Rojo](https://rojo.space/) filesystem synchronization.

1. Install Roblox Studio and Rojo, then install/enable the Rojo Studio plugin.
2. From this directory run `rojo serve default.project.json`.
3. In Studio, open a new Baseplate, connect the Rojo plugin to the running server, and sync the project.
4. Use **Test → Start** to run the experience. The server builds the prototype chamber at runtime.

No external assets or paid generation services are required. The first milestone uses built-in Roblox parts and UI.

## Project map

- `src/shared/Config.lua` — shared experiment settings.
- `src/server/WorldBuilder.lua` — creates the chamber and interactable props.
- `src/server/ExperimentService.lua` — server-authoritative trigger and reset behavior.
- `src/server/Main.server.lua` — startup wiring.
- `src/client/Hud.client.lua` — status and event presentation.
- `docs/` — design, architecture, test plan, environment report, and implementation status.

## Recovery

The project is tracked in Git. Use `git status` and `git log` before changes. Revert a specific tracked file with `git restore -- <path>` if needed. Do not reset the whole repository to recover one file.

## Verification boundary

Local checks can validate JSON structure and source presence. Only a Studio playtest can verify Roblox runtime behavior, prompt interaction, replication, and reset behavior in the actual engine.
