-- Observatory 01. All shell dimensions are in studs, relative to the floor surface.
local Facility = {}
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local steel, paint, glow = Enum.Material.Metal, Enum.Material.SmoothPlastic, Enum.Material.Neon
local ink, edge, ivory = rgb(19, 44, 54), rgb(52, 82, 89), rgb(237, 233, 215)
local teal, sea, jade = rgb(22, 114, 119), rgb(76, 166, 163), rgb(128, 255, 222)
local gold, orange = rgb(255, 184, 41), rgb(224, 85, 32)
local quarter = math.pi / 2

local function part(parent, name, size, frame, color, material, solid)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, frame
	p.Color, p.Material = color, material or paint
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, solid == true, false, solid == true
	p.CastShadow = solid == true and material ~= glow
	p.Parent = parent
	return p
end

local function disc(parent, name, diameter, depth, frame, color, material)
	local p = part(parent, name, V(depth,diameter,diameter), frame * rot(0,0,quarter), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function lettering(parent, face, words, color, font, ratio)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "WarningLabel"
	gui.Face, gui.LightInfluence = face, 0.12
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 48
	gui.MaxDistance = 85
	gui.Parent = parent
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint, label.Position = Vector2.new(.5,.5), UDim2.fromScale(.5,.5)
	label.Size = UDim2.fromScale(ratio or .9,.9)
	label.Font = font or Enum.Font.GothamBlack
	label.TextScaled, label.TextColor3, label.Text = true, color, words
	label.Parent = gui
end

local function deck(root, floor, width, depth)
	local function place(x,y,z) return floor * CF(x,y,z) end
	part(root,"FacilityFloor",V(width,1,depth),place(0,-.5,0),edge,Enum.Material.Concrete,true)
	-- Large modular floor tiles, with expansion seams and a painted center lane.
	for x=-3,3 do
		for z=-3,3 do
			local step = 7.4
			local color = if x==0 then rgb(177,198,190) elseif math.abs(x)==3 then edge else rgb(113,149,150)
			part(root,"Terrazzo",V(step-.055,.08,step-.055),place(x*step,-.034,z*step),color,paint)
		end
	end
	for _,s in {-1,1} do
		part(root,"Guide",V(.3,.025,49),place(s*3.5,.012,0),ivory)
		part(root,"Track",V(.14,.03,49),place(s*3.92,.012,0),gold)
		part(root,"Drain",V(.8,.025,48),place(s*15,.012,0),ink,steel)
		for n=-3,3 do
			part(root,"Inset",V(.16,.03,3.3),place(s*15,.025,n*6.9),sea,glow)
		end
		for i=0,2 do
			part(root,"Chevron",V(1.45,.025,.35),place(s*.59,.024,1+i*1.3)*rot(0,-s*.53,0),ink)
		end
	end
	local center = place(0,0,-8)
	disc(root,"Dais",12.8,.07,center,ink,steel)
	disc(root,"SafetyLine",12.3,.08,center,gold)
	disc(root,"Platform",11.8,.1,center,edge,Enum.Material.DiamondPlate)
	disc(root,"PowerRing",7.5,.13,center,jade,glow)
	disc(root,"Isolation",7.1,.15,center,ink)
	for n=1,32 do
		local frame=center * rot(0,n*math.pi/16,0) * CF(0,.066,5.4)
		part(root,"Index",V(if n%4==0 then .5 else .14,.032,.54),frame,if n%4==0 then gold else ivory)
	end
	disc(root,"ArrivalPad",8,.07,place(0,0,12),teal)
	disc(root,"ArrivalBand",7.6,.09,place(0,0,12),ivory)
	disc(root,"Arrival",7.3,.1,place(0,0,12),teal)
	local route=part(root,"RecoveryRoute",V(14,.035,.24),place(11,.018,10),jade)
	route.CastShadow=false
end

local function glazing(root, floor, side)
	local frame = floor * rot(0,side*quarter,0) * CF(0,0,-26)
	local function beam(n,x,y,z,w,h,d,col,mat,solid)
		return part(root,n,V(w,h,d),frame*CF(x,y,z),col,mat,solid)
	end
	beam("Sill",0,1.4,0,52,2.8,1.2,teal,steel,true)
	beam("Kerb",0,.4,.52,52,.8,.5,ink)
	beam("Handrail",0,2.82,.2,52,.24,1.3,ivory)
	beam("Lintel",0,21.65,0,52,3.7,1.4,ink,steel,true)
	beam("Ceramic",0,21.3,.69,52,2.3,.18,ivory)
	beam("Seal",0,19.95,.6,52,.2,.62,gold)
	local glass=beam("Panorama",0,11.3,-.1,52,17,.24,rgb(165,227,239),Enum.Material.Glass,true)
	glass.Transparency,glass.CastShadow,glass.Reflectance=.88,false,.025
	for _,x in {-25,-7,7,25} do
		beam("Rib",x,11.6,.5,1.3,23.2,1.55,ink,steel,true)
		beam("Inlay",x,11.6,1.31,.78,19,.1,ivory)
		beam("EmergencyStrip",x,7.6,1.39,.24,6,.1,jade,glow)
		beam("Foot",x,1.8,1.3,1.6,3.6,1.12,edge)
		beam("Collar",x,3.4,1.3,1.65,.42,1.2,gold)
	end
	for _,x in {-16,16} do
		beam("Mullion",x,11,0,.23,17,.45,edge)
		beam("Guard",x,4.35,.6,16.8,.12,.14,edge)
		beam("HeaderLight",x,20.32,.88,10,.18,.15,jade,glow)
		for _,s in {-1,1} do
			part(root,"Gusset",V(.85,6,1),frame*CF(x+s*6.7,18,1.1)*rot(0,0,-s*.76),ink,steel)
		end
	end
end

local function warningTower(room, root, floor)
	local frame=floor*CF(0,0,-23.95)
	local function panel(name,w,h,d,x,y,z,color,mat,solid)
		return part(root,name,V(w,h,d),frame*CF(x,y,z),color,mat,solid)
	end
	panel("Spine",12,23.5,3.6,0,11.75,0,edge,steel,true)
	panel("Lining",11.4,23,.32,0,11.5,1.86,ivory)
	panel("SignBacking",12.5,8.65,.64,0,9,2.15,ink,steel,true)
	local sign=panel("ButtonWarning",11.95,7.95,.2,0,9,2.5,gold)
	sign.Parent=room
	lettering(sign,Enum.NormalId.Back,"DO NOT\nPRESS",rgb(18,28,30),Enum.Font.GothamBlack,.89)
	local id=panel("Identifier",11,1.55,.14,0,14.48,2.09,teal)
	lettering(id,Enum.NormalId.Back,"OBSERVATORY   /   01",ivory,Enum.Font.Code)
	for i=-6,6 do
		panel("Stripe",.5,1.15,.11,i*.82,4,2.12,ink).CFrame *= rot(0,0,-.43)
	end
	for _,s in {-1,1} do
		panel("Conduit",.48,22,1,s*5.4,11,1.91,orange,steel)
		panel("Beacon",.4,3,.34,s*4.4,18,2.2,jade,glow)
		local barrel=panel("Cylinder",1,5.7,1,s*4.2,1.55,2.35,teal,steel)
		barrel.Shape=Enum.PartType.Cylinder
	end
	local fanFrame=frame*CF(0,19.1,2.25)*rot(quarter,0,0)
	disc(root,"VentRim",6,.4,fanFrame,teal,steel)
	disc(root,"Vent",5.3,.48,fanFrame,ink)
	for n=1,7 do
		part(root,"Vane",V(.9,.15,1.76),fanFrame*rot(0,n*2*math.pi/7,0)*CF(0,.32,1.4)*rot(0,.38,0),edge,steel)
	end
	disc(root,"Hub",1.4,.85,fanFrame,gold)
end

local function airlock(room,root,floor)
	local frame=floor*CF(0,0,26)*rot(0,math.pi,0)
	local function slab(n,x,y,z,w,h,d,col,mat,solid)
		return part(root,n,V(w,h,d),frame*CF(x,y,z),col,mat,solid)
	end
	slab("SouthLintel",0,18.75,0,52,9.5,1,teal,steel,true)
	slab("DoorFrame",0,15.1,.55,17,2.2,1.25,ink,steel,true)
	slab("DoorWarning",0,10,1.4,13,2.7,.2,gold).Parent=room
	lettering(room.DoorWarning,Enum.NormalId.Back,"DO NOT ENTER",ink)
	slab("EmergencyStrip",0,15.1,1.3,10,.28,.3,ivory,glow)
	for _,s in {-1,1} do
		slab("SouthWall",s*16.5,7,0,19,14,1,teal,steel,true)
		slab("DoorPost",s*7.75,7,.55,1.5,14,1.25,ink,steel,true)
		slab("PressureSeal",s*3.5,7,1.18,6.98,14,.22,edge,steel,true)
		slab("DoorTrim",s*7.62,7.2,1.17,.92,14.4,.64,orange)
		slab("DoorGrip",s*.55,4.1,1.47,.2,2.3,.35,ivory)
		slab("WallPanel",s*16.6,11,.44,14.6,17,.61,ivory)
		local zone=slab("Sector",s*16.6,12,.78,11,8,.12,ivory)
		lettering(zone,Enum.NormalId.Back,if s<0 then "01" else "CW",teal)
		slab("Skirt",s*16.6,2.7,.95,15,5.4,1.7,ink,steel,true)
		for y=0,2 do
			local pipe=slab("Supply",s*16.6,1.3+y*1.28,1.98,14.4,.86,.86,if y==1 then orange else sea,steel)
			pipe.Shape=Enum.PartType.Cylinder
		end
		for x=1,3 do
			slab("Clamp",s*(8+x*4.3),2.8,2.33,.35,4.2,.36,edge,steel)
		end
	end
end

local function roof(root,floor)
	part(root,"Ceiling",V(52,1,52),floor*CF(0,23.5,0),edge,steel,true)
	for _,x in {-15,15} do
		for _,z in {-15,15} do
			part(root,"LampCase",V(5.65,.62,3),floor*CF(x,22.83,z),ink,steel)
		end
		for _,dx in {-6,6} do
			part(root,"Truss",V(1,1.4,51),floor*CF(x+dx,22.5,0),ivory,steel)
		end
	end
	for _,z in {-19,0,19} do
		part(root,"Beam",V(51,.8,1.6),floor*CF(0,21.68,z),ink,steel)
		part(root,"WorkLight",V(14,.12,.68),floor*CF(0,21.22,z),ivory,glow)
	end
end

function Facility.Build(room, origin, size)
	local root=Instance.new("Model")
	root.Name="Observatory"
	local floor=CF(origin - V(0,size.Y/2-.5,0))
	deck(root,floor,size.X,size.Z)
	for side=-1,1 do glazing(root,floor,side) end
	warningTower(room,root,floor)
	airlock(room,root,floor)
	roof(root,floor)
	root.Parent=room
end

return Facility
