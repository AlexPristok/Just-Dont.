# South Deck · 2026-12-27

Rojo build JUST-DONT-SouthDeck.rbxl SHA-256 `02F379A619342B540A6F60CDE37C440D1932753C732B6AAD0031EC61EB3B6205`. Single-player Studio Play. Started with the door closed and the relay disabled. Three press/reset cycles passed on client and server with three event pairs. The chamber checker saw 715 anchored parts and 51 collidable parts excluding the separately streamed deck.

After reset one, walked through the airlock to Z=55. The first automated E immediately on approach did not switch on the relay. Retrying from the same spot succeeded. Both contexts showed Online=true and prompt disabled. The elevated panel showed the lake clue. Subsequent resets preserved both door and relay. Walked back through the opening from Z=43 to Z=13.

The original touch sensor missed a fall from (12,2,54). Rebuilt with server position checks every 0.2 seconds in the deck bounds. Repeated the same Play-only drop and observed the same character at (0,-0.30,12) with health 100 after 1.8 seconds. Output included a pre-character Player:Move warning and Studio Assistant load messages. No project script error observed. Simultaneous players and actual touch input still need testing.

# Local Studio regression · 2026-12-27

Rojo 7.8.1 built JUST-DONT-Milestone2.rbxl. SHA-256 `7709CD3575D830844543EF813E51BBD51B371F12E60F9AFAD23EB2D96EF0ED3E`. Compared all 12 Edit script sources to disk after normalizing line endings. The preserved M1 file still hashes to `763C7803059B964596C83299BACE734866D66D8B8931C195C2FAE4E2B67401D3`.

## Reproduce in Play

1. Open the local place and start one client. Inspect the title, enter the lab and check DO NOT PRESS. Walk to (0, -4) in X/Z and hold E for 0.8 s. Repeat while active. Walk to (15, 8) and hold E. Wait four seconds. Repeat three times.
2. Run [check_chamber.lua](../tools/check_chamber.lua) on client and server before pressing and after each transition settles for at least one second. Use default effects and motion. The helper returns the HUD text and Active flag for comparison with the expected phase. The optional Events field comes from a temporary Play-only OnClientEvent observer. Check for one anomaly and one reset per cycle.

## Observed

- Three successive keyboard cycles passed, with cumulative event pairs 1/1, 2/2 and 3/3. A duplicate press in cycle one produced guidance and no extra event. The green confirmation returned to the idle warning after every reset. Both contexts saw 711 anchored parts, 45 collidable. This count is not an FPS measurement.
- Each of four Neon fixtures restored #DCEBE5 and each PointLight restored #C0EDE0, enabled, 1.6 brightness and range 25. The cap returned from #FFD647 Neon to #D63630 SmoothPlastic. Console stayed #ECE8D5 SmoothPlastic. The 13 strips, clock, particle emitter, terminal highlight, ventilation filter and tremolo returned to baseline. The first version missed the strip target by one channel step. The final version assigns exact colors on tween completion.
- Forced a character respawn. Checked Galaxy A06 at 800×360, engine Level01, and iPhone 17 Pro at 874×402, Level21. Bottom banner clear of the warning and virtual controls. On the iPhone preset the first automated E did not activate. A Play-only Metal override was applied before confirming activation, causing diagnostic material assertions while idle and active. Retried, reached active, then used RESET. Both sides passed and event totals reached 4/4. No physical touch test. Restored default device and automatic quality. Simulator toolbar may remain open.
- On the preceding build toggled Audio, Effects and Motion off and back. Checked mix, playback, bloom, shadows and option text. Final build verified menu entry and default mix. Realistic lighting confirmed. Initial infinite wait warning did not recur after adding spawn focus. Studio logged built-in Assistant load failures and a pre-character Player:Move warning. No critical game script error seen. No multi-client, datastore, controller or sustained performance test.

# Test plan

## Milestone 1 · 2026-12-26

**Single-player loop passed.** Three normal cycles and one material recovery check ran in one uninterrupted local Studio Play session. The place was built from the working tree based on `73197da`. No published place was opened.

### Source inspection and build

The incoming server patch saved fixture and PointLight colors. It assumed fixed brightness, enabled flags and button defaults. The original anomaly did not change fixture materials. The HUD faded the reset notice without clearing it.

A separate baseline build reproduced the lingering notice and a HUD overlap with **DO NOT PRESS**. The initial color fix worked in that run. The final server code records starting values per fixture, emitter and button. The client cancels the previous fade and guards delayed updates by message ID. The three-second cooldown is measured from the last accepted press.

Rojo 7.8.1 built both versions with exit code 0. All five script sources in the final Studio Edit model matched the workspace after normalizing line endings. The tested file was `JUST-DONT-Milestone1.rbxl`, SHA-256 `763C7803059B964596C83299BACE734866D66D8B8931C195C2FAE4E2B67401D3`.

### How to repeat locally

1. From the project root, build a separate file with PowerShell and open it in Studio.

   ```powershell
   & "$env:LOCALAPPDATA\Programs\Rojo\rojo.exe" build default.project.json --output M1-recheck.rbxl
   ```

2. Start one-player Play. Check spawn above the green pad, the initial HUD and **DO NOT PRESS**. Turn around to check **DO NOT ENTER**.
3. Approach the red button at (0, -3, -8) and hold E for **Press anyway**. While active, try again after the three-second cooldown. Expect no second anomaly.
4. Approach the green console at (18, -2, 10) and hold E for **Reset experiment**. Check the green confirmation, then wait four seconds for the initial HUD. Repeat without restarting Play.
5. Compare each fixture by position on the server and client. Inspect Studio Output and both LogService histories for errors.

