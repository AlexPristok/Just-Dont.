# Environment report

## Audit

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

## Prioritized setup checklist

1. Install Roblox Studio and open a new Baseplate place.
2. Install Rojo and the matching Studio plugin, then serve this project and sync it.
3. Run a one-player Studio playtest for the warning, button, anomaly, and reset loop; inspect Output for errors.
4. Add Studio/MCP access if direct automated Studio integration is needed.
5. Consider Blender or Meshy only when a gameplay asset needs them; the first milestone uses native parts and requires no generated assets.

## Current blocker

The local source project is ready and Studio is installed, but it cannot be controlled from this chat because the Studio MCP tools did not load. No claim of Studio execution or runtime verification is made. Open a new Codex chat after the Roblox Studio connection is active and continue this project there.
