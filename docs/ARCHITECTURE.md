# Architecture

The project maps source through Rojo. `ReplicatedStorage/Shared/Config` contains immutable shared configuration. `ServerScriptService/Server` builds the chamber and owns all experiment state. `ReplicatedStorage/Remotes/ExperimentMessage` carries presentation messages only; clients cannot request rewards or mutate world state. `StarterPlayerScripts/Hud.client.lua` renders those messages.

The server creates a single bounded room, handles ProximityPrompt events, applies a cooldown, and owns reset behavior. The next systems should preserve this boundary: clients present input and state; the server validates state-changing requests.
