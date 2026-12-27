local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Audio = require(script.Parent:WaitForChild("Audio"))
local Presentation = require(script.Parent:WaitForChild("Presentation"))
local TitleMenu = require(script.Parent:WaitForChild("TitleMenu"))

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExperimentMessage")
local gui = Instance.new("ScreenGui")
gui.Name = "JustDontHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local banner = Instance.new("TextLabel")
banner.Name = "StatusBanner"
banner.AnchorPoint = Vector2.new(0.5, 1)
banner.Position = UDim2.new(0.5, 0, 1, -16)
banner.Size = UDim2.new(0.54, 0, 0, 42)
local bounds = Instance.new("UISizeConstraint")
bounds.MaxSize = Vector2.new(480, 42)
bounds.Parent = banner
local limit = Instance.new("UITextSizeConstraint")
limit.MaxTextSize = 18
limit.Parent = banner
banner.TextColor3 = Color3.fromRGB(245, 243, 231)
banner.TextScaled = true
banner.Font = Enum.Font.GothamBlack
banner.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 5)
corner.Parent = banner

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = banner

local function showReady()
	banner.Text = "JUST DON'T.   YOU WERE WARNED."
	banner.BackgroundColor3 = Color3.fromRGB(9, 28, 34)
	banner.TextTransparency = 0
	banner.BackgroundTransparency = 0.12
end

banner.Text = "CAUTION WORKS    /    LOADING LAB..."
banner.BackgroundColor3 = Color3.fromRGB(9, 28, 34)
local room = workspace:WaitForChild("JustDontPrototype", 12)
if not room then
	banner.Text = "WAITING FOR THE LAB TO CONNECT..."
	warn("Observatory has not streamed in after 12 seconds")
	repeat
		room = workspace:WaitForChild("JustDontPrototype", 10)
	until room
end
local function active()
	return remote:GetAttribute("Active") == true
end

local function guidance()
	banner.Text = "ANOMALY   /   Find the glowing RESET console."
	banner.BackgroundColor3 = Color3.fromRGB(116, 37, 50)
	banner.TextTransparency = 0
	banner.BackgroundTransparency = 0.08
end

Presentation.Start(room, active())
remote:GetAttributeChangedSignal("Active"):Connect(function()
	Presentation.SetActive(active())
end)
local fade = TweenService:Create(banner, TweenInfo.new(0.4), { TextTransparency = 0.15, BackgroundTransparency = 0.25 })
local messageId = 0
remote.OnClientEvent:Connect(function(kind, message)
	Audio.Play(kind)
	messageId += 1
	local currentId = messageId
	fade:Cancel()
	banner.Text = message
	banner.BackgroundColor3 = if kind == "anomaly" then Color3.fromRGB(116, 37, 50) else Color3.fromRGB(25, 75, 65)
	banner.TextTransparency = 0
	banner.BackgroundTransparency = 0.08
	task.delay(4, function()
		if messageId ~= currentId then
			return
		end
		if kind == "reset" then
			showReady()
		else
			guidance()
			fade:Play()
		end
	end)
end)

gui.Enabled = false
TitleMenu.Open(gui, function()
	messageId += 1
	fade:Cancel()
	if active() then guidance() else showReady() end
end)
