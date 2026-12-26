local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExperimentMessage")
local gui = Instance.new("ScreenGui")
gui.Name = "JustDontHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local banner = Instance.new("TextLabel")
banner.Name = "StatusBanner"
banner.AnchorPoint = Vector2.new(0.5, 0)
banner.Position = UDim2.new(0.5, 0, 0.035, 0)
banner.Size = UDim2.new(0.72, 0, 0, 54)
banner.BackgroundColor3 = Color3.fromRGB(25, 29, 31)
banner.BackgroundTransparency = 0.12
banner.Text = "JUST DON'T.   YOU WERE WARNED."
banner.TextColor3 = Color3.fromRGB(245, 243, 231)
banner.TextScaled = true
banner.Font = Enum.Font.GothamBold
banner.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = banner

local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = banner

local messageId = 0
remote.OnClientEvent:Connect(function(kind, message)
	messageId += 1
	local currentId = messageId
	banner.Text = message
	banner.BackgroundColor3 = if kind == "anomaly" then Color3.fromRGB(116, 37, 50) else Color3.fromRGB(25, 75, 65)
	banner.TextTransparency = 0
	banner.BackgroundTransparency = 0.08
	task.delay(4, function()
		if messageId ~= currentId then
			return
		end
		TweenService:Create(banner, TweenInfo.new(0.4), { TextTransparency = 0.15, BackgroundTransparency = 0.25 }):Play()
	end)
end)
