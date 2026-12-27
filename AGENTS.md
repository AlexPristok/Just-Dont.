# JUST DON'T.

## Model and reasoning controls

At session start, match this chat's ID in Codex list_threads and report model and reasoningEffort when available. The observed session used gpt-6.3-astra with xhigh despite a low user default. Recheck each session.

The inspected MCP tools expose no setter for the running turn's model or effort. set_thread_speed changes next-turn speed only. CLI --model and --profile apply to CLI launches. Scheduled task settings apply to those tasks. Never change user defaults to steer a running turn.

Classify substantial work before starting and reassess when scope changes. Prefer low for documentation and simple edits, medium for routine Luau, high for planning, architecture, gameplay and multiplayer, xhigh for complex debugging and integration, and max or ultra only for critical failures or release validation that justify the cost. Scale testing, optimization and asset work to risk.

When delegation is authorized and useful, check list_agent_models and select supported model and reasoning_effort values at spawn_agent creation. Prefer the strongest suitable coding model for complex work and faster models for isolated routine work. Child settings do not change the parent. Verify changes where observable. Keep current settings when switching is unavailable.

## Milestone 1

Build default.project.json with Rojo and open the local rbxl in Studio. Verify spawn, HUD, button, anomaly, reset and Output. Check both fixture and PointLight colors. Track multiplayer separately. Do not publish without explicit permission.
