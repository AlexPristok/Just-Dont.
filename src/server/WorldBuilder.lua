local Workspace = game:GetService("Workspace")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local Facility = require(script.Parent.Facility)
local ControlArt = require(script.Parent.ControlArt)
local AlpineVista = require(script.Parent.AlpineVista)
local ServiceDeck = require(script.Parent.ServiceDeck)
local WorldBuilder = {}

local function makePart(parent, name, size, position, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

function WorldBuilder.Build()
	local existing = Workspace:FindFirstChild("JustDontPrototype")
	if existing then
		existing:Destroy()
	end

	local room = Instance.new("Model")
	room.Name = "JustDontPrototype"
	room.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local origin = Config.RoomOrigin
	local height = Config.RoomSize.Y
	Facility.Build(room, origin, Config.RoomSize)

	local button = makePart(room, "SuspiciousButton", Vector3.new(4, 1, 4), origin + Vector3.new(0, -height / 2 + 1, -8), Color3.fromRGB(214, 54, 48), Enum.Material.Neon)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PressAnyway"
	prompt.ActionText = "Press anyway"
	prompt.ObjectText = "Definitely Do Not Press"
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = button
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "FacilitySpawn"
	spawn.Size = Vector3.new(6, 0.2, 6)
	spawn.Position = origin + Vector3.new(0, -height / 2 + 0.6, 12)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Transparency = 1
	spawn.Parent = room

	local lights = {}
	for _, offset in ipairs({ Vector3.new(-15, height / 2 - 1, -15), Vector3.new(15, height / 2 - 1, -15), Vector3.new(-15, height / 2 - 1, 15), Vector3.new(15, height / 2 - 1, 15) }) do
		local fixture = makePart(room, "CeilingLight", Vector3.new(5, 0.18, 2.4), origin + offset, Color3.fromRGB(220, 235, 229), Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Brightness = 1.6
		light.Range = 25
		light.Color = Color3.fromRGB(192, 237, 224)
		light.Parent = fixture
		table.insert(lights, fixture)
	end

	local reset = makePart(room, "ResetConsole", Vector3.new(5, 3, 2), origin + Vector3.new(18, -height / 2 + 2, 10), Color3.fromRGB(55, 127, 112), Enum.Material.Metal)
	local resetPrompt = Instance.new("ProximityPrompt")
	resetPrompt.Name = "ResetExperiment"
	resetPrompt.ActionText = "Reset experiment"
	resetPrompt.ObjectText = "Facility Console"
	resetPrompt.HoldDuration = 0.5
	resetPrompt.MaxActivationDistance = 12
	resetPrompt.RequiresLineOfSight = false
	resetPrompt.Parent = reset
	ControlArt.Build(room, button, reset)
	AlpineVista.Build(room)

	-- Replicate the finished chamber in one piece, with its prompts intact.
	room.Parent = Workspace
	local openDeck = ServiceDeck.Build(room, spawn)

	return {
		Model = room,
		Spawn = spawn,
		OpenDeck = openDeck,
		ButtonPrompt = prompt,
		ResetPrompt = resetPrompt,
		Lights = lights,
		Button = button,
	}
end

return WorldBuilder
