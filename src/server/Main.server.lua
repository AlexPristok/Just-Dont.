local WorldBuilder = require(script.Parent:WaitForChild("WorldBuilder"))
local ExperimentService = require(script.Parent:WaitForChild("ExperimentService"))

local world = WorldBuilder.Build()
ExperimentService.Start(world)
print("JUST DON'T. prototype ready: warning, suspicious button, anomaly, reset.")
