-- Run in Studio Play on client and server after a transition settles.
local room = workspace.JustDontPrototype
local active = game.ReplicatedStorage.Remotes.ExperimentMessage:GetAttribute("Active")
local function checkColor(c, hex)
	assert((Vector3.new(c.R,c.G,c.B) - Vector3.new(Color3.fromHex(hex).R,Color3.fromHex(hex).G,Color3.fromHex(hex).B)).Magnitude < 0.0001, c:ToHex())
end
local lamps, parts, solids = 0, 0, 0
for _, part in room:GetDescendants() do
	if part:IsA("BasePart") then
		parts += 1
		assert(part.Anchored)
		if part.CanCollide then solids += 1 end
	end
	if part.Name == "CeilingLight" then
		lamps += 1
		local light = part.PointLight
		assert(part.Material == Enum.Material.Neon)
		checkColor(part.Color, active and "ff375b" or "dcebe5")
		checkColor(light.Color, active and "ff2d46" or "c0ede0")
		assert(light.Enabled == (not active or part.Position.X < 0))
		assert(light.Range == 25 and math.abs(light.Brightness - (active and .15 or 1.6)) < .001)
	end
end
assert(lamps == 4)
local button = room.SuspiciousButton
checkColor(button.Color, active and "ffd647" or "d63630")
assert(button.Material == (active and Enum.Material.Neon or Enum.Material.SmoothPlastic))
assert(button.PressAnyway.Enabled and room.ResetConsole.ResetExperiment.Enabled)
local p = game.Players.LocalPlayer
local result = {active=active, parts=parts, solids=solids, reset=room.ResetConsole.Color:ToHex(), material=room.ResetConsole.Material.Name}
if p then
	local gui = p.PlayerGui.JustDontHud
	local banner = gui.StatusBanner
	assert(gui.Enabled and banner.TextFits and p.Character.Humanoid.Health > 0)
	result.hud, result.events = banner.Text, gui:GetAttribute("Events")
	local sound = game.SoundService.JustDontAudio
	assert(sound.Duct.Frequency == (active and 168 or 290))
	assert(math.abs(sound.AudioTremolo.Depth - (active and .55 or 0)) < .001)
	assert(room.Recovery.RecoveryGuide.Enabled == active)
	assert(button.IonSource.Static.Enabled == (active and game.Lighting.Porcelain.Enabled))
	assert(math.abs(game.Lighting.ClockTime - (active and 18.55 or 15.2)) < .001)
	local strips = 0
	for _, part in room.Observatory:GetChildren() do
		if part.Name == "EmergencyStrip" then
			strips += 1
			checkColor(part.Color, active and "ff3d4c" or "80ffde")
		end
	end
	assert(strips == 13)
end
return game.HttpService:JSONEncode(result)
