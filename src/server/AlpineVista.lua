--!strict
-- The basin is composed for the three windows of Chamber 01, in world space.
local AlpineVista = {}
local v = Vector3.new
local cf = CFrame.new
local rgb = Color3.fromRGB
local sea = -12
local stationX = 48
local cabinX = -35.5
local steel = rgb(38, 63, 72)
local cream = rgb(254, 237, 191)
local orange = rgb(244, 85, 38)
local gold = rgb(255, 183, 41)
local glazing = rgb(31, 84, 100)

local function part(parent: Instance, name: string, frame: CFrame, size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.CFrame = frame
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function drum(parent: Instance, name: string, center: Vector3, width: number, height: number, color: Color3)
	return part(parent, name, cf(center) * CFrame.Angles(0, 0, math.pi / 2), v(height, width, width), color, Enum.PartType.Cylinder)
end

-- A wedge's high end is at local +Z. Place that end at the central ridge.
local function slope(parent: Instance, apex: CFrame, side: number, width: number, height: number,
	depth: number, tint: Color3, snowDepth: number?)
	local frame = apex * cf(side * width / 2, -height / 2, 0) * CFrame.Angles(0, -side * math.pi / 2, 0)
	part(parent, "Facet", frame, v(depth, height, width), tint, Enum.PartType.Wedge)
	if snowDepth then
		-- Project the low point of the snow onto the slope. This gives a
		-- diagonal snowline that follows the rock even on asymmetric peaks.
		local along = v(side * width, -height, 0).Unit
		local tip = v(0, -snowDepth, 0)
		local run = along:Dot(tip)
		local fall = tip - along * run
		local center = tip / 2 + v(0, 0, depth / 2 + 0.08)
		local cap = CFrame.fromMatrix(center, fall.Unit:Cross(along), fall.Unit, along)
		local ice = if side < 0 then rgb(244, 250, 242) else rgb(187, 220, 238)
		part(parent, "Snowfield", apex * cap, v(0.28, fall.Magnitude, run), ice, Enum.PartType.Wedge)
	end
end

local function mountains(model: Model)
	-- Each summit has a bearing in degrees, a distance, an elevation and two independent runs.
	local peaks = {
		{-168, 227, 40, 85, 107}, {-142, 244, 67, 107, 89}, {-119, 224, 39, 90, 73},
		{-96, 240, 73, 80, 106}, {-78, 217, 51, 53, 109}, {-56, 247, 64, 108, 82},
		{-38, 225, 38, 65, 73}, {-22, 237, 51, 68, 90}, {-11, 223, 37, 61, 91},
		{5, 249, 61, 78, 67}, {19, 227, 44, 75, 63}, {36, 246, 69, 95, 85},
		{58, 223, 52, 56, 99}, {80, 242, 72, 90, 88}, {99, 221, 45, 83, 86},
		{121, 240, 63, 96, 98}, {145, 227, 47, 76, 100}, {167, 241, 52, 75, 108},
	}
	local rng = Random.new(2405)
	for i, peak in ipairs(peaks) do
		local bearing = CFrame.Angles(0, math.rad(-peak[1]), 0)
		local top = bearing * cf(0, peak[3], -peak[2])
		local height = peak[3] - sea + 8
		local blue = if i % 2 == 0 then rgb(134, 170, 196) else rgb(104, 144, 173)
		slope(model, top, -1, peak[4], height, 5, blue, height * rng:NextNumber(0.43, 0.64))
		slope(model, top, 1, peak[5], height, 5, blue:Lerp(steel, 0.27), height * rng:NextNumber(0.31, 0.53))

		-- Stagger the nearer crests against the gaps in the snow line.
		for layer = 1, 2 do
			local near = layer == 2
			local y = if near then rng:NextNumber(-4, 9) else rng:NextNumber(8, 26)
			local distance = if near then 133 else 174
			local offset = if near then -21 else 28
			local crest = bearing * cf(offset, y, -distance - rng:NextNumber(-11, 11))
			local color = if near then rgb(65, 126, 124) else rgb(79, 126, 151)
			slope(model, crest, -1, rng:NextNumber(41, 86), y - sea + 9, 6, color)
			slope(model, crest, 1, rng:NextNumber(40, 75), y - sea + 9, 6, color:Lerp(steel, 0.33))
		end
	end
end

local function island(model: Model, x: number, z: number, width: number, trees: {number})
	local center = v(x, sea, z)
	drum(model, "Basalt", center, width, 9, rgb(55, 95, 102))
	drum(model, "Moss", center + v(0, 4.5, 0), width - 1, 1, rgb(114, 161, 94))
	local facing = CFrame.lookAt(center, v(0, sea, 0)) * CFrame.Angles(0, math.pi, 0)
	for i, h in ipairs(trees) do
		if h <= 0 then
			continue -- Reserve the center of the island for the weather station.
		end
		local t = (i - 1) / (#trees - 1)
		local root = facing * cf((t - 0.5) * width * 0.78, 5, if i % 2 == 1 then 1 else -3)
		local pine = if i % 2 == 1 then rgb(34, 94, 84) else rgb(48, 124, 97)
		part(model, "Trunk", root * cf(0, h * 0.12, 0), v(0.7, h * 0.24, 0.7), steel)
		for _, side in ipairs({-1, 1}) do
			slope(model, root * cf(0, h, 0), side, h * 0.22, h * 0.82, 1.5, pine)
			if h >= 14 then
				slope(model, root * cf(0, h * 0.78, 0), side, h * 0.29, h * 0.61, 1.9, pine:Lerp(steel, 0.23))
			end
		end
	end
end

local function observatory(model: Model)
	local function ring(name: string, y: number, width: number, h: number, color: Color3)
		drum(model, name, v(stationX, y, -99), width, h, color).CastShadow = true
	end
	ring("Column", -3, 7, 9, cream)
	ring("Collar", -0.4, 7.3, 1, orange)
	ring("Gallery", 1.4, 17, 1.5, steel)
	ring("InstrumentDeck", 3.9, 14, 3.5, glazing)
	ring("Cornice", 6, 16, 0.9, cream)
	ring("SafetyBand", 6.65, 15.5, 0.5, gold)
	part(model, "Radome", cf(stationX, 6.5, -99), v(11, 11, 11), rgb(242, 247, 235), Enum.PartType.Ball)
	part(model, "Mast", cf(stationX - 6.3, 9, -99), v(0.36, 14, 0.36), steel)
	part(model, "Beacon", cf(stationX - 6.3, 16, -99), v(1, 1, 1), orange, Enum.PartType.Ball).Material = Enum.Material.Neon
	for i = 0, 4 do
		local frame = cf(stationX, 3.9, -99) * CFrame.Angles(0, (i - 2) * 0.73, 0) * cf(0, 0, 7)
		part(model, "Mullion", frame, v(0.36, 3.6, 0.45), cream)
	end
end

local function cableway(model: Model)
	local previous = v(-270, 23, -65)
	for _, knot in ipairs({v(-101, 20, -65), v(cabinX, 15, -65), v(30, 14, -65), v(95, 19, -65), v(270, 23, -65)}) do
		local cable = CFrame.lookAt((previous + knot) / 2, knot)
		part(model, "HaulRope", cable, v(0.22, 0.22, (knot - previous).Magnitude), steel)
		previous = knot
	end
	for _, x in ipairs({-101, 95}) do
		local y = if x < 0 then 20 else 19
		drum(model, "Pylon", v(x, (y - 7) / 2, -65), 1.6, y + 7, cream)
		part(model, "Saddle", cf(x, y, -65), v(5, 1, 2.5), steel)
		part(model, "Marker", cf(x, y + 0.65, -65), v(4, 0.42, 2), orange)
	end
	local cabin = cf(cabinX, 8, -65)
	local function panel(name: string, offset: Vector3, size: Vector3, color: Color3)
		part(model, name, cabin * cf(offset), size, color).CastShadow = true
	end
	panel("Grip", v(0, 7, 0), v(2.7, 0.7, 1), steel)
	panel("Hanger", v(0, 5.3, 0), v(0.56, 3.4, 0.65), steel)
	panel("Canopy", v(0, 3.45, 0), v(9.3, 0.65, 6.7), cream)
	panel("Windows", v(0, 1.45, 0), v(8.5, 3.4, 6), glazing)
	panel("Belt", v(0, -0.3, 0), v(9, 0.55, 6.4), gold)
	panel("Hull", v(0, -1.8, 0), v(8.8, 2.6, 6.3), orange)
	panel("Keel", v(0, -3.3, 0), v(7.4, 0.46, 5.5), steel)
	for _, x in ipairs({-4.2, -1.4, 1.4, 4.2}) do
		panel("Pillar", v(x, 1.5, 0), v(0.28, 3.4, 6.19), orange)
	end
	panel("Roundel", v(0, -1.8, 3.17), v(1.4, 1.4, 0.2), cream)
end

-- Build once during server startup. Destroying the room removes the entire view.
function AlpineVista.Build(room: Instance): Model
	local model = Instance.new("Model")
	model.Name = "AlpineVista"
	mountains(model)
	part(model, "GlacialLake", cf(0, sea - 1, 0), v(590, 2, 590), rgb(45, 166, 181)).Reflectance = 0.08
	local rng = Random.new(301)
	for i = 1, 12 do
		local angle = CFrame.Angles(0, math.rad(i * 30), 0)
		local frame = angle * cf(0, sea + 0.035, -rng:NextNumber(45, 104))
		part(model, "Ripple", frame, v(rng:NextNumber(3, 13), 0.06, 0.65), rgb(132, 220, 214))
	end
	island(model, -101, -65, 31, {10, 16, 8, 12})
	island(model, 95, -65, 26, {12, 9, 15, 7})
	island(model, stationX, -99, 36, {11, 0, 12})
	island(model, -54, -108, 24, {9, 17, 13, 7})
	island(model, -65, 17, 27, {8, 12, 19, 10})
	island(model, 75, 34, 22, {11, 16, 8})
	observatory(model)
	cableway(model)
	model.Parent = room
	return model
end

return AlpineVista
