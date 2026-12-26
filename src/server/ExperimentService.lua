local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local ExperimentService = {}

function ExperimentService.Start(world)
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExperimentMessage")
	local lastTrigger = -math.huge
	local active = false
	local originalColors = {}
	for _, light in ipairs(world.Lights) do
		originalColors[light] = light.Color
	end

	local function reset()
		active = false
		for _, light in ipairs(world.Lights) do
			light.Color = originalColors[light]
			local pointLight = light:FindFirstChildOfClass("PointLight")
			if pointLight then
				pointLight.Enabled = true
				pointLight.Brightness = 1.6
			end
		end
		world.Button.Color = Color3.fromRGB(214, 54, 48)
		world.Button.Material = Enum.Material.Neon
		remote:FireAllClients("reset", "Experiment reset. The button is still a bad idea.")
	end

	world.ButtonPrompt.Triggered:Connect(function(player)
		local now = os.clock()
		if active or now - lastTrigger < Config.TriggerCooldown then
			return
		end
		lastTrigger = now
		active = true
		world.Button.Color = Color3.fromRGB(255, 214, 71)
		world.Button.Material = Enum.Material.Neon
		for index, light in ipairs(world.Lights) do
			light.Color = Color3.fromRGB(255, 55, 91)
			local pointLight = light:FindFirstChildOfClass("PointLight")
			if pointLight then
				pointLight.Color = Color3.fromRGB(255, 45, 70)
				pointLight.Brightness = 0.15
				pointLight.Enabled = index % 2 == 1
			end
		end
		remote:FireAllClients("anomaly", player.DisplayName .. " pressed it. The room disagrees with reality.")
	end)

	world.ResetPrompt.Triggered:Connect(function()
		if active then
			reset()
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		if active then
			remote:FireClient(player, "anomaly", "The experiment is already active. Find the reset console.")
		end
	end)
end

return ExperimentService
