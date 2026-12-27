# Environment report

## Blender bridge diagnosis · 2026-12-27

Claude Code project C:/Users/yeza in ~/.claude.json uses server `blender`, STDIO, command `uvx`, arguments `["blender-mcp"]`, env `{}`. The running compatibility package blender-mcp 2.0.0 delegates to mcp-for-blender 2.7.0. Default BLENDER_HOST is localhost and BLENDER_PORT is 9876. Its BlenderConnection sends a JSON type and params to the Blender add-on over loopback TCP. A live get_scene_info returned success.

The installed desktop client is Codex 26.1218.6710.0. Its ~/.codex/config.toml server `Blender` uses STDIO with ~/.local/bin/uv.exe, arguments `--directory %LOCALAPPDATA%\JUST-DONT-Tools\blender_mcp\mcp run blender-mcp`. This local Blender Lab package 1.0.2 uses BLENDER_MCP_HOST and BLENDER_MCP_PORT, also defaulting to localhost and 9876. Its execute messages require null-terminated JSON. The listener expects plain JSON and treats a decode failure as an incomplete message. The native call reported `timed out awaiting tools/call after 300s`. Both add-ons were enabled. The listening socket belongs to Blender, not to the STDIO process.

Use `./tools/check_blender.ps1` to reuse the client from the active Claude uvx environment. For a separate round trip pass `-Cube backups/BlenderBridge/AnotherCube.blend` with an unused name. The test writes a temporary scene as a library and loads it into Blender again. Verified 8 vertices, 6 faces, Signal amber, metallic 0.35 and unchanged active scene, dirty flag, object names and mesh/material counts. No second server, installation, tunneling, or Claude configuration changes. The direct client works. It does not attach to Claude's private STDIO streams or repair the native Codex tool binding.

Codex supports local STDIO. ChatGPT custom MCP connections document remote endpoints or a supported tunnel, not a local command. No separate ChatGPT Desktop version was detected here. See [Codex transports](https://developers.openai.com/codex/mcp/) and [ChatGPT connections](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt).

ElevenLabs had no registered tools, no Codex MCP entry and no exact provider result in the plugin directory. This is a discovery gap. Authorization could not be tested. All four Windows WAV hashes matched before and after diagnostics. No ElevenLabs clip, import test or credits used.

## Milestone 2 · 2026-12-27

Rojo 7.8.1, local Studio MCP, project filesystem and Windows Desktop Commander responded. Blender 5.3.1 ran the control exporter in background mode. Port 9876 was listening but that alone does not verify Blender MCP. Context7 appeared in the directory without callable documentation tools. No ElevenLabs generation tools were exposed. Four local English audition WAVs were synthesized with Windows Zira. No audio upload, paid service or publication. Live sync and multi-client simulation remain unverified.

## Milestone 1 follow-up · 2026-12-26

Studio MCP connected and Rojo 7.8.1 built the local place. See [the test report](TEST_PLAN.md) for the verified gameplay loop and outstanding Roblox asset DNS errors. Live synchronization is still unverified.

## Initial audit (historical)

| Item | Result | Evidence / impact |
| --- | --- | --- |
| Codex workspace | Available | Read and write access to this Roblox project folder. |
| Existing project | Empty | Only the Git metadata directory was present. |
| Git | Available | `git 2.56.1.windows.2`; repository has no prior commit. |
| Node.js | Available | `node.exe` and npm are on PATH. |
| .NET | Available | `dotnet.exe` is on PATH. |
| Rojo | Not found | `where.exe rojo` returned no executable. |
| Roblox Studio | Installed and running (follow-up check) | Found `C:\Program Files\Roblox\Versions\version-f5b76192db064e09\RobloxStudioBeta.exe`; several Studio processes are running. |
| Studio MCP | Not loaded in this chat | The Roblox Studio plugin is installed, but no Studio tools are exposed in this chat and `codex mcp list` has no `Roblox_Studio` entry. The integration skill says Studio tools load only at chat start. |
| Meshy MCP | Not connected / unavailable | No Meshy tools were exposed. |
| Blender | Not found | No Blender executable was found on PATH or in Program Files. |
| Project synchronization | Not installed | Rojo manifest is prepared; live sync cannot start until Rojo and Studio plugin are installed. |
| Permissions | Workspace writable | Project files can be created here. No Roblox account or publishing access is available. |

## Initial setup checklist (historical)

1. Install Roblox Studio and open a new Baseplate place.
2. Install Rojo and the matching Studio plugin, then serve this project and sync it.
3. Run a one-player Studio playtest for the warning, button, anomaly, and reset loop; inspect Output for errors.
4. Add Studio/MCP access if direct automated Studio integration is needed.
5. Consider Blender or Meshy only when a gameplay asset needs them; the first milestone uses native parts and requires no generated assets.


## Fresh continuation audit · 2026-12-26

- Desktop Commander 0.3.9 is connected to Windows; its allowed directory is restricted to `C:\Users\yeza\Documents\ChatGPT\Roblox`.
- Rojo 7.8.1 is installed at `%LOCALAPPDATA%\Programs\Rojo\rojo.exe`; current project build succeeded.
- Blender 5.3.1 executable exists in the Steam library. At the latest fresh check Blender was not running and TCP 9876 had no listener. Blender MCP bridge is currently unverified/offline.
- Roblox Studio is installed and running after the audit launch. This conversation does not expose Roblox Studio MCP tools, so no direct Studio object/Output inspection has passed here.
- The current working tree has pre-existing modified and untracked files. A ZIP checkpoint was created under `backups\`; no Git reset or clean was run.
- ElevenLabs and Context7 actions are not exposed in the current conversation; do not assume their availability.
- Full details and next task: [production tracker](PRODUCTION_TRACKER.md).


## Continuation audit · 2026-12-26

- Desktop Commander 0.3.9 is online on Windows and its `allowedDirectories` remains restricted to the JUST DON'T project directory.
- The current working-tree backup ZIP is present: `backups/JUST-DONT-worktree-20261226-230749.zip` (943,633 bytes).
- Rojo 7.8.1 successfully rebuilt the current tree to `builds/JUST-DONT-continuation-audit.rbxl` (31,383 bytes; SHA-256 `832B33BC540F7085470018CF24654AEB36D585D3B5B38A2518232E4E8AF8F664`).
- Four Roblox Studio processes are responsive. One process command line references the continuation audit place, but this session has no Studio UI/MCP inspection actions; active document and runtime are unverified.
- Blender 5.3.1 and two blender-mcp processes are running, but the latest port query returned no listener on 9876. Blender integration is not verified.
- Current conversation exposes Desktop Commander only among the local integrations checked; Roblox Studio, Blender MCP, ElevenLabs, and Context7 tools are not directly exposed as callable tools here. Local processes alone do not prove MCP tool availability.
- No source changes, Git reset/clean, publication, paid service, or remote repository operation occurred in this audit.
