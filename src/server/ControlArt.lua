local layout = require(script.Parent:WaitForChild("ControlParts"))
local ControlArt = {}

local function display(part: Part, illuminated: boolean): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Marking"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 100
	gui.MaxDistance = if illuminated then 92 else 30
	gui.LightInfluence = if illuminated then 0 else 0.55
	gui.Brightness = if illuminated then 1.65 else 1
	gui.Parent = part
	return gui
end

local function printLine(gui: SurfaceGui, text: string, color: Color3, scale: Vector2, y: number, font: Enum.Font)
	local label = Instance.new("TextLabel")
	label.Name = "Legend"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(scale.X, scale.Y)
	label.BackgroundTransparency = 1
	label.TextColor3 = color
	label.Text = text
	label.Font = font
	label.TextScaled = true
	label.Parent = gui
end

local function assemble(room: Model, name: string, origin: CFrame, rows, control: Part)
	local shell = Instance.new("Model")
	shell.Name = name
	for _, row in ipairs(rows) do
		local partName, finish, cylinder, solid, size, offset = table.unpack(row)
		local color, material = table.unpack(layout.Palette[finish])
		-- Reuse the two gameplay objects in place, including their prompt descendants.
		local part = if partName == control.Name then control else Instance.new("Part")
		part.Name = partName
		part.Anchored = true
		part.Shape = if cylinder then Enum.PartType.Cylinder else Enum.PartType.Block
		part.Size = size
		part.CFrame = origin * offset
		part.Color = color
		part.Material = material
		part.CanCollide = solid
		part.CanQuery = solid
		part.CanTouch = false
		part.CastShadow = solid
		if partName == "Serial" then
			local plaque = display(part, false)
			printLine(plaque, "CW-01", layout.Palette.Cream[1], Vector2.new(0.78, 0.62), 0.5, Enum.Font.Code)
		elseif partName == "Screen" then
			local screen = display(part, true)
			printLine(screen, "CW-02  /  RECOVERY", layout.Palette.Cream[1], Vector2.new(0.75, 0.16), 0.18, Enum.Font.Code)
			printLine(screen, "RESET", layout.Palette.Mint[1], Vector2.new(0.9, 0.68), 0.59, Enum.Font.GothamBlack)
		end
		if part ~= control then
			part.Parent = shell
		end
	end
	shell.Parent = room
end

-- Build once after both prompts have been parented, before capturing the initial state.
function ControlArt.Build(room: Model, button: Part, reset: Part)
	local terminal = CFrame.new(18, -3.5, 10) * CFrame.Angles(0, math.rad(-122), 0)
	assemble(room, "Interlock", CFrame.new(0, -3.5, -8), layout.Interlock, button)
	assemble(room, "Recovery", terminal, layout.Recovery, reset)
end

return ControlArt
