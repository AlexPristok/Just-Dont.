local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local Prompts = game:GetService("ProximityPromptService")
local Audio = require(script.Parent:WaitForChild("Audio"))
local Presentation = require(script.Parent:WaitForChild("Presentation"))
local player = Players.LocalPlayer
local Menu = {}
local rgb, px, unit = Color3.fromRGB, UDim2.fromOffset, UDim2.fromScale
local cream, ink, amber, mint = rgb(255,249,223), rgb(9,28,34), rgb(255,190,47), rgb(112,246,213)
local heavy, mono = Enum.Font.GothamBlack, Enum.Font.Code

local function rect(parent,name,pos,size,color,alpha)
	local f=Instance.new("Frame")
	f.Name, f.Position, f.Size = name,pos,size
	f.BorderSizePixel,f.BackgroundColor3,f.BackgroundTransparency = 0,color,alpha or 0
	f.Parent=parent
	return f
end

local function label(parent,name,words,x,y,w,h,color,font)
	local t=Instance.new("TextLabel")
	t.Name,t.BackgroundTransparency,t.Text = name,1,words
	t.Position,t.Size,t.TextColor3 = px(x,y),px(w,h),color
	t.TextScaled,t.Font,t.TextXAlignment = true,font or heavy,Enum.TextXAlignment.Left
	t.Parent=parent
	return t
end

local function cut(parent,x,y,color)
	for i=0,2 do
		rect(parent,"Cut",px(x+i*12,y),px(7,18),color).Rotation=24
	end
end

local function button(parent,name,words,y,primary)
	local b=Instance.new("TextButton")
	b.Name,b.Text,b.AutoButtonColor = name,"",false
	b.BackgroundColor3,b.BorderSizePixel=if primary then amber else rgb(26,56,64),0
	b.Size,b.Position = px(336,62),px(0,y)
	b.Parent=parent
	local color=if primary then ink else cream
	local edge=rect(b,"Edge",unit(0,1),UDim2.new(1,0,0,4),if primary then rgb(194,92,23) else rgb(6,20,25))
	edge.ZIndex=0
	label(b,"Label",words,22,16,219,29,color)
	local function focus(on)
		if on then Audio.Play("hover") end
		TweenService:Create(b,TweenInfo.new(.12),{BackgroundColor3=if primary then (if on then cream else amber) else (if on then rgb(44,93,96) else rgb(26,56,64))}):Play()
	end
	b.MouseEnter:Connect(function() focus(true) end)
	b.MouseLeave:Connect(function() focus(false) end)
	b.SelectionGained:Connect(function() focus(true) end)
	b.SelectionLost:Connect(function() focus(false) end)
	b.Activated:Connect(function() Audio.Play("click") end)
	return b
end

local function arrow(parent)
	rect(parent,"Shaft",px(278,29),px(32,4),ink)
	for _,s in {-1,1} do
		rect(parent,"Head",px(295,29+s*6),px(19,4),ink).Rotation=-s*45
	end
end

local function selectForPad(b)
	if Input.PreferredInput==Enum.PreferredInput.Gamepad then GuiService.SelectedObject=b end
end

