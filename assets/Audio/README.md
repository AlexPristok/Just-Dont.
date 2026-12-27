# Chamber 01 sound design

Arrival.wav, Warning.wav, Alarm.wav and Reset.wav are local English timing studies made with Windows Zira. They are not linked to Roblox or cleared for distribution. Review or replace the voice and verify rights before uploading. The in-game mix uses the built-in sources below.

Make the controls feel mechanical. A light contact previews the menu choice. A heavy relay and a brief pressure change mark a real button press. The ventilation should feel wrong until the experiment resets.

## Sources and routing

The editable source is [Audio.lua](../../src/client/Audio.lua). Its layers, envelopes and mix are specific to this game. The raw effects are built into Roblox and referenced in place under `rbxasset://sounds/`. The project bundles no recordings, music or Creator Store imports. No upload or paid generation is needed.

| Layer | Built-in source | Treatment |
| --- | --- | --- |
| Contact | `volume_slider.ogg` | Short high hover, lower click, brighter reset contact |
| Relay | `action_jump_land.mp3` | Fast return on menu clicks, slow plunger on the red button |
| PressureDrop | `impact_explosion_03.mp3` | Low-pass sweep from 420 to 95 Hz, stopped on reset |
| Release | `action_get_up.mp3` | Accelerating mechanical release during recovery |
| Ventilation | `action_falling.ogg` | Slow airflow loop with a resonant duct filter and 1.65 Hz amplitude modulation during an anomaly |

Five reusable AudioPlayers feed a client-only 2D mix in `SoundService.JustDontAudio`. The menu and chamber-wide cues remain audible from any camera angle. Positional machine audio and music are outside this first room mix. The implementation uses [Roblox audio objects](https://create.roblox.com/docs/audio/objects) with the built-in assets so it does not depend on [AudioStreamWriter](https://create.roblox.com/docs/reference/engine/classes/AudioStreamWriter), which currently supports Studio only.

## Client calls

- `Audio.Start()` builds the graph once. Unavailable audio leaves gameplay running.
- `Audio.SetEnabled(boolean)` mutes this mix and stops all tails. Re-enabling resumes the current ambience.
- `Audio.SetActive(boolean)` changes the airflow for a live transition or an initial state snapshot. It never plays a button strike.
- `Audio.Play(cue)` accepts `hover`, `click`, `anomaly` or `reset`. Use the last two only on live server notifications. Unloaded one-shots are skipped.

## Studio checks

1. Start Play, inspect the client graph and check that all five AudioPlayers become ready. Only Ventilation should loop. Move rapidly across menu choices and click. Expect restrained, distinct accents.
2. Press the red button. Confirm a single latch and pressure drop. After a second, Duct frequency should be 168 Hz and AudioTremolo depth 0.55. A rejected second press should stay quiet.
3. Mute during the anomaly. Check that all players stop. Re-enable and listen for the pulsing air without another impact. Reset and allow one second for Duct to return to 290 Hz and tremolo depth to zero.
4. Repeat after respawning and check for a single graph. Inspect Output for asset or wiring failures. With a second client, verify local mute and quiet entry during an active anomaly.

An isolated Studio client probe ran the module against an AudioAnalyzer in the existing local Milestone 1 playtest. All five sources loaded. Approximate measured peaks were 0.043 on hover, 0.095 on click, 0.191 on press and 0.093 on reset. Mute measured zero. The idle filter and modulation returned after reset and twelve quick state and mute changes. The temporary graph was removed. This measured the signal before the speakers. Listening quality, menu event wiring and multiplayer require separate checks.
