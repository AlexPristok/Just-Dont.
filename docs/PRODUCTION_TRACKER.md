# JUST DON'T. — Production tracker

Updated: 2026-12-27

Current checkpoint supersedes the earlier audit entries below. Local Studio MCP connected, the rebuilt M2 passed three consecutive cycles and a further reset after respawn. See TEST_PLAN.md and MECHANICS_TRACKER.md. The Blender bridge timed out, but the Blender background export worked.

This tracker reflects verified source/build evidence, not assumed feature completion.

## Release gates

M3 checkpoint · South Deck is playable after the first reset. See TEST_PLAN.md for the isolated fall test and the first-input caveat. The earlier audit records below are historical.

- [x] Existing project inspected; original Milestone 1 sources and documentation retained.
- [x] Safe working-tree archive created: `backups/JUST-DONT-worktree-20261226-230749.zip` (943,633 bytes; excludes the active .rbxl.lock file and Git internals).
- [x] Rojo 7.8.1 build succeeds from current working tree; output: `builds/JUST-DONT-M2-audit.rbxl` (31,383 bytes).
- [x] Visual Foundation playtested in Roblox Studio. Physical touch and controller testing remain open.
- [ ] Core gameplay framework complete.
- [ ] Six Story chapters playable end-to-end.
- [ ] All 45 mechanics individually implemented and tested.
- [ ] Sandbox complete.
- [ ] Create mode complete.
- [ ] Play mode complete.
- [ ] Multiplayer tested with multiple clients.
- [ ] Persistence tested, including failure/retry and migration.
- [ ] Audio and dialogue fully integrated and reviewed.
- [ ] Security and performance checks completed.
- [ ] Full regression testing completed.
- [ ] Documentation and release review completed.
- [ ] Publish only after separate explicit authorization.

## Campaign chapters

- [ ] 1 — DO NOT ENTER
- [ ] 2 — DO NOT PRESS
- [ ] 3 — DO NOT TRUST
- [ ] 4 — DO NOT LOOK BACK
- [ ] 5 — DO NOT ESCAPE
- [ ] 6 — JUST DON'T

## Game modes

- [ ] Story
- [ ] Sandbox
- [ ] Create
- [ ] Play

## 45-mechanic implementation ledger

| # | Mechanic | Status |
|---:|---|---|
| 1 | Rule-changing button | [x] M1 anomaly trigger/reset prototype; expansion pending |
| 2 | Physics-driven machines | [ ] |
| 3 | Watching NPC | [ ] |
| 4 | Random-wish vending machine | [ ] |
| 5 | World beneath the map | [ ] |
| 6 | Environmental disasters | [ ] |
| 7 | NPC construction judge | [ ] |
| 8 | Living objects | [ ] |
| 9 | Portals to different worlds | [ ] |
| 10 | Word-reactive world | [ ] |
| 11 | Amusement park | [ ] |
| 12 | Factory and automation | [ ] |
| 13 | Personal player plots | [ ] |
| 14 | Creature collection | [ ] |
| 15 | Challenge editor | [ ] |
| 16 | Multiplayer vehicles and machines | [ ] |
| 17 | Hide-and-seek in player builds | [ ] |
| 18 | Cooperative disasters | [ ] |
| 19 | Shared server secret | [ ] |
| 20 | World learns player behavior | [ ] |
| 21 | Programmable objects | [ ] |
| 22 | Custom server anomaly | [ ] |
| 23 | Fake developer NPC | [ ] |
| 24 | Invention museum | [ ] |
| 25 | Controllable giants | [ ] |
| 26 | Black hole | [ ] |
| 27 | Mutation laboratory | [ ] |
| 28 | Living island | [ ] |
| 29 | Anything-goes races | [ ] |
| 30 | Endless bunker | [ ] |
| 31 | NPCs with individual jobs | [ ] |
| 32 | Night mode with different rules | [ ] |
| 33 | Portal gun | [ ] |
| 34 | Inventory overload effects | [ ] |
| 35 | Anomaly museum | [ ] |
| 36 | Living treasures | [ ] |
| 37 | Player-driven economy | [ ] |
| 38 | Mirrored world | [ ] |
| 39 | Chain reactions | [ ] |
| 40 | Server-wide megaprojects | [ ] |
| 41 | Fake updates as gameplay events | [ ] |
| 42 | Living shadow | [ ] |
| 43 | Worlds assembled from player fragments | [ ] |
| 44 | Absurd achievements | [ ] |
| 45 | Reality-malfunction mode | [ ] |

## Exact next task

Open the generated M2 audit place in Roblox Studio and verify runtime startup, title menu, camera framing, UI/settings, button anomaly, reset, repeat cycle, and Output. Do not proceed to chapter/persistence implementation until M2 regression is confirmed or its blockers are documented. Studio MCP tools are not exposed in this chat; the desktop process is available, but no automated Studio inspection action has yet passed in this session.

## Tool state at checkpoint

- Desktop Commander remote device is online; allowed directory is limited to the Roblox project.
- Rojo 7.8.1 is installed at the local Programs path and builds successfully.
- Blender 5.3.1 executable exists in Steam library. Blender process and port 9876 listener were absent at the latest check; Blender MCP bridge is therefore not currently running.
- Roblox Studio is installed and a local Milestone 2 place is open. Roblox Studio MCP tools are not exposed to this conversation.
- Git repository exists with historical commits. The working tree contains pre-existing uncommitted source, documentation, and asset changes; do not reset or clean them.
- ElevenLabs and Context7 tools are not exposed in this conversation. Availability through other app sessions must not be assumed.
- No publishing, paid credits, purchases, or remote repository operations performed.


## Continuation checkpoint · 2026-12-26

- [x] Re-inspected the existing project and key documentation; Milestone 1 and current M2 source were preserved.
- [x] Confirmed existing backup ZIP is present (943,633 bytes).
- [x] Fresh Rojo 7.8.1 build passed: `builds/JUST-DONT-continuation-audit.rbxl`, 31,383 bytes, SHA-256 `832B33BC540F7085470018CF24654AEB36D585D3B5B38A2518232E4E8AF8F664`.
- [ ] M2 runtime regression remains blocked: Roblox Studio processes are responsive and one command line references the audit artifact, but no Studio UI/MCP inspection actions are exposed in this chat. Menu, camera, audio/effects, button/reset loop and Output have not been verified in this continuation.
- [ ] Blender is running and two blender-mcp server processes exist, but TCP 9876 has no observed listener. Do not mark bridge online.
- [ ] Git working tree still contains pre-existing modified and untracked project files. Do not reset/clean; current changes are preserved.

**Next task:** obtain an actual Roblox Studio control/inspection interface in this chat, or have the user run the documented Studio playtest for the current audit artifact. Until then, only implement independent source tasks with a separate build and explicit regression blocker note. Do not claim runtime validation.
