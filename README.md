# JUST DON'T.

**YOU WERE WARNED.** A Roblox physics sandbox and story adventure about suspicious instructions and unreliable worlds.

## Current milestone

Milestone 3 starts with [South Deck](docs/Relay.jpg). Build with `rojo build default.project.json --output JUST-DONT-SouthDeck.rbxl` while the output is closed. The first successful reset opens the south airlock behind the spawn. Walk to Relay 03, wait for the prompt and hold E. The signal remains online until this server shuts down.

Milestone 2 introduces Observatory 01, the first Caution Works lab. Choose SETTINGS to change audio, effects and motion. Choose ENTER LAB, approach the red switch and hold E. Follow the mint outline to RESET and hold E again. [Test notes](docs/TEST_PLAN.md) · [Roadmap](docs/ROADMAP.md) · [Mechanics](docs/MECHANICS_TRACKER.md)

## Setup and launch

Open the South Deck file in Studio and press Play. The chamber appears at runtime. Use another output name when Studio has the file open. Preserve the Milestone 1 and 2 places.

For live editing with [Rojo](https://rojo.space/), follow these steps.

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