function Menu.Open(hud, onEnter)
	local camera=workspace.CurrentCamera
	local oldFov=camera.FieldOfView
	local gui=Instance.new("ScreenGui")
	gui.Name,gui.ResetOnSpawn,gui.DisplayOrder = "JustDontMenu",false,15
	gui.ScreenInsets=Enum.ScreenInsets.None
	gui.Parent=player.PlayerGui
	local wash=rect(gui,"Shading",unit(0,0),unit(1,1),ink)
	local gradient=Instance.new("UIGradient")
	gradient.Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,.015),NumberSequenceKeypoint.new(.29,.12),
		NumberSequenceKeypoint.new(.57,.86),NumberSequenceKeypoint.new(.8,1),NumberSequenceKeypoint.new(1,1)
	})
	gradient.Parent=wash
	local layout=rect(gui,"Panel",unit(.07,.5),px(360,440),ink,1)
	layout.AnchorPoint=Vector2.new(0,.5)
	local scale=Instance.new("UIScale")
	scale.Parent=layout
	local home=rect(layout,"Home",unit(0,0),unit(1,1),ink,1)
	local settings=rect(layout,"Options",unit(0,0),unit(1,1),ink,1)
	settings.Visible=false
	cut(home,4,4,amber)
	label(home,"Studio","CAUTION WORKS",53,3,184,20,mint,mono)
	local logo=rect(home,"Logo",px(-4,44),px(362,168),ink,1)
	logo.Rotation=-3
	for _,row in {{"JUST",0,228,cream},{"DON'T.",78,360,amber}} do
		label(logo,"Shadow",row[1],4,row[2]+6,row[3],94,rgb(2,15,19))
		label(logo,"Face",row[1],0,row[2],row[3],94,row[4])
	end
	label(home,"Tagline","YOU WERE WARNED.",2,233,263,25,cream,mono)
	local play=button(home,"Play","ENTER LAB",292,true)
	arrow(play)
	local options=button(home,"Settings","SETTINGS",368,false)
	for i=0,2 do
		rect(options,"Rail",px(280,21+9*i),px(30,2),mint)
		rect(options,"Knob",px(284+(i%2)*13,18+9*i),px(6,8),mint)
	end

	cut(settings,4,4,amber)
	label(settings,"Header","LAB CONTROLS",53,3,190,21,mint,mono)
	label(settings,"Title","SETTINGS",0,36,324,60,cream)
	local animation=true
	local controls={}
	local function toggle(name,words,y,enabledText,disabledText,apply)
		local b=button(settings,name,words,y,false)
		b.Label.Size=px(198,25)
		b.Label.Position=px(18,18)
		local enabled=true
		local status=label(b,"Value",enabledText,224,18,92,25,mint,mono)
		status.TextXAlignment=Enum.TextXAlignment.Right
		b.Activated:Connect(function()
			enabled=not enabled
			status.Text=if enabled then enabledText else disabledText
			status.TextColor3=if enabled then mint else amber
			apply(enabled)
		end)
		table.insert(controls,b)
	end
	toggle("Audio","AUDIO",122,"ON","OFF",Audio.SetEnabled)
	toggle("Detail","EFFECTS",198,"HIGH","LOW",Presentation.SetDetail)
	toggle("Motion","MOTION",274,"ON","OFF",function(v)
		animation=v
		Presentation.SetMotion(v)
	end)
	local back=button(settings,"Back","BACK",368,true)
	arrow(back)
	local badge=rect(gui,"Feed",UDim2.new(1,-24,1,-24),px(198,35),ink,.12)
	badge.AnchorPoint=Vector2.one
	rect(badge,"Light",px(13,14),px(7,7),mint)
	label(badge,"Caption","OBSERVATORY  /  01",31,9,157,17,cream,mono)

	local function layoutMenu()
		local v=camera.ViewportSize
		scale.Scale=math.clamp(math.min(v.X*.43/360,(v.Y-78)/440),.45,1.38)
		layout.Position=UDim2.new(.072,0,.5,math.min(24,v.Y*.038))
		badge.Visible=v.X>=710 and v.Y>=465
	end
	layoutMenu()
	local resize=camera:GetPropertyChangedSignal("ViewportSize"):Connect(layoutMenu)
	local movement
	local open=true
	local entering=false
	local hidden={}
	for _,kind in {Enum.CoreGuiType.PlayerList,Enum.CoreGuiType.Chat,Enum.CoreGuiType.Backpack} do
		hidden[kind]=StarterGui:GetCoreGuiEnabled(kind)
		StarterGui:SetCoreGuiEnabled(kind,false)
	end
	Prompts.Enabled=false
	task.spawn(function()
		local module=player.PlayerScripts:WaitForChild("PlayerModule",10)
		if module then
			movement=require(module):GetControls()
			if open then movement:Disable() end
		end
	end)
	local elapsed=0
	local function frame(dt)
		if animation then elapsed+=dt end
		local v=camera.ViewportSize
		local aspect=v.X/math.max(1,v.Y)
		camera.CameraType=Enum.CameraType.Scriptable
		camera.FieldOfView=math.clamp(46/aspect^.63,32,60)
		local eye=Vector3.new(5.1+math.sin(elapsed*.18)*.42,2.7+math.sin(elapsed*.34)*.12,1.35)
		local focus=Vector3.new(0,-.94,-8)
		local yaw=math.atan(.41*aspect*math.tan(math.rad(camera.FieldOfView*.5)))
		camera.CFrame=CFrame.lookAt(eye,focus)*CFrame.Angles(0,yaw,0)
		camera.Focus=CFrame.new(focus)
	end
	frame(0)
	RunService:BindToRenderStep("ObservatoryTitle",Enum.RenderPriority.Camera.Value+1,frame)
	local function page(showOptions)
		if entering then return end
		settings.Visible,home.Visible=showOptions,not showOptions
		selectForPad(if showOptions then controls[1] else options)
	end
	options.Activated:Connect(function() page(true) end)
	back.Activated:Connect(function() page(false) end)
	selectForPad(play)
	local pad=Input:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		selectForPad(if settings.Visible then controls[1] else play)
	end)
	local function enter()
		if entering or not home.Visible then return end
		entering=true
		play.Label.Text="ENTERING..."
		local character=player.Character or player.CharacterAdded:Wait()
		local human=character:WaitForChild("Humanoid")
		local root=character:WaitForChild("HumanoidRootPart")
		local curtain=rect(gui,"Shutter",unit(0,0),unit(1,1),ink,1)
		curtain.ZIndex=10
		if animation then
			local cover=TweenService:Create(curtain,TweenInfo.new(.23),{BackgroundTransparency=0})
			cover:Play()
			cover.Completed:Wait()
		end
		open=false
		RunService:UnbindFromRenderStep("ObservatoryTitle")
		resize:Disconnect()
		pad:Disconnect()
		GuiService.SelectedObject=nil
		if movement then movement:Enable() end
		for kind,visible in hidden do StarterGui:SetCoreGuiEnabled(kind,visible) end
		Prompts.Enabled=true
		camera.CameraSubject=human
		camera.FieldOfView=oldFov
		camera.CFrame=CFrame.lookAt(root.Position+Vector3.new(0,5.5,11.5),root.Position+Vector3.new(0,2,0))
		camera.CameraType=Enum.CameraType.Custom
		layout.Visible,wash.Visible,badge.Visible=false,false,false
		hud.Enabled=true
		onEnter()
		if animation then
			local reveal=TweenService:Create(curtain,TweenInfo.new(.34),{BackgroundTransparency=1})
			reveal:Play()
			reveal.Completed:Wait()
		end
		gui:Destroy()
	end
	play.Activated:Connect(enter)
end

return Menu
