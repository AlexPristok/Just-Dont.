-- Local to this client. The server owns the four lamps and the button state.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Audio = require(script.Parent:WaitForChild("Audio"))
local Presentation = {}
local rgb = Color3.fromRGB
local active, detailed, motion = false, true, true
local grade, bloom, haze, spark, guide
local strips = {}

local function transition(object, values)
	local tween = TweenService:Create(object, TweenInfo.new(if motion then .42 else 0, Enum.EasingStyle.Sine), values)
	tween.Completed:Once(function(state)
		-- Part colors are quantized. A tween can finish one channel step short.
		if state == Enum.PlaybackState.Completed and values.Color then
			object.Color = values.Color
		end
	end)
	tween:Play()
end

local function apply()
	Audio.SetActive(active)
	bloom.Enabled = detailed
	Lighting.GlobalShadows = detailed
	transition(grade, {
		TintColor = if active then rgb(255,185,206) else rgb(255,249,237),
		Contrast = if active then .07 else .04,
		Saturation = if active then .03 else .06,
		Brightness = if active then -.018 else .01,
	})
	transition(Lighting, {
		ClockTime = if active then 18.55 else 15.2,
		Ambient = if active then rgb(154,98,148) else rgb(127,146,159),
		OutdoorAmbient = if active then rgb(169,117,164) else rgb(169,184,203),
		ExposureCompensation = if active then -.06 else -.15,
	})
	transition(haze, {
		Color = if active then rgb(252,113,155) else rgb(202,231,247),
		Density = if active then .29 else .22,
	})
	for _,strip in strips do
		transition(strip, {Color = if active then rgb(255,61,76) else rgb(128,255,222)})
	end
	if spark then
		spark.Enabled = active and detailed and motion
		if not spark.Enabled then spark:Clear() end
	end
	if guide then guide.Enabled = active end
end

function Presentation.Start(room, isActive)
	active = isActive
	Audio.Start()
	grade = Instance.new("ColorCorrectionEffect")
	grade.Name, grade.Parent = "ChamberGrade", Lighting
	bloom = Instance.new("BloomEffect")
	bloom.Name, bloom.Intensity, bloom.Size, bloom.Threshold = "Porcelain", .19, 18, 1.25
	bloom.Parent = Lighting
	haze = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	haze.Haze, haze.Glare, haze.Offset, haze.Decay = .8, .07, .15, rgb(114,142,173)
	haze.Parent = Lighting
	for _,item in room.Observatory:GetChildren() do
		if item.Name == "EmergencyStrip" then table.insert(strips, item) end
	end
	local source=Instance.new("Attachment")
	-- The cap is a cylinder whose local X axis points up.
	source.Name, source.Position, source.Parent = "IonSource", Vector3.new(.34,0,0), room.SuspiciousButton
	spark = Instance.new("ParticleEmitter")
	spark.Name, spark.Texture = "Static", "rbxasset://textures/particles/sparkles_main.dds"
	spark.Color = ColorSequence.new(rgb(255,220,69),rgb(255,49,87))
	spark.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0,.18), NumberSequenceKeypoint.new(.62,.25), NumberSequenceKeypoint.new(1,1)
	})
	spark.Size = NumberSequence.new(.45,.04)
	spark.Acceleration = Vector3.new(0,3,0)
	spark.EmissionDirection = Enum.NormalId.Right
	spark.SpreadAngle, spark.Speed = Vector2.new(55,55), NumberRange.new(2,5)
	spark.Lifetime, spark.Rate, spark.LightEmission = NumberRange.new(.6,1.4), 12, 1
	spark.Parent = source
	guide = Instance.new("Highlight")
	guide.Name = "RecoveryGuide"
	guide.Adornee, guide.FillTransparency, guide.OutlineColor = room.Recovery, .94, rgb(102,255,213)
	guide.FillColor = guide.OutlineColor
	guide.Parent = room.Recovery
	apply()
end

function Presentation.SetActive(value)
	if active == value then return end
	active = value
	apply()
	if active and spark.Enabled then spark:Emit(18) end
end

function Presentation.SetDetail(value)
	detailed = value
	apply()
end

function Presentation.SetMotion(value)
	motion = value
	apply()
end

return Presentation
