local Workspace = game:GetService("Workspace")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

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

local function addSign(parent, name, text, position, size, face)
	local sign = makePart(parent, name, size, position, Color3.fromRGB(235, 232, 218), Enum.Material.SmoothPlastic)
	sign.CanCollide = false
	local gui = Instance.new("SurfaceGui")
	gui.Name = "WarningLabel"
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 45
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(25, 25, 25)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
	return sign
end

function WorldBuilder.Build()
	local existing = Workspace:FindFirstChild("JustDontPrototype")
	if existing then
		existing:Destroy()
	end

	local room = Instance.new("Model")
	room.Name = "JustDontPrototype"
	room.Parent = Workspace
	local origin = Config.RoomOrigin
	local width, height, depth = Config.RoomSize.X, Config.RoomSize.Y, Config.RoomSize.Z
	local wall = Color3.fromRGB(95, 111, 119)
	local floor = makePart(room, "FacilityFloor", Vector3.new(width, 1, depth), origin, Color3.fromRGB(61, 68, 72), Enum.Material.Concrete)
	floor.Position = origin + Vector3.new(0, -height / 2, 0)
	makePart(room, "NorthWall", Vector3.new(width, height, 1), origin + Vector3.new(0, 0, -depth / 2), wall, Enum.Material.Metal)
	makePart(room, "SouthWall", Vector3.new(width, height, 1), origin + Vector3.new(0, 0, depth / 2), wall, Enum.Material.Metal)
	makePart(room, "WestWall", Vector3.new(1, height, depth), origin + Vector3.new(-width / 2, 0, 0), wall, Enum.Material.Metal)
	makePart(room, "EastWall", Vector3.new(1, height, depth), origin + Vector3.new(width / 2, 0, 0), wall, Enum.Material.Metal)
	local ceiling = makePart(room, "Ceiling", Vector3.new(width, 1, depth), origin + Vector3.new(0, height / 2, 0), Color3.fromRGB(139, 148, 148), Enum.Material.Metal)
	ceiling.Transparency = 0.12

	local button = makePart(room, "SuspiciousButton", Vector3.new(4, 1, 4), origin + Vector3.new(0, -height / 2 + 1, -8), Color3.fromRGB(214, 54, 48), Enum.Material.Neon)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PressAnyway"
	prompt.ActionText = "Press anyway"
	prompt.ObjectText = "Definitely Do Not Press"
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = button
	addSign(room, "ButtonWarning", "DO NOT PRESS", origin + Vector3.new(0, 5, -12), Vector3.new(12, 5, 0.35), Enum.NormalId.Back)
	addSign(room, "DoorWarning", "DO NOT ENTER", origin + Vector3.new(0, 5, depth / 2 - 0.7), Vector3.new(14, 5, 0.35))

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "FacilitySpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = origin + Vector3.new(0, -height / 2 + 1, 12)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Color3.fromRGB(91, 176, 155)
	spawn.Parent = room

	local lights = {}
	for _, offset in ipairs({ Vector3.new(-15, height / 2 - 1, -15), Vector3.new(15, height / 2 - 1, -15), Vector3.new(-15, height / 2 - 1, 15), Vector3.new(15, height / 2 - 1, 15) }) do
		local fixture = makePart(room, "CeilingLight", Vector3.new(5, 0.35, 5), origin + offset, Color3.fromRGB(220, 235, 229), Enum.Material.Neon)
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

	return {
		Model = room,
		ButtonPrompt = prompt,
		ResetPrompt = resetPrompt,
		Lights = lights,
		Button = button,
	}
end

return WorldBuilder
