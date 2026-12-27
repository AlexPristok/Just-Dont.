local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local ExperimentService = {}

function ExperimentService.Start(world)
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExperimentMessage")
	local lastTrigger = -math.huge
	local active = false
	remote:SetAttribute("Active", false)
	local button = world.Button
	local buttonColor, buttonMaterial = button.Color, button.Material
	local lamps = {}
	for index, fixture in ipairs(world.Lights) do
		local pointLight = fixture:FindFirstChildOfClass("PointLight")
		local lamp = {
			fixture = fixture,
			color = fixture.Color,
			material = fixture.Material,
			pointLight = pointLight,
		}
		if pointLight then
			lamp.tint = pointLight.Color
			lamp.enabled = pointLight.Enabled
			lamp.brightness = pointLight.Brightness
		end
		lamps[index] = lamp
	end

	local function reset()
		active = false
		for _, lamp in ipairs(lamps) do
			lamp.fixture.Color = lamp.color
			lamp.fixture.Material = lamp.material
			local pointLight = lamp.pointLight
			if pointLight then
				pointLight.Color = lamp.tint
				pointLight.Enabled = lamp.enabled
				pointLight.Brightness = lamp.brightness
			end
		end
		button.Color = buttonColor
		button.Material = buttonMaterial
		remote:SetAttribute("Active", false)
		world.OpenDeck()
		remote:FireAllClients("reset", "Experiment reset. The button is still a bad idea.")
	end

	local function inReach(player, prompt)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		return root and humanoid and humanoid.Health > 0 and prompt.Enabled
			and (root.Position - prompt.Parent.Position).Magnitude <= prompt.MaxActivationDistance + 1
	end

	world.ButtonPrompt.Triggered:Connect(function(player)
		local now = os.clock()
		if active or now - lastTrigger < Config.TriggerCooldown or not inReach(player, world.ButtonPrompt) then
			return
		end
		lastTrigger = now
		active = true
		button.Color = Color3.fromRGB(255, 214, 71)
		button.Material = Enum.Material.Neon
		for index, lamp in ipairs(lamps) do
			lamp.fixture.Color = Color3.fromRGB(255, 55, 91)
			local pointLight = lamp.pointLight
			if pointLight then
				pointLight.Color = Color3.fromRGB(255, 45, 70)
				pointLight.Brightness = 0.15
				pointLight.Enabled = index % 2 == 1
			end
		end
		remote:SetAttribute("Active", true)
		remote:FireAllClients("anomaly", player.DisplayName .. " pressed it. The room disagrees with reality.")
	end)

	world.ResetPrompt.Triggered:Connect(function(player)
		if active and inReach(player, world.ResetPrompt) then
			reset()
		end
	end)
end

return ExperimentService
