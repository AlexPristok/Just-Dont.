--!strict
-- Client-local mix. State snapshots change the air without replaying the press.
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Audio = {}
local enabled = true
local active = false
local lastHover = -math.huge

local function connect(source: Instance, target: Instance)
	local wire = Instance.new("Wire")
	wire.SourceInstance = source
	wire.TargetInstance = target
	wire.Parent = source
end

local function build(folder: Folder)
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	local mix = Instance.new("AudioFader")
	mix.Name = "ChamberMix"
	mix.Volume = 0
	mix.Parent = folder
	connect(mix, output)

	local function lowpass(name: string, frequency: number, q: number, target: Instance)
		local filter = Instance.new("AudioFilter")
		filter.Name = name
		filter.FilterType = Enum.AudioFilterType.Lowpass12dB
		filter.Frequency = frequency
		filter.Q = q
		filter.Parent = folder
		connect(filter, target)
		return filter
	end

	local function voice(name: string, file: string, target: Instance)
		local player = Instance.new("AudioPlayer")
		player.Name = name
		player.Asset = "rbxasset://sounds/" .. file
		player.Parent = folder
		connect(player, target)
		return player
	end

	local pulse = Instance.new("AudioTremolo")
	pulse.Frequency = 1.65
	pulse.Depth = 0
	pulse.Parent = folder
	connect(pulse, mix)
	local duct = lowpass("Duct", 290, 1.4, pulse)
	local air = voice("Ventilation", "action_falling.ogg", duct)
	air.Volume = 0.7
	air.PlaybackSpeed = 0.64
	air.Looping = true

	local body = lowpass("Pressure", 420, 1.1, mix)
	return {
		mix = mix,
		pulse = pulse,
		duct = duct,
		air = air,
		body = body,
		rumble = voice("PressureDrop", "impact_explosion_03.mp3", body),
		latch = voice("Relay", "action_jump_land.mp3", mix),
		tick = voice("Contact", "volume_slider.ogg", mix),
		release = voice("Release", "action_get_up.mp3", mix),
	}
end

type Graph = typeof(build(Instance.new("Folder")))
local graph: Graph? = nil

local function transition(g: Graph)
	-- A newer tween on the same property interrupts an unfinished transition.
	local fade = TweenInfo.new(if active then 0.62 else 0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(g.air, fade, {
		PlaybackSpeed = if active then 0.38 else 0.64,
		Volume = if active then 1.35 else 0.7,
	}):Play()
	TweenService:Create(g.duct, fade, { Frequency = if active then 168 else 290, Q = if active then 5 else 1.4 }):Play()
	TweenService:Create(g.pulse, fade, { Depth = if active then 0.55 else 0 }):Play()
end

local function updateEnabled(g: Graph)
	if enabled then
		g.air:Play()
		TweenService:Create(g.mix, TweenInfo.new(0.15), { Volume = 1 }):Play()
	else
		-- Stop even short tails so re-enabling cannot replay a past event.
		for _, player in { g.air, g.rumble, g.latch, g.tick, g.release } do
			player:Stop()
		end
		TweenService:Create(g.mix, TweenInfo.new(0), { Volume = 0 }):Play()
	end
end

function Audio.Start()
	if graph then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "JustDontAudio"
	local ok, problem = pcall(function()
		local g = build(folder)
		folder.Parent = SoundService
		transition(g)
		updateEnabled(g)
		graph = g
	end)
	if not ok then
		-- Audio is optional. An unsupported engine must not block menu or HUD startup.
		warn("Could not initialize chamber audio", problem)
		folder:Destroy()
	end
end

function Audio.SetEnabled(value: boolean)
	if enabled ~= value then
		enabled = value
		local g = graph
		if g then
			updateEnabled(g)
		end
	end
end

function Audio.SetActive(value: boolean)
	if active ~= value then
		active = value
		local g = graph
		if g then
			transition(g)
		end
	end
end

local function strike(player: AudioPlayer, speed: number, gain: number)
	if player.IsReady then
		player.TimePosition = 0
		player.PlaybackSpeed = speed
		player.Volume = gain
		player:Play()
	end
end

function Audio.Play(cue: string)
	local g = graph
	if not g or not enabled then
		return
	end

	if cue == "hover" then
		local now = os.clock()
		if now - lastHover >= 0.09 then
			lastHover = now
			strike(g.tick, 2.8, 0.13)
		end
	elseif cue == "click" then
		lastHover = os.clock()
		strike(g.tick, 1.85, 0.24)
		strike(g.latch, 2.15, 0.85)
	elseif cue == "anomaly" then
		g.release:Stop()
		strike(g.latch, 0.66, 1.55)
		strike(g.rumble, 1.48, 0.18)
		g.body.Frequency = 420
		TweenService:Create(g.body, TweenInfo.new(1.1), { Frequency = 95 }):Play()
	elseif cue == "reset" then
		g.rumble:Stop()
		strike(g.release, 1.05, 1.1)
		strike(g.tick, 1.25, 0.26)
		TweenService:Create(g.release, TweenInfo.new(0.28), { PlaybackSpeed = 2.4 }):Play()
	end
end

return table.freeze(Audio)
