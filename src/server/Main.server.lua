local Players = game:GetService("Players")
local WorldBuilder = require(script.Parent:WaitForChild("WorldBuilder"))
local ExperimentService = require(script.Parent:WaitForChild("ExperimentService"))

local world = WorldBuilder.Build()
ExperimentService.Start(world)

-- Stream the menu's real scenery even if loading the avatar takes a long time.
local function focusOnArrival(player)
	if player.Character or not workspace.StreamingEnabled then
		return
	end
	player.ReplicationFocus = world.Spawn
	player.CharacterAdded:Once(function()
		if player.ReplicationFocus == world.Spawn then
			player.ReplicationFocus = nil
		end
	end)
end

Players.PlayerAdded:Connect(focusOnArrival)
for _, player in Players:GetPlayers() do
	focusOnArrival(player)
end

print("JUST DON'T. prototype ready: warning, suspicious button, anomaly, reset.")
