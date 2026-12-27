# Architecture

## Observatory 01

WorldBuilder assembles Facility, ControlArt and AlpineVista before parenting the atomic model. Main temporarily focuses streaming on the spawn while the character loads. Future districts should be separate streaming units. ExperimentService captures fixture and button properties, checks distance and health and owns the shared Active attribute. The client reads that attribute for current conditions and uses the event for one-shot cues. TitleMenu owns camera and input until entry. Presentation controls grade, 13 strips, particles and terminal outline. Audio owns the local mix. Options last for one play session.

The project maps source through Rojo. `ReplicatedStorage/Shared/Config` contains immutable shared configuration. `ServerScriptService/Server` builds the chamber and owns all experiment state. `ReplicatedStorage/Remotes/ExperimentMessage` carries presentation messages only; clients cannot request rewards or mutate world state. `StarterPlayerScripts/Hud.client.lua` renders those messages.

The server creates a single bounded room, handles ProximityPrompt events, applies a cooldown, and owns reset behavior. The next systems should preserve this boundary: clients present input and state; the server validates state-changing requests.