### Studio runtime observations

The character spawned near (0, 0.69, 12) with 100 health. The default 776 × 804 client view showed the button warning below the HUD. A reverse camera view confirmed the door warning. The avatar mesh was missing in captures during asset failures. Navigation and prompts still worked.

Studio character navigation and 0.8-second E holds exercised the actual prompts. A temporary client listener counted ExperimentMessage events. No test code was saved in the place.

| Check | Active | After reset |
| --- | --- | --- |
| Four fixtures | #FF375B, Neon | #DCEBE5, Neon |
| Four PointLights | #FF2D46, brightness 0.15, two enabled at X = -15 | #C0EDE0, brightness 1.6, all enabled |
| Button | #FFD647, Neon | #D63630, Neon |
| Console and prompts | #377F70, Metal, both prompts enabled | Unchanged |
| HUD | Red anomaly message naming the player | Green confirmation, then original title, background and transparency |

| Cycle | Cumulative anomaly / reset events | Server and client result |
| --- | --- | --- |
| 1 | 1 / 1 | Passed. Extra press while active produced no event. |
| 2 | 2 / 2 | Passed. Button retriggered and HUD returned to idle. |
| 3 | 3 / 3 | Passed. All four emitters matched the initial snapshot. |
| 4, material recovery | 4 / 4 | Passed. During Play only, all fixtures were set to Metal and the button to SmoothPlastic on the server. Both sides saw those changes and all five returned to Neon through the console. |

Each check included all four lamp positions, light range (25), button, console, prompt flags and player health. The client HUD was checked immediately and after the confirmation. No extra events or persistent state differences were observed.

### Output and separate DNS investigation

Studio Output truncated its older lines. The retained client and server LogService histories contained the server startup message once on the server and no project script errors. Studio also reported built-in Assistant plugin load warnings, failed asset requests, avatar mesh failures and Roblox service errors.

All 32 distinct failed animation IDs in the sampled histories also had DnsResolve errors. Of these, 27 matched Animation children of the avatar's Animate script and five matched IDs in its source. Failed mesh IDs included avatar body parts. The project source has no animation asset requests. Windows DNS returned RCODE_SERVER_FAILURE for assetdelivery.roblox.com and www.roblox.com while example.com resolved. The underlying DNS cause remains unknown. No errors were suppressed and no network or avatar settings changed.

### DNS retry · 2026-12-26

On the same build, both Roblox hosts resolved in Windows. A standalone HTTPS request to the asset host timed out after nine seconds. In Studio the avatar appeared after a delay. ContentProvider reported Success for all 27 animations under Animate. Idle, walk and run tracks played with nonzero lengths. The mood track reported Success but zero duration, so its visual behavior was not verified.

One more button and reset cycle passed on both server and client, including the return to the initial HUD. No DNS, animation fetch or mesh fetch errors appeared in the retry histories. The built-in Assistant plugin still reported load errors. One diagnostic command queried Humanoid before the character existed. The check was guarded and rerun. No game scripts or network settings changed during the retry.

### Still open

- [x] Repeat the avatar and Output checks once Roblox DNS resolves.
- [ ] Verify Rojo live sync separately from the successful local build.
- [ ] Join a second client during an anomaly and verify guidance and reset replication.


## Current M2 audit build · 2026-12-26

- [x] Current `default.project.json` builds with Rojo 7.8.1 (exit code 0).
- [x] Separate audit artifact exists at `builds/JUST-DONT-M2-audit.rbxl` (31,383 bytes).
- [x] Audit place launch was requested in Roblox Studio; Studio process showed the existing `JUST-DONT-Milestone2.rbxl` title as an open window. The generated audit place itself has not yet been positively identified as the active Studio document.
- [ ] Verify generated M2 place is active in Studio.
- [ ] Verify menu camera and title layout at desktop and narrow viewport.
- [ ] Verify audio/effects settings and prompt enable/disable behavior.
- [ ] Verify button anomaly and reset recovery in Play mode.
- [ ] Inspect server/client Output and check for runtime exceptions.
- [ ] Repeat interaction/reset and verify M1 regression behavior.

The latest Windows process check found no running Blender process and no TCP listener on 9876. The prior claim that the bridge was currently running is not supported by this fresh check.


### Continuation audit · 2026-12-26

- [x] Re-read current project instructions, README, implementation status, test plan, environment report, and production tracker.
- [x] Confirmed the existing working-tree ZIP checkpoint is present (943,633 bytes).
- [x] Rebuilt the current project with Rojo 7.8.1; exit code 0. Artifact: `builds/JUST-DONT-continuation-audit.rbxl`, 31,383 bytes, SHA-256 `832B33BC540F7085470018CF24654AEB36D585D3B5B38A2518232E4E8AF8F664`.
- [x] Confirmed Roblox Studio processes are responsive; one process command line references the continuation audit artifact.
- [ ] Studio UI/runtime verification: not possible in this chat because no Roblox Studio MCP or desktop UI inspection actions are exposed. Do not infer that the artifact is active or that runtime checks passed.
- [ ] Latest Blender process check: Blender 5.3.1 and two blender-mcp processes exist, but no listener on TCP 9876 was observed. Bridge functionality remains unverified.

No gameplay source files were modified during this audit.
