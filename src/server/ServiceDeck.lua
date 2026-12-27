-- A server-wide route unlocks once. Later resets must never trap visitors outside.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local ServiceDeck = {}
local V, rgb = Vector3.new, Color3.fromRGB
local steel, enamel, glow = Enum.Material.Metal, Enum.Material.SmoothPlastic, Enum.Material.Neon
local ink, teal, gold = rgb(19,44,54), rgb(22,114,119), rgb(255,184,41)
local mint, ivory = rgb(128,255,222), rgb(237,233,215)

function ServiceDeck.Build(room, spawn)
	local deck = Instance.new("Model")
	deck.Name = "SouthDeck"
	deck.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local function beam(name, size, x, y, z, color, material, solid)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Position = name, size, V(x, y - 3.5, z)
		p.Color, p.Material = color, material
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery = solid == true, false, solid == true
		p.CastShadow = p.CanCollide
		p.Parent = deck
		return p
	end
	local function readout(panel, words, color)
		local gui = Instance.new("SurfaceGui")
		gui.Face, gui.LightInfluence, gui.MaxDistance = Enum.NormalId.Front, 0, 100
		gui.Parent = panel
		local t = Instance.new("TextLabel")
		t.Position, t.Size = UDim2.fromScale(.05,.05), UDim2.fromScale(.9,.9)
		t.Text, t.TextColor3, t.Font = words, color, Enum.Font.GothamBlack
		t.TextScaled, t.BackgroundTransparency, t.Parent = true, 1, gui
		return t
	end

	beam("Catwalk", V(14,1,42), 0,-.5,47, teal, Enum.Material.DiamondPlate, true)
	beam("Lane", V(5,.05,40), 0,0,46, ink, steel)
	for _, side in {-1,1} do
		beam("Edge", V(.28,.06,42), side*5.9,0,47, gold, enamel)
		beam("Rail", V(.32,.32,42), side*6.7,3.4,47, gold, steel, true)
		beam("Guard", V(.18,.18,42), side*6.7,1.75,47, ivory, steel)
		for z=27,67,5 do
			beam("Post", V(.5,4,.5), side*6.7,1.7,z, ink, steel, true)
			beam("Cap", V(.54,.17,.54), side*6.7,3.78,z, mint, glow)
			beam("Dash", V(.18,.08,2), side*2.2,0,z, ivory, enamel)
		end
		for z=32,62,15 do
			beam("Pile", V(1.35,10,1.35), side*5,-5,z, ink, steel)
			beam("Collar", V(1.55,.85,1.55), side*5,-3,z, gold, enamel)
		end
	end
	beam("EndRail", V(13.4,.32,.32), 0,3.4,67, gold, steel, true)
	beam("Cabinet", V(6,4,2), 0,2,64, ivory, steel, true)
	for _, side in {-1,1} do
		beam("Support", V(.65,4,1), side*2.5,5.5,64, ink, steel, true)
		beam("Indicator", V(.3,1.8,.15), side*2.5,5.3,63.45, mint, glow)
	end
	beam("Display", V(9,4,1.5), 0,8.5,64, ivory, steel, true)
	local panel = beam("Receiver", V(8.6,3.6,.25), 0,8.5,63.15, ink, enamel)
	local label = readout(panel, "RELAY  03\nNO SIGNAL", gold)
	local beacon = beam("Signal", V(1.3,1.3,1.3), 0,11.15,64, gold, glow)
	beacon.Shape = Enum.PartType.Ball
	local key = beam("RelayKey", V(3,.65,.7), 0,1.8,62.6, gold, enamel)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText = "Relay 03", "Restore signal"
	prompt.HoldDuration, prompt.MaxActivationDistance = .45, 9
	prompt.Enabled, prompt.Parent = false, key
	-- A fast fall can cross a thin touch sensor between physics updates.
	local function recoverFalls()
		while deck.Parent and room.Parent do
			for _, player in Players:GetPlayers() do
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if not root then continue end
				local pos = root.Position
				if pos.Y < -9 and math.abs(pos.X) < 45 and pos.Z > 20 and pos.Z < 110 then
					character:PivotTo(spawn.CFrame + V(0,4,0))
					root.AssemblyLinearVelocity = Vector3.zero
				end
			end
			task.wait(.2)
		end
	end
	deck:SetAttribute("Online", false)
	room:SetAttribute("SouthOpen", false)
	deck.Parent = workspace
	prompt.Triggered:Connect(function(player)
		local c = player.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if not prompt.Enabled or not room:GetAttribute("SouthOpen") or not root or not h
			or h.Health <= 0 or (root.Position - key.Position).Magnitude > prompt.MaxActivationDistance + 1 then
			return
		end
		prompt.Enabled = false
		deck:SetAttribute("Online", true)
		key.Color, beacon.Color, label.TextColor3 = mint, mint, mint
		label.Text = "SIGNAL FOUND\nSOURCE: BELOW THE LAKE"
	end)

	return function()
		if room:GetAttribute("SouthOpen") then return end
		room:SetAttribute("SouthOpen", true)
		task.spawn(recoverFalls)
		local slide = TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		for _, p in room.Observatory:GetChildren() do
			if p.Name == "PressureSeal" or p.Name == "DoorGrip" then
				TweenService:Create(p, slide, {Position = p.Position + V(math.sign(p.Position.X)*7.2,0,0)}):Play()
			end
		end
		local sign = room.DoorWarning
		sign.Color = mint
		sign.WarningLabel.TextLabel.Text = "SOUTH DECK  /  03"
		TweenService:Create(sign, slide, {Position = sign.Position + V(0,7.8,0)}):Play()
		prompt.Enabled = true
	end
end

return ServiceDeck
