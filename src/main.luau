-- Aster UI · v1.17.1 · Client ModuleScript
-- In Roblox Studio, require ReplicatedStorage.AsterUI from a LocalScript.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UI, Window, Page, Group = {}, {}, {}, {}
Window.__index, Page.__index, Group.__index = Window, Page, Group

local rgb, hex = Color3.fromRGB, Color3.fromHex
local u, px, pct = UDim2.new, UDim2.fromOffset, UDim2.fromScale
local center = Vector2.new(.5, .5)
local full = pct(1,1)
local ink, muted, subtle = hex("101B39"),hex("334664"),hex("526583")
local glass,line,trackColor = hex("F2F6FF"),hex("ADBDDC"),hex("D8E1F5")
local defaultAccent=hex("2155F5")
local white, black = rgb(255,255,255), rgb(0,0,0)
local regular, medium, bold = Enum.Font.BuilderSans, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold
local typeSize={brand=30,heading=24,tab=19,label=18,value=16,detail=15}
local labelColor=ink:Lerp(muted,.42)

-- Only normalize the color function inside a correctly assigned font attribute.
local function rich(s)
	if type(s)~="string" or not s:find("rbg(",1,true) then return s end
	return (s:gsub('(<font%s+[^>]-color%s*=%s*[\'"])rbg%(','%1rgb('))
end

local entities={amp="&",lt="<",gt=">",quot='"',apos="'"}
local tags={font=true,stroke=true,b=true,i=true,u=true,s=true,br=true,uc=true,sc=true,uppercase=true,smallcaps=true}
local function plain(s)
	if not s:find("[<&]") then return s end
	local value=rich(s):gsub("<(/?)(%a+)([^>]*)>",function(_,name,rest)
		if tags[name] and (rest=="" or rest:match("^[%s/]")) then return name=="br" and "\n" or "" end
	end)
	return (value:gsub("&(%a+);",entities))
end

function UI.Escape(value)
	return (tostring(value):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"))
end
UI.PlainText=plain
UI.NormalizeRichText=rich

local function captionWidth(s,size)
	s=tostring(s or "")
	if s:find("<font[^>]-size%s*=") or s:find("<br%s*/>") then return math.huge end
	return game:GetService("TextService"):GetTextSize(plain(s),size,bold,Vector2.new(4096,64)).X
end

local function new(class, parent, props)
	local o = Instance.new(class)
	if class=="TextLabel" or class=="TextButton" then
		o.RichText=true
		props.Text=rich(props.Text)
		o:GetPropertyChangedSignal("Text"):Connect(function()
			local value=rich(o.Text)
			if value~=o.Text then o.Text=value end
		end)
	end
	for k,v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function readable(c)
	-- A light custom accent still needs legible button text.
	local function luminance(v) return v<=.04045 and v/12.92 or ((v+.055)/1.055)^2.4 end
	local y=.2126*luminance(c.R)+.7152*luminance(c.G)+.0722*luminance(c.B)
	return y>.19 and ink or white
end

local function corner(o,r)
	new("UICorner",o,{CornerRadius=UDim.new(0,r)})
	return o
end

local function stroke(o,c,alpha,width)
	return new("UIStroke",o,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border, Color=c, Thickness=width or 1, Transparency=alpha or 0})
end

local function box(p,name,pos,size,col,r,kind)
	local b = new(kind or "Frame",p,{Name=name,Position=pos,Size=size,BorderSizePixel=0,
		BackgroundTransparency=col and 0 or 1,BackgroundColor3=col or white})
	if r then corner(b,r) end
	return b
end

local function text(p,name,str,pos,size,sz,c,font,align)
	return new("TextLabel",p,{Name=name,Text=str,Position=pos,Size=size,BackgroundTransparency=1,
		TextColor3=c or ink,Font=font or medium,TextSize=sz,TextXAlignment=align or Enum.TextXAlignment.Left,
		TextTruncate=Enum.TextTruncate.AtEnd,AutoLocalize=false})
end

local function button(p,name,pos,size,c,r)
	local b = box(p,name,pos,size,c,r,"TextButton")
	b.Text, b.AutoButtonColor = "", false
	return b
end

-- Retarget in-flight transitions instead of stacking delayed callbacks.
local running=setmetatable({},{__mode="k"})
local function move(o,t,props,style)
	local gui=o:FindFirstAncestorOfClass("ScreenGui")
	if gui and gui:GetAttribute("ReducedMotion") then t=0 end
	local slots=running[o]
	if slots then
		for key in pairs(props) do
			local prior=slots[key]
			if prior and prior.PlaybackState==Enum.PlaybackState.Playing then prior:Cancel() end
		end
	end
	if t<=0 then
		for key,v in pairs(props) do o[key]=v end
		return
	end
	local tween=TweenService:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Cubic,Enum.EasingDirection.Out),props)
	if not slots then slots=setmetatable({},{__mode="v"}) running[o]=slots end
	for key in pairs(props) do slots[key]=tween end
	tween:Play()
	return tween
end

local function feedback(b,target)
	local scale=new("UIScale",target,{Scale=1})
	local function lift() move(scale,.19,{Scale=1},Enum.EasingStyle.Back) end
	b.MouseButton1Down:Connect(function() move(scale,.08,{Scale=.9}) end)
	b.MouseButton1Up:Connect(lift)
	b.MouseLeave:Connect(lift)
	b:GetPropertyChangedSignal("Interactable"):Connect(lift)
	return scale
end

local function pulse(root,win,on)
	local scale=root:FindFirstChild("Pop") or new("UIScale",root,{Name="Pop",Scale=1})
	if on and win.speed>0 then
		scale.Scale=.69
		move(scale,.21,{Scale=1},Enum.EasingStyle.Back)
	else move(scale,0,{Scale=1}) end
end

local function hover(b,alpha)
	local base = b.BackgroundTransparency
	b.MouseEnter:Connect(function() move(b,.12,{BackgroundTransparency=alpha}) end)
	b.MouseLeave:Connect(function() move(b,.12,{BackgroundTransparency=base}) end)
end

-- 24-unit grid. Three values describe a circle, five a rounded rectangle.
local paths={
	panel={{2.5,4,19,16,3},{9,4,9,20},{14,9,18,9},{14,13,16,13}},
	pin={{8,3,16,3},{9,3,9,9,5,13,5,14,19,14,19,13,15,9,15,3},{12,14,12,21}},
	grip={{8,5,1.3},{16,5,1.3},{8,12,1.3},{16,12,1.3},{8,19,1.3},{16,19,1.3}},
	compass={{12,12,9.5},{16,8,13.5,13.5,8,16,10.5,10.5,16,8}},
	bell={{4,17,6,14,6,9,6.8,6,9,4,12,3.4,15,4,17.2,6,18,9,18,14,20,17,4,17},{10,20,12,21,14,20}},
	grid={{3,3,7,7,2},{14,3,7,7,2},{3,14,7,7,2},{14,14,7,7,2}},
	eye={{2,12,4,9,7,6.5,10,5.5,14,5.5,17,6.5,20,9,22,12,20,15,17,17.5,14,18.5,10,18.5,7,17.5,4,15,2,12},{12,12,3}},
	list={{4,5,1.25},{4,12,1.25},{4,19,1.25},{9,5,21,5},{9,12,21,12},{9,19,18,19}},
	spark={{10,3,11.7,8.2,13.5,10.3,18.8,12,13.5,13.7,11.7,15.8,10,21,8.3,15.8,6.5,13.7,1.5,12,6.5,10.3,8.3,8.2,10,3},{19,2,19,7},{16.5,4.5,21.5,4.5}},
	chart={{3,3,3,20,21,20},{7,15,12,10,15,13,21,6}},
	sound={{11,4.5,6,9,3.5,9,2.5,10,2.5,14,3.5,15,6,15,11,19.5,11,4.5},
		{15.2,8.7,16.1,10.2,16.4,12,16.1,13.8,15.2,15.3},
		{18.5,5.5,20,7.5,20.9,9.7,21.2,12,20.9,14.3,20,16.5,18.5,18.5}},
	cube={{12,2,21,7,21,17,12,22,3,17,3,7,12,2},{3,7,12,12,21,7},{12,12,12,22}},
	person={{12,7,4},{4,21,4.5,18,6,16,9,15,15,15,18,16,19.5,18,20,21}},
	clock={{12,12,9.5},{12,6.5,12,12,16,14}},
	ping={{4,19,4,17},{9,19,9,13},{14,19,14,9},{19,19,19,5}},
	pulse={{2,12,7,12,10,4,14,20,17,12,22,12}},
	star={{12,2.5,15,8.5,21.5,9.5,16.8,14.2,18,21,12,17.7,6,21,7.2,14.2,2.5,9.5,9,8.5,12,2.5}},
	table={{3,4,18,16,3},{3,10,21,10},{3,15,21,15},{10,10,10,20}},
	edit={{4,15.5,16.5,3,18.5,3,21,5.5,21,7.5,8.5,20,3,21,4,15.5},{14,6,18,10}},
	palette={{12,2.5,16,3.2,19,5.5,21,9,21.5,12,20,14,17,14.5,14.5,14.5,13,16,14,19,13,21,10,21.5,6,19.5,3.5,16,2.5,12,3.5,8,6,5,9,3.2,12,2.5},{7,12,1.35},{10,7.5,1.35},{15.5,8.5,1.35}},
	search={{10.5,10.5,7.25},{16,16,21,21}},
	type={{4,8,4,5,20,5,20,8},{12,5,12,20},{9,20,15,20}},
	paragraph={{4,5,20,5},{4,10,15,10},{4,15,20,15},{4,20,11,20}},
	top={{3,4,21,4},{6,13,12,7,18,13},{12,7,12,21}},
	bottom={{3,20,21,20},{6,11,12,17,18,11},{12,3,12,17}},
	plus={{4,12,20,12},{12,4,12,20}},
	key={{2,5,20,14,3},{6,10,1.2},{10,10,1.2},{14,10,1.2},{18,10,1.2},{8,14.5,16,14.5}},
	left={{15,5,8,12,15,19}}, right={{9,5,16,12,9,19}},
	info={{12,12,9.4},{12,11,12,16.5},{12,7.5,1.2}},
	alert={{11,3,13,3,22,18,21,20,3,20,2,18,11,3},{12,9,12,13},{12,16.5,1}},
	message={{6,4,18,4,21,6,21,15,19,17,10,17,5,21,5,17,3,15,3,6,6,4},{7,9,17,9},{7,13,13,13}},
	minus={{4,12,20,12}},
	window={{2.5,4,19,16,3.5},{6.5,8.5,1.15},{10.5,8.5,1.15},{14.5,8.5,1.15}},
	controls={{4,4,10,20,13,14,20,12,4,4},{14,14,20,20}},
	focus={{3,8,3,3,8,3},{16,3,21,3,21,8},{21,16,21,21,16,21},{8,21,3,21,3,16},{12,12,3}},
	stack={{2,8,12,3,22,8,12,13,2,8},{2,12,12,17,22,12},{2,16,12,21,22,16}},
	sliders={{3,6,6,6},{10,6,21,6},{8,6,2.5},{3,17,14,17},{18,17,21,17},{16,17,2.5}},
	reset={{3,4,3,10,9,10},{3,10,5,6,8,4,12,3,16,4,19,6.5,21,10,21,14,19,17.5,16,20,12,21,8,20,5,18}},
	down={{5,9,12,16,19,9}},up={{5,15,12,8,19,15}},
	bookmark={{5,21,5,5,6.5,3,17.5,3,19,5,19,21,12,16,5,21}},
	check={{4,12,9.5,17,20,6}},close={{5.5,5.5,18.5,18.5},{5.5,18.5,18.5,5.5}},
	dots={{5,12,1.45},{12,12,1.45},{19,12,1.45}},
	home={{3,10,12,3,21,10,21,20,14.5,20,14.5,13,9.5,13,9.5,20,3,20,3,10}},
	settings={{12,12,7},{12,12,2.6}},
	save={{3,5,5,3,16,3,21,8,21,19,19,21,5,21,3,19,3,5},{8,3,8,9,15,9,15,3},{8,21,8,14,16,14,16,21}},
	trash={{3,6,21,6},{9,6,9,3,15,3,15,6},{5,6,6,20,18,20,19,6},{10,10,10,16},{14,10,14,16}},
	lock={{4,10,16,11,3},{7,10,7,7,8,4,12,3,16,4,17,7,17,10},{12,14,12,17}},
	shield={{12,2,20,5,20,11,19,15,16,19,12,22,8,19,5,15,4,11,4,5,12,2},{8,11,11,14,16,9}},
	heart={{12,21,3,12,2,8,4,5,8,4,12,7,16,4,20,5,22,8,21,12,12,21}},
	camera={{2.5,7,19,13.5,3},{5,3.5,10,3.5},{11.5,13.75,3.65},{18,10.5,1.1}},
	phone={{5.5,2,13,20,3},{10,18.5,14,18.5}},
	bolt={{14,2,4,14,11,14,10,22,20,10,13,10,14,2}},
	sun={{12,12,4.6}},
	drop={{12,2,6,10,5,14,6,18,9,20.5,12,21,15,20.5,18,18,19,14,18,10,12,2}},
	moon={{11,3,7,4,4,7,3,11,4,16,7,19,11,21,15,21,19,19,21,15,16,16,12,14,9.5,10,9.5,6,11,3}},
}
for i=0,7 do
	local a=i*math.pi/4
	local x,y=math.cos(a),math.sin(a)
	for _,id in ipairs({"settings","sun"}) do
		local from=id=="sun" and 8 or 7
		table.insert(paths[id],{12+x*from,12+y*from,12+x*10,12+y*10})
	end
end
paths.keyboard,paths.user,paths.layers,paths.droplet=paths.key,paths.person,paths.stack,paths.drop
local function segment(p,x,y,x2,y2,weight,c)
	local d=Vector2.new(x2-x,y2-y)
	local s=box(p,"Line",pct((x+x2)/(2*p.Size.X.Offset),(y+y2)/(2*p.Size.Y.Offset)),pct((d.Magnitude+weight*.85)/p.Size.X.Offset,weight/p.Size.Y.Offset),c,math.ceil(weight))
	s.AnchorPoint,s.Rotation=center,math.deg(math.atan2(d.Y,d.X))
	return s
end
local function icon(p,id,pos,sz,c)
	local image=(type(id)=="number" or (type(id)=="string" and id:match("^%d+$"))) and "rbxassetid://"..tostring(id) or id
	if type(image)=="string" and image:match("^rbxassetid://%d+$") then
		local label=new("ImageLabel",p,{Name="Icon",AnchorPoint=center,Position=pos,Size=px(sz,sz),
			BackgroundTransparency=1,Image=image,ScaleType=Enum.ScaleType.Fit})
		return label,function() end
	end
	local root = box(p,"Icon",pos,px(sz,sz))
	root.AnchorPoint = center
	local k = sz/24
	local parts = {}
	for _,path in ipairs(paths[id] or paths.dots) do
		local weight=math.max(1.55,1.95*k)
		if #path==5 then
			local rect=box(root,"Outline",px(k*path[1],k*path[2]),px(k*path[3],k*path[4]),nil,k*path[5])
			table.insert(parts,stroke(rect,c,0,weight))
		elseif #path==3 then
			local solid=path[3]<=1.5
			local diameter=math.max(2,k*path[3]*2)
			local ring=box(root,"Ring",px(k*path[1],k*path[2]),px(diameter,diameter),solid and c or nil,50)
			ring.AnchorPoint=center
			table.insert(parts,solid and ring or stroke(ring,c,0,weight))
		else
			for i=3,#path,2 do
				table.insert(parts,segment(root,path[i-2]*k,path[i-1]*k,path[i]*k,path[i+1]*k,weight,c))
			end
		end
	end
	local function tint(color)
		for _,v in ipairs(parts) do
			if v:IsA("UIStroke") then v.Color=color else v.BackgroundColor3=color end
		end
	end
	return root,tint
end


-- Small overlapping planes form the mark on the title bar and launcher.
local function mark(p,pos,size)
	local root=box(p,"Logo",pos,px(size,size))
	root.AnchorPoint=center
	local planes={}
	for i=1,3 do
		local t=box(root,"Blade",pct(.19+.31*(i-1),.5),px(size*.26,size*(i==2 and .96 or .66)),white,size)
		t.AnchorPoint,t.Rotation=center,25
		planes[i]=t
	end
	return root,function(accent)
		for i,t in ipairs(planes) do t.BackgroundColor3=accent:Lerp(white,(i-1)*.19) end
	end
end

local function scroll(p,name)
	local sc=box(p,name,px(0,0),full,nil,nil,"ScrollingFrame")
	sc.ScrollingDirection=Enum.ScrollingDirection.Y
	sc.CanvasSize=px(0,0)
	sc.ScrollBarThickness=3
	sc.ScrollBarImageColor3=subtle
	sc.ElasticBehavior=Enum.ElasticBehavior.Never
	return sc
end

function Window:_bind(fn)
	table.insert(self.paints,fn)
	fn(self.accent)
end

function Window:SetAccent(c)
	self.accent=c
	for _,fn in ipairs(self.paints) do fn(c) end
	self:_refreshHUD()
end

function Window:SetMotion(enabled)
	self.speed=enabled and .17 or 0
	self.gui:SetAttribute("ReducedMotion",not enabled)
	self.backGui:SetAttribute("ReducedMotion",not enabled)
	if not enabled and self.tipCard then self:HideTooltip(true) end
	for _,item in ipairs(self.queue) do
		if item.card then item:_syncTimer() end
	end
	if self.watermark then self:_refreshHUD() end
	if not enabled and self.deck then
		self:_settlePages()
		self:_revealCurrent()
		for _,page in ipairs(self:_contentPages()) do
			for _,item in ipairs(page.items) do
				local group=item.owner
				if group and group.fold then group:Collapse(group.collapsed,true) end
			end
		end
		if self.resizing then self:_layout() end
	end
end

function Window:Center()
	self:_position(Vector2.zero)
end

function Window:_position(offset)
	local available = self.safe.AbsoluteSize
	local size = self.frame.AbsoluteSize
	local mx,my = math.max(0,(available.X-size.X)/2-3), math.max(0,(available.Y-size.Y)/2-3)
	self.offset=Vector2.new(math.clamp(offset.X,-mx,mx),math.clamp(offset.Y,-my,my))
	self.frame.Position=u(.5,math.round(self.offset.X),.5,math.round(self.offset.Y))
end

function Window:_dismissPopup()
	self:_stopTabGesture(false)
	self:_hideTabHint()
	self:HideTooltip(true)
	if self.holding then self.holding:Cancel() end
	self:CancelListening()
	local close=self.popupCleanup
	self.popupCleanup,self.popupOwner,self.popupLayout=nil,nil,nil
	if close then close() end
	if self.popup then self.popup:Destroy() self.popup=nil end
end

function Window:_dismiss()
	local focus=game:GetService("UserInputService"):GetFocusedTextBox()
	if focus and focus:IsDescendantOf(self.gui) then focus:ReleaseFocus() end
	self:_dismissPopup()
	if self.layers[1] then self.layers[1]:Close("dismiss") end
end

function Window:SetGlass(opacity)
	self.opacity=math.clamp(opacity,0.35,1)
	self.frame.BackgroundTransparency=1-self.opacity
end

function Window:SetShadow(enabled)
	self.shadowEnabled=enabled
	for _,o in ipairs(self.shadows) do o.Visible=enabled and self.frame.Visible end
end

function Window:SetMinimized(mini)
	self:_dismiss()
	local changed=self.mini~=(mini==true)
	if changed then
		if mini then
			self.expandedOffset=self.offset
			self.offset=self.miniOffset or self.offset
		else
			self.miniOffset=self.offset
			self.offset=self.expandedOffset or Vector2.zero
		end
	end
	self.mini=mini==true
	-- The minimized header and HUD live in the foreground ScreenGui only.
	self.backGui.Enabled=self.frame.Visible and not self.mini
	self.frame.ZIndex=self.mini and 7 or 1
	self.dragArea.Size=u(1,self.mini and -98 or -137,1,0)
	self:_layout(changed and self.frame.Visible)
	self:_refreshHUD()
end

function Window:SetVisible(visible)
	if not visible then self:_dismiss() end
	self.frame.Visible=visible
	self.launcher.Visible=not visible
	if visible then
		self:SetMinimized(false)
		if self.speed>0 then
			local target=self.scale.Scale
			self.scale.Scale=target*.94
			move(self.scale,.24,{Scale=target},Enum.EasingStyle.Back)
		end
	else
		self.backGui.Enabled=false
		self:_settlePages()
		self:_refreshHUD()
		pulse(self.launcher,self,true)
	end
end

function Window:Destroy()
	self.gui:Destroy()
end

-- Consume only the touch that actually opened a tooltip, never the next tap.
local consumedTouches=setmetatable({},{__mode="k"})
local function onActivate(b,callback)
	b.Activated:Connect(function(io,...)
		if not consumedTouches[io] then callback(io,...) end
	end)
end

-- @studio Tooltips Window,consumedTouches,box,px,u,pct,icon,new,stroke,text,move,hex,ink,muted,white,bold,regular,plain,rich
-- One floating help card per window. Only an active target watches layout and input.
local input=game:GetService("UserInputService")
local measure=game:GetService("TextService")
local options={Enabled=true,Delay=.38,TouchDelay=.52,TouchDuration=2.6,MaxWidth=292,TextSize=15,Theme="Dark",Placement="Auto"}
local limits={Delay={0,5},TouchDelay={.25,3},TouchDuration={0,15},MaxWidth={120,600},TextSize={12,22}}
local placements={Auto=true,Top=true,Bottom=true,Left=true,Right=true}
local function checked(value,defaults)
	if not defaults and (value==nil or value==false or value=="") then return nil end
	if defaults and type(value)=="boolean" then value={Enabled=value} end
	if not defaults and type(value)=="string" then value={Text=value} end
	assert(type(value)=="table","Expected tooltip options")
	local result=table.clone(defaults or {})
	for k,v in pairs(value) do result[k]=v end
	if not defaults then
		assert(type(result.Text)=="string" and result.Text~="","Tooltip needs Text")
		assert(result.Title==nil or type(result.Title)=="string","Expected tooltip Title")
	end
	for k,b in pairs(limits) do
		local v=result[k]
		assert(v==nil or (type(v)=="number" and v>=b[1] and v<=b[2]),"Invalid tooltip "..k)
	end
	assert(result.Enabled==nil or type(result.Enabled)=="boolean","Expected boolean Enabled")
	assert(result.Theme==nil or result.Theme=="Light" or result.Theme=="Dark","Invalid tooltip Theme")
	assert(placements[result.Placement or "Auto"],"Invalid tooltip Placement")
	assert(result.Icon==nil or result.Icon==false or type(result.Icon)=="string" or type(result.Icon)=="number","Invalid tooltip Icon")
	assert(result.Accent==nil or typeof(result.Accent)=="Color3","Invalid tooltip Accent")
	return result
end

local function available(win,target)
	if win.dead or win.mini or not win.gui.Enabled or not win.frame.Visible or win.popup or #win.layers>0
		or win.listening or win.holding or win.tabGesture or input:GetFocusedTextBox() then return false end
	if not target:IsDescendantOf(win.safe) or target.AbsoluteSize.X<1 or target.AbsoluteSize.Y<1 then return false end
	local a=target.AbsolutePosition
	local b=a+target.AbsoluteSize
	local p=target
	while p and p~=win.gui do
		if p:IsA("GuiObject") then
			if not p.Visible then return false end
			if p.ClipsDescendants or p==win.safe then
				local lo=p.AbsolutePosition
				local hi=lo+p.AbsoluteSize
				a,b=a:Max(lo),b:Min(hi)
				if b.X<=a.X or b.Y<=a.Y then return false end
			end
		end
		p=p.Parent
	end
	return true,a-win.safe.AbsolutePosition,b-win.safe.AbsolutePosition
end

local function makeCard(win)
	local root=box(win.safe,"Tooltip",px(0,0),px(1,1))
	root.Visible,root.Interactable,root.ZIndex=false,false,36
	local scale=new("UIScale",root,{Scale=1})
	local shadow=box(root,"Shadow",px(5,8),u(1,-10,1,-10),ink,14)
	shadow.BackgroundTransparency=.88
	local pointer=box(root,"Pointer",px(0,0),px(11,11),ink,2)
	pointer.Rotation=45
	pointer.AnchorPoint=Vector2.new(.5,.5)
	local panel=box(root,"Panel",px(6,5),u(1,-12,1,-12),ink,13)
	local edge=stroke(panel,white,.8,1)
	local badge=box(panel,"Badge",px(12,10),px(26,26),white,9,"CanvasGroup")
	local title=text(panel,"Title","",px(12,9),px(1,24),16,white,bold)
	local body=text(panel,"Text","",px(12,10),px(1,24),15,white,regular)
	body.TextWrapped=true
	body.TextYAlignment=Enum.TextYAlignment.Top
	return {root=root,shadow=shadow,pointer=pointer,scale=scale,panel=panel,edge=edge,badge=badge,title=title,body=body}
end

local function dimensions(str,size,font,width)
	local content=plain(rich(str):gsub("<br%s*/>","\n"))
	local result=measure:GetTextSize(content,size,font,Vector2.new(width,10000))
	return math.ceil(result.X),math.ceil(result.Y)
end

-- Animate native text directly so glyphs stay sharp at fractional window scales.
local function transition(card,t,hide)
	local alpha=hide and 1 or 0
	move(card.shadow,t,{BackgroundTransparency=hide and 1 or .89})
	move(card.edge,t,{Transparency=hide and 1 or card.border})
	move(card.badge,t,{GroupTransparency=alpha})
	move(card.title,t,{TextTransparency=alpha})
	move(card.body,t,{TextTransparency=alpha})
	move(card.pointer,t,{BackgroundTransparency=alpha})
	return move(card.panel,t,{BackgroundTransparency=alpha})
end

local function present(win,s)
	local ok,a,b=available(win,s.target)
	if not ok or s~=win.tipSession then return false end
	local opts=s.options
	local card=win.tipCard or makeCard(win)
	win.tipCard=card
	local scale=math.clamp(win.scale.Scale,.92,1.12)
	local bounds=win.safe.AbsoluteSize/scale
	if bounds.X<108 or bounds.Y<70 then return false end
	a,b=a/scale,b/scale
	local maxWidth=math.min(opts.MaxWidth,math.floor(bounds.X)-24)
	local title=opts.Title or ""
	local heading=title~=""
	local symbol=opts.Icon
	if symbol==nil and heading then symbol="info" end
	local lead=symbol and 47 or 14
	local left=heading and 14 or lead
	local size=opts.TextSize
	local tw=dimensions(title,17,bold,4096)
	local bw=dimensions(opts.Text,size,regular,4096)
	local w=math.min(maxWidth,math.max(64,tw+lead+16,bw+left+18))
	local _,bh=dimensions(opts.Text,size,regular,w-left-15)
	local top=heading and (symbol and 42 or 34) or 10
	local h=math.min(math.floor(bounds.Y)-24,math.max(symbol and 46 or 38,top+bh+13))
	local dark=opts.Theme=="Dark"
	local accent=opts.Accent or win.accent
	local bg=dark and hex("14203C") or hex("FCFDFF")
	local fg=dark and white or ink
	card.panel.BackgroundColor3=bg
	card.edge.Color=dark and white or accent
	card.border=dark and .82 or .72
	card.pointer.BackgroundColor3=bg
	card.badge.Visible=not not symbol
	if symbol then
		local tint=dark and accent:Lerp(white,.54) or accent:Lerp(ink,.18)
		card.badge.BackgroundColor3=bg:Lerp(accent,dark and .37 or .12)
		if card.symbol~=symbol then
			if card.glyph then card.glyph:Destroy() end
			card.glyph,card.tint=icon(card.badge,symbol,pct(.5,.5),17,tint)
			card.symbol=symbol
		end
		card.tint(tint)
		card.badge.Position=px(12,heading and 10 or math.round((h-26)/2))
	end
	card.title.Visible=heading
	card.title.Text,card.title.TextColor3=title,fg
	card.title.Position,card.title.Size=px(lead,symbol and 10 or 7),px(w-lead-12,26)
	card.body.TextColor3=heading and (dark and hex("D7E4FA") or muted) or fg
	card.body.TextSize,card.body.Text=size,opts.Text
	card.body.Position,card.body.Size=px(left,top),px(w-left-12,h-top-8)
	if not heading then card.body.TextYAlignment=Enum.TextYAlignment.Center else card.body.TextYAlignment=Enum.TextYAlignment.Top end

	local mid=(a+b)/2
	local gap=s.touch and 17 or 9
	local space={Top=a.Y-h-gap,Bottom=bounds.Y-b.Y-h-gap,Left=a.X-w-gap,Right=bounds.X-b.X-w-gap}
	local side=opts.Placement
	if side=="Auto" or space[side]<8 then
		side="Top"
		for _,candidate in ipairs({"Top","Bottom","Right","Left"}) do
			if space[candidate]>=8 then side=candidate break end
			if space[candidate]>space[side] then side=candidate end
		end
	end
	local x,y=mid.X-w/2,mid.Y-h/2
	if side=="Top" then y=a.Y-gap-h
	elseif side=="Bottom" then y=b.Y+gap
	elseif side=="Left" then x=a.X-gap-w
	else x=b.X+gap end
	x=math.clamp(x,8,bounds.X-w-8)
	y=math.clamp(y,8,bounds.Y-h-8)
	local dx=math.clamp(mid.X-x,15,w-15)
	local dy=math.clamp(mid.Y-y,15,h-15)
	if side=="Top" then dy=h-1 elseif side=="Bottom" then dy=1
	elseif side=="Left" then dx=w-1 else dx=1 end
	card.pointer.Position=px(dx+6,dy+5)
	card.pointer.Visible=space[side]>=8
	local pos=px(math.round((x-6)*scale),math.round((y-5)*scale))
	local root=card.root
	card.scale.Scale=scale
	root.Size=px(w+12,h+12)
	move(root,0,{Position=pos+px(0,side=="Bottom" and -4 or 4)})
	transition(card,0,true)
	root.Visible=true
	transition(card,win.speed*.85,false)
	move(root,win.speed*.85,{Position=pos})
	return true
end

function Window:HideTooltip(instant)
	local s=self.tipSession
	self.tipSession=nil
	if s then
		for _,connection in ipairs(s.signals) do connection:Disconnect() end
		if s.timer then task.cancel(s.timer) end
	end
	local root=self.tipCard and self.tipCard.root
	if not root or not root.Visible or self.dead then return self end
	local tween=transition(self.tipCard,instant and 0 or self.speed*.58,true)
	if tween then
		tween.Completed:Once(function(state)
			if state==Enum.PlaybackState.Completed and not self.dead and not (self.tipSession and self.tipSession.open) then root.Visible=false end
		end)
	else root.Visible=false end
	return self
end

-- Long presses on editors, draggable surfaces and hold-to-confirm buttons
-- belong to those controls. A press on the label can still open their help.
local function ownsTouch(target,point)
	for _,obj in ipairs(target:GetDescendants()) do
		local node
		if obj:IsA("UIDragDetector") and obj.Enabled then node=obj.Parent
		elseif obj:IsA("TextBox") then node=obj.Parent
		elseif obj:IsA("GuiButton") and obj.Name=="Hold" then node=obj end
		if node and node:IsA("GuiObject") and node.Visible then
			local a=node.AbsolutePosition
			local b=a+node.AbsoluteSize
			if point.X>=a.X and point.Y>=a.Y and point.X<b.X and point.Y<b.Y then return true end
		end
	end
	return false
end

function Window:_startTooltip(target,touch,manual)
	local record=self.tips and self.tips[target]
	if not record or not self.tipDefaults.Enabled or record.spec.Enabled==false then return false end
	if not manual and not touch and (input.PreferredInput==Enum.PreferredInput.Touch
		or input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then return false end
	if not available(self,target) then return false end
	if touch and ownsTouch(target,touch.Position) then return false end
	local old=self.tipSession
	if old and not manual and old.target:IsDescendantOf(target) then return false end
	self:HideTooltip(true)
	self:_hideTabHint()
	local opts=table.clone(self.tipDefaults)
	for k,v in pairs(record.spec) do opts[k]=v end
	local s={target=target,touch=touch,manual=manual,signals={},options=opts}
	self.tipSession=s
	local function watch(signal,callback)
		table.insert(s.signals,signal:Connect(callback))
	end
	local function close()
		if self.tipSession==s then self:HideTooltip() end
	end
	local function expire()
		if s.open and s.options.TouchDuration>0 then
			s.timer=task.delay(s.options.TouchDuration,function() s.timer=nil close() end)
		else close() end
	end
	local function show()
		s.timer=nil
		if self.tipSession~=s then return end
		if not present(self,s) then close() return end
		s.open=true
		if touch then consumedTouches[touch]=true end
		if manual and input.PreferredInput==Enum.PreferredInput.Touch then expire() end
	end
	watch(target:GetPropertyChangedSignal("AbsolutePosition"),close)
	watch(target:GetPropertyChangedSignal("AbsoluteSize"),close)
	watch(target:GetPropertyChangedSignal("Visible"),close)
	watch(input.WindowFocusReleased,close)
	watch(input.TextBoxFocused,close)
	watch(input.InputBegan,function(io) if io~=touch then close() end end)
	if touch then
		local start=touch.Position
		watch(touch.Changed,function()
			if self.tipSession~=s or s.released then return end
			local state=touch.UserInputState
			if state==Enum.UserInputState.Cancel or (touch.Position-start).Magnitude>9 then
				close()
			elseif state==Enum.UserInputState.End then
				s.released=true
				expire()
			end
		end)
	end
	local delay=touch and opts.TouchDelay or opts.Delay
	if manual or delay==0 then show() else s.timer=task.delay(delay,show) end
	return true
end

function Window:SetTooltips(value)
	self.tipDefaults=checked(value,self.tipDefaults or options)
	if self.gui then self.gui:SetAttribute("TooltipsEnabled",self.tipDefaults.Enabled) end
	self:HideTooltip(true)
	return self
end

-- A GuiButton receives the touch before its parent row. Resolve from the
-- actual hit list once per press, including controls with nested buttons.
local function touchTarget(win,point)
	local parent=win.gui:FindFirstAncestorWhichIsA("BasePlayerGui")
	if parent then
		local ok,hits=pcall(parent.GetGuiObjectsAtPosition,parent,point.X,point.Y)
		if ok then
			for _,node in ipairs(hits) do
				if node:IsDescendantOf(win.gui) then
					if win.tips[node] then return node end
					if node==win.frame then break end
				elseif node.Active and node.Visible then return nil end
			end
			return nil
		end
	end
	-- Custom mounts without a BasePlayerGui use the visible intersection.
	local selected
	for node in pairs(win.tips) do
		local ok,a,b=available(win,node)
		if ok then
			local p=win.safe.AbsolutePosition
			if point.X>=p.X+a.X and point.X<p.X+b.X and point.Y>=p.Y+a.Y and point.Y<p.Y+b.Y
				and (not selected or node:IsDescendantOf(selected)) then selected=node end
		end
	end
	return selected
end

local function bindTouch(win)
	local conn=input.InputBegan:Connect(function(io)
		if io.UserInputType~=Enum.UserInputType.Touch or win.dead or not win.tipDefaults.Enabled
			or not win.frame.Visible or not next(win.tips) or win.popup or #win.layers>0 then return end
		local target=touchTarget(win,io.Position)
		if target then win:_startTooltip(target,io) end
	end)
	win.gui.Destroying:Connect(function() conn:Disconnect() end)
end

function Window:SetTooltip(target,value)
	assert(typeof(target)=="Instance" and target:IsA("GuiObject") and target:IsDescendantOf(self.safe),"Expected a GUI object in this window")
	local spec=checked(value)
	local record=self.tips and self.tips[target]
	local active=self.tipSession and self.tipSession.target==target
	if active and (not spec or spec.Enabled==false) then self:HideTooltip(true) end
	if not spec then
		if record then
			for _,conn in ipairs(record.signals) do conn:Disconnect() end
			self.tips[target]=nil
		end
		return self
	end
	if not record then
		if not self.tips then self.tips={} bindTouch(self) end
		record={signals={}}
		self.tips[target]=record
		local function listen(signal,callback)
			table.insert(record.signals,signal:Connect(callback))
		end
		listen(target.MouseEnter,function()
			record.hovered=true
			self:_startTooltip(target)
		end)
		listen(target.MouseLeave,function()
			record.hovered=false
			local s=self.tipSession
			if not s or s.target~=target or s.touch or s.manual then return end
			self:HideTooltip()
			local parent=target.Parent
			if parent and self.tips[parent] then
				task.defer(function()
					local outer=self.tips[parent]
					if not self.dead and outer and outer.hovered and not self.tipSession then self:_startTooltip(parent) end
				end)
			end
		end)
		listen(target.Destroying,function()
			if self.tipSession and self.tipSession.target==target then self:HideTooltip(true) end
			self.tips[target]=nil
		end)
	end
	record.spec=spec
	if active and self.tipSession then
		local s=self.tipSession
		s.options=table.clone(self.tipDefaults)
		for k,v in pairs(spec) do s.options[k]=v end
		if s.open and not present(self,s) then self:HideTooltip(true) end
	end
	return self
end

function Window:GetTooltip(target)
	local r=self.tips and self.tips[target]
	return r and table.clone(r.spec) or nil
end

function Window:ShowTooltip(target)
	return self:_startTooltip(target,nil,true)
end
-- @endstudio

-- @studio Notifications Window,box,button,corner,stroke,icon,text,hover,move,new,onActivate,plain,px,pct,u,full,center,ink,white,muted,subtle,hex,bold,medium,regular
local kinds={
	success={hex("008464"),"check","成功"},
	info={hex("245BF4"),"info","提示"},
	warning={hex("BE6409"),"alert","提醒"},
	error={hex("D63150"),"close","错误"},
}
local anchors={TopLeft=0,TopCenter=.5,TopRight=1,BottomLeft=0,BottomCenter=.5,BottomRight=1}
local function merged(base,patch)
	local out=table.clone(base)
	for k,v in pairs(patch) do out[k]=v end
	return out
end
local function checked(o)
	assert(kinds[o.Type or "success"],"Unknown notification Type")
	assert(not o.Position or anchors[o.Position],"Unknown notification Position")
	for _,k in ipairs({"Color","Background","TitleColor","MessageColor","BorderColor"}) do
		assert(not o[k] or typeof(o[k])=="Color3","Notification "..k.." must be Color3")
	end
	for _,k in ipairs({"Duration","TitleSize","MessageSize","Lines","Radius","Width","Margin","Gap","MaxVisible","Transparency","IconSize"}) do
		local v=o[k]
		assert(v==nil or (type(v)=="number" and math.abs(v)<math.huge),"Invalid notification "..k)
	end
	assert(not o.Progress or type(o.Progress)=="number","Progress must be a number or false")
	if o.Actions then
		assert(type(o.Actions)=="table" and #o.Actions<=2,"Use at most two notification actions")
		for _,a in ipairs(o.Actions) do
			assert(type(a.Label)=="string" and (not a.Activated or type(a.Activated)=="function"),"Invalid notification action")
		end
	end
	return o
end

-- A single clock drives both dismissal and the remaining-time indicator.
local function stop(item)
	if item.timer then task.cancel(item.timer) item.timer=nil end
	if item.started then
		item.remaining=math.max(0,item.remaining-(os.clock()-item.started))
		item.started=nil
	end
	if item.fill and not item.options.Progress and item.duration>0 then
		move(item.fill,0,{Size=pct(item.remaining/item.duration,1)})
	end
end

local function start(item)
	if item.closed or not item.card or item.duration==0 or item.paused or item.hovered or item.timer then return end
	item.started=os.clock()
	local seconds=math.max(.01,item.remaining)
	if item.fill and not item.options.Progress and item.window.speed>0 then
		move(item.fill,seconds,{Size=pct(0,1)},Enum.EasingStyle.Linear)
	end
	item.timer=task.delay(seconds,function()
		item.timer=nil
		item:Close("timeout")
	end)
end

-- Keep text at native resolution even when the window uses fractional UI scaling.
local function fade(face,t,enter)
	local function tween(obj,key)
		local value=obj[key]
		if value==1 then return end
		if enter then obj[key]=1 end
		move(obj,t,{[key]=enter and value or 1})
	end
	for _,obj in ipairs(face:GetDescendants()) do
		if obj:IsA("GuiObject") then
			tween(obj,"BackgroundTransparency")
			if obj:IsA("TextLabel") then tween(obj,"TextTransparency") end
			if obj:IsA("ImageLabel") then tween(obj,"ImageTransparency") end
		elseif obj:IsA("UIStroke") then tween(obj,"Transparency") end
	end
end

local function unmount(item,animate)
	stop(item)
	local card=item.card
	item.card,item.fill,item.hovered=nil,nil,false
	if not card then return end
	if animate and item.window.speed>0 and item.options.Animate~=false then
		card.Interactable=false
		card.Active=false
		local t=item.window.speed*.82
		fade(card.Face,t,false)
		move(card.Face,t,{Position=px(-10,-16)})
		task.delay(t,function() card:Destroy() end)
	else card:Destroy() end
end

local function finish(item,reason,animate)
	item.closed=true
	unmount(item,animate)
	if item.options.Closed then task.defer(item.options.Closed,reason,item) end
end

function Window:ClearNotifications()
	for _,item in ipairs(self.queue) do finish(item,self.dead and "destroy" or "clear",false) end
	table.clear(self.queue)
end

local function measure(item,width,available)
	local o=item.options
	local compact=o.Compact
	local padding=compact and 11 or 15
	local glyph=math.clamp(o.IconSize or (compact and 16 or 19),12,26)
	local tile=glyph+(compact and 10 or 15)
	local left=padding+(o.Icon~=false and tile+(compact and 9 or 12) or 0)
	local right=o.Closable==false and padding or 36
	local span=math.max(20,width-left-right)
	local ts=math.clamp(o.TitleSize or (compact and 15 or 17),12,24)
	local ms=math.clamp(o.MessageSize or (compact and 13 or 15),11,22)
	local titleHeight=item.title~="" and ts+5 or 0
	local messageHeight=0
	if item.message~="" then
		local service=game:GetService("TextService")
		local bounds=service:GetTextSize(plain(item.message),ms,regular,Vector2.new(span,4096))
		local line=service:GetTextSize("Ag",ms,regular,Vector2.new(500,100)).Y
		messageHeight=math.min(math.max(1,math.round(bounds.Y/math.max(1,line))),math.clamp(math.floor(o.Lines or 3),1,6))*(ms+3)
	end
	local body=math.max(o.Icon~=false and tile or 0,titleHeight+messageHeight+(titleHeight>0 and messageHeight>0 and 3 or 0),ts+5)
	local actions=o.Actions and #o.Actions>0
	local bar=o.Progress or (o.Timer~=false and item.duration>0)
	local height=padding*2+body+(actions and 41 or 0)+(bar and 8 or 0)
	if height>available and messageHeight>0 then
		local reduction=math.min(messageHeight,math.ceil((height-available)/(ms+3))*(ms+3))
		messageHeight-=reduction
		local shorter=math.max(o.Icon~=false and tile or 0,titleHeight+messageHeight+(titleHeight>0 and messageHeight>0 and 3 or 0),ts+5)
		height-=body-shorter
		body=shorter
	end
	return {width=width,height=height,available=available,pad=padding,left=left,span=span,ts=ts,ms=ms,glyph=glyph,tile=tile,
		title=titleHeight,message=messageHeight,body=body,actions=actions,bar=bar}
end

function Window:_mount(item,m,enter)
	local o=item.options
	local theme=kinds[item.kind]
	local color=o.Color or theme[1]
	local dark=o.Theme=="Dark"
	local bg=o.Background or (dark and hex("192236") or hex("FCFDFF"))
	local fg=o.TitleColor or (dark and white or ink)
	local dim=o.MessageColor or (dark and hex("C2CDE3") or hex("495A76"))
	local radius=math.clamp(o.Radius or 16,0,32)
	local card=box(self.tray,"Notice"..item.id,px(0,0),px(m.width,m.height))
	item.card=card
	card.Active=true
	card:SetAttribute("Kind",item.kind)
	local face=box(card,"Face",px(-10,-10),u(1,20,1,20))
	if o.Shadow~=false then
		for i=1,4 do
			local shadow=box(face,"Shadow",px(10-i,13-i),u(1,-20+2*i,1,-20+2*i),hex("0A1938"),radius+i)
			shadow.BackgroundTransparency=.959+i*.006
		end
	end
	local panel=box(face,"Surface",px(10,10),px(m.width,m.height),bg,radius)
	panel.BackgroundTransparency=math.clamp(o.Transparency or 0,0,1)
	if o.Border~=false then stroke(panel,o.BorderColor or (dark and white or hex("9BADCB")),o.BorderColor and .1 or .78,1) end
	local top=m.pad
	if o.Icon~=false then
		local tile=box(panel,"IconTile",px(m.pad,top),px(m.tile,m.tile),color:Lerp(bg,dark and .71 or .89),math.min(radius,11))
		local tone=dark and color:Lerp(white,.48) or color
		icon(tile,o.Icon or theme[2],pct(.5,.5),m.glyph,tone)
	end
	local ty=top+math.floor((m.body-m.title-m.message-(m.title>0 and m.message>0 and 3 or 0))/2)
	text(panel,"Title",item.title,px(m.left,ty),px(m.span,m.title),m.ts,fg,bold)
	local msg=text(panel,"Message",item.message,px(m.left,ty+m.title+(m.title>0 and 3 or 0)),px(m.span,m.message),m.ms,dim,regular)
	msg.TextWrapped=true
	msg.TextYAlignment=Enum.TextYAlignment.Top
	if o.Closable~=false then
		local close=button(panel,"Close",u(1,-36,0,math.max(3,top-5)),px(31,31),dim,10)
		close.BackgroundTransparency=1
		hover(close,.9)
		icon(close,"close",pct(.5,.5),14,dim)
		onActivate(close,function() item:Close("dismiss") end)
	end
	if m.actions then
		local width=(m.width-2*m.pad-8*(#o.Actions-1))/#o.Actions
		for i,a in ipairs(o.Actions) do
			local primary=i==1
			local tint=primary and color or dim
			local b=button(panel,"Action"..i,px(m.pad+(i-1)*(width+8),top+m.body+10),px(width,31),tint,9)
			b.BackgroundTransparency=primary and .87 or .92
			hover(b,.78)
			text(b,"Label",a.Label,px(5,0),u(1,-10,1,0),14,dark and tint:Lerp(white,.55) or tint,bold,Enum.TextXAlignment.Center)
			onActivate(b,function()
				if item.closed or item.card~=card then return end
				if a.Close~=false then item:Close("action") end
				if a.Activated then a.Activated(item) end
			end)
		end
	end
	if m.bar then
		local track=box(panel,"Track",px(m.pad,m.height-10),px(m.width-2*m.pad,3),color,3)
		track.BackgroundTransparency=.86
		local amount=o.Progress or item.remaining/item.duration
		item.fill=box(track,"Fill",px(0,0),pct(math.clamp(amount,0,1),1),color,3)
	end
	if o.PauseOnHover~=false then
		card.MouseEnter:Connect(function()
			if item.card==card then item.hovered=true stop(item) end
		end)
		card.MouseLeave:Connect(function()
			if item.card==card then item.hovered=false start(item) end
		end)
	end
	if enter and self.speed>0 and o.Animate~=false then
		fade(face,self.speed,true)
		face.Position=px(-10,self.bottomNotice and 6 or -26)
		move(face,self.speed*1.4,{Position=px(-10,-10)})
	end
	start(item)
end

function Window:_placeNotices()
	if self.dead or not self.tray then return end
	local size=self.safe.AbsoluteSize
	local cfg=self.noticeDefaults
	local zoom=size.X<600 and .94 or math.clamp(size.X/965,.85,1)
	self.toastScale.Scale=zoom
	local margin=math.clamp(cfg.Margin or 14,0,60)
	local gap=math.clamp(cfg.Gap or 10,0,32)
	local width=math.floor(math.min(math.clamp(cfg.Width or 330,180,560),math.max(120,(size.X-2*margin)/zoom)))
	local anchor=anchors[cfg.Position]
	local bottom=self.bottomNotice
	local left=(size.X-width*zoom)*anchor+margin*(1-anchor*2)
	local edge=margin
	local wm=self.watermark
	if wm and wm.Frame.Visible then
		local pos=wm.Frame.AbsolutePosition-self.safe.AbsolutePosition
		local dim=wm.Frame.AbsoluteSize
		local distance=bottom and size.Y-pos.Y-dim.Y or pos.Y
		if pos.X+dim.X>left and pos.X<left+width*zoom and distance<margin+56 and distance+dim.Y+110<size.Y then
			edge=math.max(edge,distance+dim.Y+gap)
		end
	end
	if cfg.AvoidHeader~=false and not bottom and self.frame.Visible and not self.mini then
		local pos=self.frame.AbsolutePosition-self.safe.AbsolutePosition
		local sizeX=self.frame.AbsoluteSize.X
		local safeY=pos.Y+58*self.scale.Scale
		if pos.X+sizeX>left and pos.X<left+width*zoom and pos.Y<edge+30 and safeY+145<size.Y then
			edge=math.max(edge,safeY)
		end
	end
	local available=math.floor((size.Y-edge-margin)/zoom)
	self.tray.Size=px(width,0)
	self.tray.AnchorPoint=Vector2.zero
	self.tray.Position=px(left,bottom and size.Y-edge or edge)
	local limit=self.maxNotices
	if size.X<600 or size.Y<330 then limit=math.min(limit,2) end
	local y=0
	for i,item in ipairs(self.queue) do
		local m
		if i<=limit then
			if not item.layout or item.layout.width~=width or item.layout.available~=available then item.layout=measure(item,width,available) end
			m=item.layout
			if i>1 and (y+m.height)*zoom>size.Y-edge-margin then limit=i-1 end
		end
		if i>limit then
			if not item.card then break end
			unmount(item,false)
		else
			local pos=px(0,bottom and -y-m.height or y)
			if not item.card or item.mounted~=m then
				local enter=not item.card
				if item.card then unmount(item,false) end
				self:_mount(item,m,enter)
				item.mounted=m
				item.card.Position=pos
			elseif item.target~=pos then
				move(item.card,item.options.Animate==false and 0 or self.speed,{Position=pos})
			end
			item.target=pos
			y+=m.height+gap
		end
	end
end

local function configure(item,o,reset)
	local kind=o.Type or "success"
	local duration=o.Duration or 3
	if duration~=0 then duration=math.clamp(duration,.25,120) end
	item.kind,item.options=kind,o
	item.title,item.message=o.Title or kinds[kind][3],o.Message or ""
	if reset or duration~=item.duration then item.remaining=duration end
	item.duration=duration
	item.layout=nil
end

function Window:Notify(options)
	assert(not self.dead,"Window was destroyed")
	if type(options)=="string" then options={Message=options} end
	if options.Key~=nil then
		for _,existing in ipairs(self.queue) do
			if existing.key==options.Key then return existing:Update(options,true) end
		end
	end
	local win=self
	self.version+=1
	local item={id=self.version,key=options.Key,window=self,overrides=table.clone(options)}
	configure(item,checked(merged(self.noticeDefaults,options)),true)
	function item:Close(reason)
		if self.closed then return end
		finish(self,reason or "manual",true)
		local at=table.find(win.queue,self)
		if at then table.remove(win.queue,at) end
		win:_placeNotices()
	end
	function item:_syncTimer() stop(self) start(self) end
	function item:Pause()
		if not self.closed then self.paused=true stop(self) end
		return self
	end
	function item:Resume()
		self.paused=false
		start(self)
		return self
	end
	function item:Update(patch,restart)
		if self.closed then return self end
		local overrides=merged(self.overrides,patch)
		local o=checked(merged(win.noticeDefaults,overrides))
		stop(self)
		self.overrides=overrides
		configure(self,o,restart or patch.Duration~=nil)
		win:_placeNotices()
		return self
	end
	function item:SetProgress(amount)
		if self.closed then return self end
		if amount==false or not self.options.Progress then return self:Update({Progress=amount}) end
		local ratio=math.clamp(amount,0,1)
		self.overrides.Progress,self.options.Progress=ratio,ratio
		if self.fill then move(self.fill,self.options.Animate==false and 0 or win.speed,{Size=pct(ratio,1)}) end
		return self
	end
	table.insert(self.queue,item)
	if #self.queue<=self.maxNotices then self:_placeNotices() end
	return item
end

function Window:NotificationCount()
	local visible=0
	for _,item in ipairs(self.queue) do
		if not item.card then break end
		visible+=1
	end
	return #self.queue,visible
end

function Window:SetNotifications(patch)
	local cfg=checked(merged(self.noticeDefaults or {},patch))
	self.noticeDefaults=cfg
	self.maxNotices=math.clamp(math.floor(cfg.MaxVisible or 3),1,6)
	self.bottomNotice=cfg.Position:sub(1,6)=="Bottom"
	for _,item in ipairs(self.queue) do
		stop(item)
		configure(item,merged(cfg,item.overrides),false)
	end
	self:_placeNotices()
	return self
end

function Window:SetNotificationPosition(position)
	if type(position)=="boolean" then position=position and "BottomRight" or "TopRight" end
	return self:SetNotifications({Position=position})
end
-- @endstudio

-- @studio Navigation Window,Page,plain,captionWidth,move,px,pct,u,full,center,box,button,text,icon,new,stroke,scroll,hover,readable,ink,muted,subtle,glass,line,white,bold,medium,corner,typeSize
local TabGroup={}
TabGroup.__index=TabGroup

local function newGroup(window,title)
	return setmetatable({window=window,title=title,pages={}},TabGroup)
end

function Window:TabGroup(title)
	assert(type(title)=="string" and plain(title):find("%S"),"Expected a tab group name")
	for _,group in ipairs(self.tabGroups) do
		if group.title==title then return group end
	end
	local group=newGroup(self,title)
	table.insert(self.tabGroups,group)
	self.groupNames[title]=group
	return group
end

function TabGroup:Tab(title,opts)
	return self.window:Tab(title,self,opts)
end

function TabGroup:Select()
	local page=self.last or self.pages[1]
	if page then page:Select() end
	return page
end

function Window:_tabGroup(group)
	if group==nil then return self.ungrouped end
	if type(group)=="string" then return self:TabGroup(group) end
	assert(getmetatable(group)==TabGroup and group.window==self,"Expected a tab group from this window")
	return group
end

local inputService=game:GetService("UserInputService")
local frames=game:GetService("RunService")
local function ordered(group,all)
	if group.isPins then return table.clone(group.pages) end
	local pages={}
	for _,p in ipairs(group.pages) do
		if all or not p.pinned then table.insert(pages,p) end
	end
	table.sort(pages,function(a,b)
		local i,j=a.options.Order or a.index,b.options.Order or b.index
		if i==j then return a.index<b.index end
		return i<j
	end)
	return pages
end

local function sections(win)
	local groups={win.pins}
	for _,group in ipairs(win.tabGroups) do table.insert(groups,group) end
	table.insert(groups,win.ungrouped)
	return groups
end

local function stripPages(win,group)
	local pages=table.clone(win.pins.pages)
	for _,p in ipairs(ordered(group)) do table.insert(pages,p) end
	return pages
end

local function changeGroup(page,group)
	local old=page.tabGroup
	if old==group then return end
	table.remove(old.pages,table.find(old.pages,page))
	if old.last==page then old.last=nil end
	local i=#group.pages+1
	while i>1 and group.pages[i-1].index>page.index do i-=1 end
	table.insert(group.pages,i,page)
	page.tabGroup=group
	if page.window.current==page then group.last=page end
end

local function pin(page,on,at)
	local list=page.window.pins.pages
	local old=table.find(list,page)
	if old then table.remove(list,old) end
	page.pinned=on
	if on then table.insert(list,math.clamp(at or #list+1,1,#list+1),page) end
end

function Window:_tabsChanged(why,page)
	self:_dismissPopup()
	self:_layoutTabs(true)
	if self.navigation.Changed then self.navigation.Changed(why,page) end
end

function Window:SetSidebarCollapsed(on)
	if self.navigation.Collapsed==(on==true) then return self end
	self:_dismissPopup()
	self.navigation.Collapsed=on==true
	self:_layout()
	if self.sidebar and not self.forcedRail and self.speed>0 then
		local target=self.deck.Position
		local dir=(self.navigation.Position=="Right" and -1 or 1)*(on and 1 or -1)
		self.deck.Position=target+px(12*dir,0)
		move(self.deck,self.speed,{Position=target})
	end
	if self.navigation.Changed then self.navigation.Changed("Collapsed") end
	return self
end

function Window:IsSidebarCollapsed() return self.navigation.Collapsed end
function Window:IsIconRail() return self.iconRail==true end
function Page:IsPinned() return self.pinned==true end

function Page:SetPinned(on)
	if self:IsPinned()==(on==true) then return self end
	local win=self.window
	pin(self,on==true)
	local target=self.pinned and win.pins or self.tabGroup
	target.folded=false
	win:_tabsChanged("Pinned",self)
	if self.pinned then
		win.pins.last=self
		if #win.pins.pages==1 then move(win.nav,win.speed,{CanvasPosition=Vector2.zero})
		else win:_revealTab(self,win.speed) end
	elseif self==win.current then win:_revealCurrent(win.speed) end
	return self
end

function Page:SetTabGroup(group)
	local win=self.window
	group=win:_tabGroup(group)
	if self.tabGroup==group then return self end
	changeGroup(self,group)
	if self==win.current then group.folded=false end
	win:_tabsChanged("Group",self)
	return self
end

-- Reorder within the displayed list. Pins retain their position in the home group.
local function relocate(page,group,at)
	local win=page.window
	if group.isPins then
		pin(page,true,at)
	else
		if page.pinned then pin(page,false) end
		changeGroup(page,group)
		local all=ordered(group,true)
		table.remove(all,table.find(all,page))
		local index,visible=#all+1,0
		for i,p in ipairs(all) do
			if not p.pinned then
				visible+=1
				if visible==at then index=i break end
			end
		end
		table.insert(all,index,page)
		for i,p in ipairs(all) do p.options.Order=i end
	end
	group.folded=false
	win:_tabsChanged("Move",page)
end

function Page:MoveTo(index)
	local group=self.pinned and self.window.pins or self.tabGroup
	local pages=ordered(group)
	local to=math.clamp(math.floor(index),1,#pages)
	if pages[to]~=self then
		relocate(self,group,to)
		self.window:_revealTab(self,self.window.speed)
	end
	return self
end

local function tabData(page)
	local o=page.options
	return {Title=page.title,Icon=o.Icon or false,Badge=o.Badge and tostring(o.Badge) or false,
		Accent=o.Accent and o.Accent:ToHex() or false,Order=o.Order or false,
		Group=page.tabGroup==page.window.ungrouped and "" or page.tabGroup.title}
end

local function equalLayout(a,b)
	if type(a)~="table" or type(b)~="table" then return a==b end
	for k,v in pairs(a) do if not equalLayout(v,b[k]) then return false end end
	for k in pairs(b) do if a[k]==nil then return false end end
	return true
end

function Window:GetTabLayout()
	local data={Collapsed=self.navigation.Collapsed,Pages={},Pins={}}
	for _,page in ipairs(self.pages) do
		local live=tabData(page)
		if not equalLayout(live,page.original) then data.Pages[page.tabId]=live end
	end
	for _,page in ipairs(self.pins.pages) do table.insert(data.Pins,page.tabId) end
	return data
end

local function validateLayout(win,data)
	assert(type(data)=="table" and type(data.Collapsed)=="boolean" and type(data.Pages)=="table" and type(data.Pins)=="table","Invalid tab layout")
	local seen={}
	for k,id in pairs(data.Pins) do
		assert(type(k)=="number" and k%1==0 and k>=1 and k<=#data.Pins and win.byTabId[id] and not seen[id],"Invalid pin")
		seen[id]=true
	end
	for id,v in pairs(data.Pages) do
		assert(win.byTabId[id] and type(v)=="table" and type(v.Title)=="string" and plain(v.Title):find("%S"))
		assert(v.Icon==false or type(v.Icon)=="string" or type(v.Icon)=="number")
		assert(v.Badge==false or type(v.Badge)=="string")
		assert(v.Accent==false or (type(v.Accent)=="string" and v.Accent:match("^%x%x%x%x%x%x$")))
		assert(v.Order==false or (type(v.Order)=="number" and math.abs(v.Order)<math.huge))
		assert(v.Group=="" or win.groupNames[v.Group],"Unknown tab group")
	end
	return data
end

function Window:SetTabLayout(data)
	validateLayout(self,data)
	self:_dismissPopup()
	self.navigation.Collapsed=data.Collapsed
	table.clear(self.pins.pages)
	for _,page in ipairs(self.pages) do
		local v=data.Pages[page.tabId] or page.original
		local group=self.groupNames[v.Group] or self.ungrouped
		changeGroup(page,group)
		page.pinned=false
		page:Configure({Title=v.Title,Icon=v.Icon,Badge=v.Badge,Order=v.Order,Accent=v.Accent and Color3.fromHex(v.Accent)},true)
	end
	for _,id in ipairs(data.Pins) do pin(self.byTabId[id],true) end
	for _,g in ipairs(sections(self)) do g.folded=false end
	self:_layout()
	if self.navigation.Changed then self.navigation.Changed("Layout") end
	return self
end

function Window:ResetTabLayout()
	return self:SetTabLayout(self.initialLayout)
end

function Window:_bindTabLayout(flag)
	self.initialLayout={Collapsed=self.navigation.Collapsed,Pages={},Pins={}}
	if not flag then return end
	assert(type(flag)=="string" and #flag>0 and not self.flags[flag],"Invalid tab layout flag")
	local setting={layoutLabel="标签布局",default=self.initialLayout,tabLayout=true,equals=equalLayout}
	local win=self
	function setting:Get() return win:GetTabLayout() end
	function setting:_normalize(data) return validateLayout(win,data) end
	function setting:Set(data) win:SetTabLayout(data) end
	self.flags[flag]=setting
	table.insert(self.flagOrder,flag)
end

-- Changes in the editor are only applied on Save.
local function editIconText(id)
	if not id then return "" end
	local name=tostring(id)
	return name:match("^rbxassetid://(%d+)$") or name:match("^%d+$") or ""
end

function Page:Edit()
	local win=self.window
	if win.dead or #win.layers>0 or not win.navigation.Editable then return end
	win:_dismiss()
	local o=self.options
	local glyph=o.Icon or false
	local title,badge,asset,color,validation
	return win:Dialog({Title="编辑标签",Icon="edit",Width=460,ContentHeight=258,ConfirmText="保存",
		Render=function(body)
			validation=text(body,"NameLabel","显示名称",px(5,0),u(.66,0,0,23),15,muted,bold)
			text(body,"BadgeLabel","角标",u(.66,4,0,0),u(.34,-5,0,23),15,muted,bold)
			title=win:_tabField(body,"TitleInput",px(4,26),u(.66,-10,0,39),self.title,"标签名称")
			badge=win:_tabField(body,"BadgeInput",u(.66,3,0,26),u(.34,-9,0,39),o.Badge and tostring(o.Badge) or "","无")
			text(body,"GlyphLabel","图标",px(5,77),u(.42,-5,0,27),15,muted,bold)
			asset=win:_tabField(body,"ImageId",u(.42,1,0,74),u(.58,-7,0,32),editIconText(glyph),"或输入图片 ID")
			local choices={"star","window","grid","compass","bell","cube","palette","spark","key","eye","chart","sliders","list","person","sound","stack","bookmark",false}
			if glyph and editIconText(glyph)=="" and not table.find(choices,glyph) then choices[1]=glyph end
			local icons={}
			local function paintIcons()
				for _,part in ipairs(icons) do
					local on=part.id==glyph and asset.Text==""
					part.b.BackgroundColor3=on and win.accent or white
					part.tint(on and readable(win.accent) or muted)
				end
			end
			for i,id in ipairs(choices) do
				local b=button(body,"Icon"..i,u((i-1)%9/9,3,0,111+math.floor((i-1)/9)*37),u(1/9,-6,0,33),white,9)
				local _,tint=icon(b,id or "minus",pct(.5,.5),18,muted)
				table.insert(icons,{b=b,id=id,tint=tint})
				b.Activated:Connect(function() glyph=id asset.Text="" paintIcons() end)
			end
			if editIconText(glyph)~="" then glyph=false end
			asset:GetPropertyChangedSignal("Text"):Connect(paintIcons)
			paintIcons()
			text(body,"ColorLabel","强调色",px(5,188),u(.42,-5,0,27),15,muted,bold)
			color=win:_tabField(body,"Hex",u(.42,1,0,185),u(.58,-7,0,32),o.Accent and "#"..o.Accent:ToHex():upper() or "","跟随主题或输入 HEX")
			local colors={false,"235DF3","7047EB","AE35C5","DA2766","DC4232","C55708","008263","087CBD"}
			local checks={}
			local function paintColors()
				local hex=color.Text:upper():gsub("^#","")
				for i,check in ipairs(checks) do check.Visible=i~=1 and colors[i]==hex end
			end
			for i,code in ipairs(colors) do
				local c=code and Color3.fromHex(code) or white
				local b=button(body,"Swatch"..i,u((i-1)/9,4,0,222),u(1/9,-8,0,32),c,10)
				checks[i]=icon(b,"check",pct(.5,.5),17,readable(c))
				if i==1 then
					local reset=icon(b,"reset",pct(.5,.5),16,win.accent)
					reset.Name="Inherit"
					stroke(b,line,.35)
				end
				b.Activated:Connect(function() color.Text=code and "#"..code or "" end)
			end
			color:GetPropertyChangedSignal("Text"):Connect(paintColors)
			for _,field in ipairs({title,asset,color}) do
				field:GetPropertyChangedSignal("Text"):Connect(function()
					validation.Text,validation.TextColor3="显示名称",muted
				end)
			end
			paintColors()
		end,
		Confirmed=function()
			local function errorAt(message,field)
				validation.Text,validation.TextColor3=message,Color3.fromHex("BD203F")
				field:CaptureFocus()
				return false
			end
			local id=asset.Text:match("^%s*(.-)%s*$"):gsub("^rbxassetid://","")
			local code=color.Text:match("^%s*(.-)%s*$"):gsub("^#","")
			if not plain(title.Text):find("%S") then return errorAt("请输入标签名称",title) end
			if id~="" and (not id:match("^%d+$") or #id>20 or tonumber(id)==0) then return errorAt("请输入有效的图片 ID",asset) end
			if code~="" and not code:match("^%x%x%x%x%x%x$") then return errorAt("请输入六位色值",color) end
			self:Configure({Title=title.Text,Badge=badge.Text~="" and badge.Text or false,
				Icon=id~="" and "rbxassetid://"..id or glyph,Accent=code~="" and Color3.fromHex(code) or false})
		end})
end

function Window:_chooseTabGroup(page)
	local items={}
	for _,g in ipairs(sections(self)) do
		if g.isPins then continue end
		local current=g==page.tabGroup
		table.insert(items,{Label=g.title,Icon=current and "check" or "stack",Disabled=current,
			Activated=function()
				page:SetTabGroup(g)
				if page==self.current then self:_revealCurrent(self.speed) end
			end})
	end
	self:Menu({Title="移至分组",Icon="stack",Items=items})
end

function Window:_tabMenu(page)
	if self.dead or self.mini or #self.layers>0 then return end
	self:_dismiss()
	local o=self.navigation
	local items={}
	local function add(id,name,symbol,fn,disabled)
		table.insert(items,{id=id,name=name,symbol=symbol,fn=fn,disabled=disabled})
	end
	if o.Pinnable then
		add("Pin",page.pinned and "取消置顶" or "置顶标签","pin",function() page:SetPinned(not page.pinned) end)
	end
	if o.Editable then add("Edit","编辑名称、图标和颜色","edit",function() page:Edit() end) end
	if o.Reorderable then
		if #self.tabGroups>0 then add("MoveGroup","移至分组","stack",function() self:_chooseTabGroup(page) end) end
		local pages=ordered(page.pinned and self.pins or page.tabGroup)
		local i=table.find(pages,page)
		add("Earlier","向前移动","left",function() page:MoveTo(i-1) end,i==1)
		add("Later","向后移动","right",function() page:MoveTo(i+1) end,i==#pages)
	end
	if #items==0 then return end
	local shield=button(self.safe,"TabMenu",px(0,0),full,ink)
	self.popup=shield
	shield.BackgroundTransparency,shield.ZIndex=.92,24
	shield.Activated:Connect(function() self:_dismissPopup() end)
	local height=46+43*#items
	local scale=math.min(self.scale.Scale,self.safe.AbsoluteSize.Y/(height+16))
	local bounds=self.safe.AbsoluteSize/scale
	local width=math.min(246,bounds.X-16)
	local origin=(page.nav.AbsolutePosition-self.safe.AbsolutePosition)/scale
	local extent=page.nav.AbsoluteSize/scale
	local x=origin.X+extent.X/2-width/2
	local y=origin.Y+extent.Y+5
	if self.sidebar then
		x=self.navigation.Position=="Right" and origin.X-width-8 or origin.X+extent.X+8
		y=origin.Y
	elseif y+height>bounds.Y then y=origin.Y-height-5 end
	x=math.clamp(x,8,math.max(8,bounds.X-width-8))
	y=math.clamp(y,8,math.max(8,bounds.Y-height-8))
	local menu=box(shield,"Panel",px(x*scale,y*scale),px(width,height),glass,16)
	menu.Active=true
	new("UIScale",menu,{Scale=scale})
	stroke(menu,white,.12,1.3)
	text(menu,"Title",page.title,px(16,0),u(1,-30,0,40),16,ink,bold)
	for i,item in ipairs(items) do
		local b=button(menu,item.id,px(7,40+(i-1)*43),u(1,-14,0,40),white,10)
		local c=item.disabled and line or muted
		icon(b,item.symbol,u(0,22,.5,0),18,item.disabled and line or self.accent)
		text(b,"Label",item.name,px(42,0),u(1,-50,1,0),16,c,medium)
		b.Interactable=not item.disabled
		if not item.disabled then
			hover(b,.5)
			b.Activated:Connect(function()
				if self.popup~=shield then return end
				self:_dismissPopup()
				item.fn()
			end)
		end
	end
end

function Window:_hideTabHint()
	self.hintPage=nil
	if self.tabHint then self.tabHint.Visible=false end
end

function Window:_showTabHint(page)
	if not self.iconRail or not self.navigation.Tooltips or inputService.PreferredInput==Enum.PreferredInput.Touch then return end
	if self.tipSession then self:HideTooltip(true) end
	self.hintPage=page
	task.delay(.14,function()
		if self.dead or self.hintPage~=page or self.tabGesture or self.popup or #self.layers>0 or not self.iconRail then return end
		local b=page.nav
		local scale=self.scale.Scale
		local bounds=self.safe.AbsoluteSize/scale
		local pos=(b.AbsolutePosition-self.safe.AbsolutePosition)/scale
		local size=b.AbsoluteSize/scale
		local label=(self.grouped and plain(page.tabGroup.title).."  /  " or "")..plain(page.title)
		if page.pinned then label="置顶  ·  "..label end
		local w=math.min(300,captionWidth(label,16)+28)
		local x=self.navigation.Position=="Right" and pos.X-w-12 or pos.X+size.X+12
		local tip=self.tabHint
		tip.Size=px(w,36)
		tip.Position=px(math.clamp(x,4,bounds.X-w-4)*scale,(pos.Y+size.Y/2-18)*scale)
		tip.UIScale.Scale=scale
		tip.Title.Text=label
		tip.Visible=true
	end)
end

-- A tap selects, a swipe scrolls. Touch reorder only starts after a stationary hold.
function Window:_stopTabGesture(commit)
	local g=self.tabGesture
	if not g then return end
	self.tabGesture=nil
	for _,signal in ipairs(g.signals) do signal:Disconnect() end
	if g.ghost then g.ghost:Destroy() end
	if g.marker then g.marker:Destroy() end
	if self.dead then return end
	if g.armed then self.nav.ScrollingEnabled=g.scrolling end
	if g.armed or g.moved then
		self.suppressTab=g.input
		task.defer(function() if self.suppressTab==g.input then self.suppressTab=nil end end)
		self.skipClick=g.page
		task.delay(.15,function() if self.skipClick==g.page then self.skipClick=nil end end)
	end
	if not commit then return end
	if g.drag and g.target then
		local bucket=g.page.pinned and self.pins or g.page.tabGroup
		local old=table.find(ordered(bucket),g.page)
		if g.target~=bucket or old~=g.slot then
			relocate(g.page,g.target,g.slot)
			if g.page==self.current then self:_revealCurrent(self.speed) end
		end
	elseif g.touch and g.armed and not g.moved then
		self:_tabMenu(g.page)
	end
end

function Window:_dragTab(g,dt)
	local nav=self.nav
	local scale=self.scale.Scale
	local pos=g.point-nav.AbsolutePosition
	local bounds=nav.AbsoluteWindowSize
	local vertical=self.sidebar
	local axis=vertical and pos.Y or pos.X
	local length=vertical and bounds.Y or bounds.X
	local width=vertical and bounds.X or bounds.Y
	local across=vertical and pos.X or pos.Y
	local inside=across>=-24 and across<=width+24 and axis>=-24 and axis<=length+24
	local localPoint=g.point-self.safe.AbsolutePosition
	local space=self.safe.AbsoluteSize
	g.ghost.Position=px(math.clamp(localPoint.X-76*scale,4,space.X-156*scale),math.clamp(localPoint.Y-(g.touch and 62 or 48)*scale,4,space.Y-42*scale))
	g.target=nil
	g.marker.Visible=false
	if not inside or not g.drag then return end
	local edge=math.min(30,length*.19)
	local speed=math.clamp((axis-(length-edge))/edge,0,1)-math.clamp((edge-axis)/edge,0,1)
	if speed~=0 and dt>0 then
		local scroll=vertical and nav.CanvasPosition.Y or nav.CanvasPosition.X
		local total=vertical and nav.AbsoluteCanvasSize.Y or nav.AbsoluteCanvasSize.X
		scroll=math.clamp(scroll+speed*dt*460,0,math.max(0,total-length))
		nav.CanvasPosition=vertical and Vector2.new(0,scroll) or Vector2.new(scroll,0)
	end
	local point=(axis+(vertical and nav.CanvasPosition.Y or nav.CanvasPosition.X))/scale
	local hit,dist
	for _,p in ipairs(self.pages) do
		if not p.nav.Visible then continue end
		local b=p.nav
		local mid=vertical and b.Position.Y.Offset+b.Size.Y.Offset/2 or b.Position.X.Offset+b.Size.X.Offset/2
		local d=math.abs(point-mid)
		if not dist or d<dist then hit,dist=p,d end
	end
	if not hit then return end
	local group=hit.pinned and self.pins or hit.tabGroup
	local source=g.page.pinned and self.pins or g.page.tabGroup
	if group.isPins~=source.isPins and (group.isPins or source.isPins) and not self.navigation.Pinnable then return end
	local b=hit.nav
	local start=vertical and b.Position.Y.Offset or b.Position.X.Offset
	local step=vertical and b.Size.Y.Offset or b.Size.X.Offset
	local after=point>start+step/2
	local pages=ordered(group)
	local i=table.find(pages,hit)
	local from=table.find(pages,g.page)
	if from and math.abs(point-start-step/2)<step*.25 then after=i>from end
	local slot=i+(after and 1 or 0)
	if from and from<slot then slot-=1 end
	g.target,g.slot=group,slot
	local anchor=after and start+step+1 or start-2
	g.marker.Position=vertical and px(5,anchor) or px(anchor,4)
	g.marker.Size=vertical and u(1,-12,0,3) or u(0,3,1,-8)
	g.marker.Visible=true
	if group~=source then
		g.ghost.Title.Text=group.isPins and "置顶标签" or "移到 "..plain(group.title)
	else g.ghost.Title.Text=plain(g.page.title) end
end

function Window:_startTabGesture(page,input)
	local kind=input.UserInputType
	if kind==Enum.UserInputType.MouseButton2 then self:_tabMenu(page) return end
	local touch=kind==Enum.UserInputType.Touch
	if not touch and kind~=Enum.UserInputType.MouseButton1 then return end
	if self.tabGesture or self.dead or self.popup or #self.layers>0 then return end
	self:_hideTabHint()
	self.skipClick=nil
	if not self.navigation.Reorderable and not (touch and (self.navigation.Editable or self.navigation.Pinnable)) then return end
	local pos=Vector2.new(input.Position.X,input.Position.Y)
	local g={input=input,page=page,touch=touch,start=pos,point=pos,signals={}}
	self.tabGesture=g
	local function connect(signal,fn) table.insert(g.signals,signal:Connect(fn)) end
	local function arm()
		if self.tabGesture~=g or self.dead or g.armed then return end
		g.armed=true
		g.scrolling=self.nav.ScrollingEnabled
		self.nav.ScrollingEnabled=false
		move(self.nav,0,{CanvasPosition=self.nav.CanvasPosition})
		local ghost=box(self.safe,"TabDrag",px(0,0),px(152,38),ink,12)
		ghost.ZIndex=41
		new("UIScale",ghost,{Scale=self.scale.Scale})
		icon(ghost,"grip",px(18,19),16,white)
		local title=text(ghost,"Title",plain(page.title),px(34,0),u(1,-39,1,0),16,white,bold)
		title.RichText=false
		g.ghost=ghost
		g.marker=box(self.nav,"DropMarker",px(0,0),px(0,0),self.accent,2)
		g.marker.ZIndex=5
		connect(frames.RenderStepped,function(dt)
			if self.tabGesture==g then self:_dragTab(g,dt) end
		end)
		self:_dragTab(g,0)
	end
	if touch then task.delay(.38,arm) end
	local function update(io)
		g.point=Vector2.new(io.Position.X,io.Position.Y)
		if (g.point-g.start).Magnitude<(touch and 10 or 6) then return end
		g.moved=true
		if touch and not g.armed then self:_stopTabGesture(false) return end
		if not self.navigation.Reorderable then return end
		g.drag=true
		arm()
		self:_dragTab(g,0)
	end
	connect(inputService.InputChanged,function(io)
		if (touch and input==io) or (not touch and io.UserInputType==Enum.UserInputType.MouseMovement) then update(io) end
	end)
	connect(inputService.InputEnded,function(io)
		if (touch and input==io) or (not touch and io.UserInputType==kind) then
			if g.drag then update(io) end
			self:_stopTabGesture(io.UserInputState~=Enum.UserInputState.Cancel)
		end
	end)
	connect(inputService.InputBegan,function(io)
		if io.KeyCode==Enum.KeyCode.Escape or (io.UserInputType==Enum.UserInputType.Touch and io~=input) then self:_stopTabGesture(false) end
	end)
	connect(inputService.WindowFocusReleased,function() self:_stopTabGesture(false) end)
end

local function navOptions(previous,opts)
	local value=table.clone(previous or {Position="Auto",Style="Solid",Height=40,Width=177,Radius=11,Gap=4,FontSize=18,IconSize=19,Icons=true,Badges=true,
		Collapsed=false,CompactWidth=56,Tooltips=true,Reorderable=true,Pinnable=true,Editable=true})
	for k,v in pairs(opts or {}) do value[k]=v end
	assert(table.find({"Auto","Top","Left","Right","Bottom"},value.Position),"Invalid navigation position")
	assert(table.find({"Solid","Soft","Line"},value.Style),"Invalid tab style")
	value.Height=math.clamp(value.Height,34,56)
	value.CompactWidth=math.clamp(value.CompactWidth,52,80)
	value.Gap=math.clamp(value.Gap,0,12)
	value.Width=math.clamp(value.Width,146,264)
	value.Radius=math.clamp(value.Radius,0,value.Height/2)
	value.FontSize=math.clamp(value.FontSize,14,22)
	value.IconSize=math.clamp(value.IconSize,14,24)
	return value
end

function Window:_initTabs(config)
	self.navigation=navOptions(nil,config)
	self.tabGroups={}
	self.ungrouped=newGroup(self,"未分组")
	self.pins=newGroup(self,"置顶")
	self.pins.isPins=true
	self.byTabId,self.groupNames={},{}
	self:_bindTabLayout(self.navigation.LayoutFlag)
	local toggle=button(self.title,"ToggleSidebar",u(0,134,.5,-18),px(36,36),white,11)
	toggle.BackgroundTransparency,toggle.ZIndex=.42,3
	self.sidebarToggle=toggle
	hover(toggle,.04)
	icon(toggle,"panel",pct(.5,.5),20,muted)
	toggle.Activated:Connect(function() self:SetSidebarCollapsed(not self.navigation.Collapsed) end)
	local tip=box(self.safe,"TabHint",px(0,0),px(0,36),ink,10)
	tip.Visible,tip.ZIndex=false,35
	new("UIScale",tip,{Scale=1})
	text(tip,"Title","",px(10,0),u(1,-20,1,0),16,white,medium,Enum.TextXAlignment.Center).RichText=false
	self.tabHint=tip
	self.nav:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self:_hideTabHint() end)

	local overview=button(self.title,"Overview",px(0,0),px(0,36),white,10)
	self.overview=overview
	overview.Visible,overview.BackgroundTransparency,overview.ZIndex=false,1,3
	icon(overview,"down",u(1,-13,.5,0),16,muted)
	hover(overview,.7)
	overview.Activated:Connect(function() self:ShowTabs() end)
	local b=self.allTabs
	local stack,tint=icon(b,"stack",u(0,19,.5,0),18,muted)
	stack.Name="Stack"
	text(b,"GroupName","",px(34,0),u(1,-55,1,0),17,ink,bold)
	self:_bind(function(c) tint(c:Lerp(ink,.3)) end)
end

function Window:SetNavigation(opts)
	self:_stopTabGesture(false)
	self.navigation=navOptions(self.navigation,opts)
	self:_layout()
	return self
end

function Window:_navSpace(size)
	local pos=self.navigation.Position
	if pos=="Left" or pos=="Right" then return true end
	return pos=="Auto" and #self.pages>=14 and size.X>=880 and size.Y>=320
end

local function tabColor(page)
	return page.options.Accent or page.window.accent
end

function Window:_styleTab(page)
	local o=self.navigation
	local b=page.nav
	local size=b.Size.X.Offset
	local badge=b.Badge
	local glyph=page.glyph
	b.Label.Visible=not self.iconRail
	b.Label.TextWrapped=self.sidebar and not self.iconRail
	b.Pin.Visible=page.pinned and not self.sidebar
	b.Fallback.Visible=self.iconRail and not glyph
	if self.iconRail then
		if glyph then
			glyph.Visible=true
			glyph.Position=pct(.5,.5)
			local size=math.clamp(o.IconSize+2,18,math.min(o.Height-8,o.CompactWidth-20))
			if glyph:IsA("Frame") then glyph.Scale.Scale=size/20 else glyph.Size=px(size,size) end
		end
		b.Badge.Visible=false
		b.UICorner.CornerRadius=UDim.new(0,math.min(o.Radius,12))
		page.paint(true)
		return
	end
	local badgeWidth=o.Badges and badge.Text~="" and math.clamp(captionWidth(badge.Text,13)+14,22,54) or 0
	local iconWidth=glyph and o.Icons and o.IconSize+7 or 0
	if size-iconWidth-badgeWidth<math.min(captionWidth(page.title,o.FontSize),52)+17 then badgeWidth=0 end
	local pinWidth=b.Pin.Visible and 16 or 0
	if pinWidth>0 then badgeWidth=0 end
	local space=pinWidth+(badgeWidth>0 and badgeWidth+7 or 0)
	local desired=captionWidth(page.title,o.FontSize)
	local compactSide=self.sidebar and size<146
	local left=self.sidebar and (compactSide and 8 or 12) or math.max(6,math.floor((size-desired-iconWidth-space)/2))
	local right=self.sidebar and (compactSide and 6 or 10) or left
	local width=math.max(1,size-left-right-iconWidth-space)
	if glyph then
		glyph.Visible=iconWidth>0
		if glyph:IsA("Frame") then glyph.Scale.Scale=o.IconSize/20 else glyph.Size=px(o.IconSize,o.IconSize) end
		glyph.Position=u(0,left+o.IconSize/2,.5,0)
	end
	b.Badge.Visible=badgeWidth>0
	b.Pin.Position=u(1,-right-6,.5,0)
	b.Badge.Position=u(1,-right-badgeWidth,.5,-10)
	b.Badge.Size=px(badgeWidth,20)
	b.Label.TextXAlignment=self.sidebar and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
	b.Label.Position=px(left+iconWidth,0)
	b.Label.Size=u(0,width,1,0)
	b.Label.TextSize=compactSide and math.min(o.FontSize,16) or o.FontSize
	if self.sidebar and desired>width then
		-- Reserve the selected font's height before placing the following tabs.
		local bounds=Vector2.new(width,10000)
		local service=game:GetService("TextService")
		local title=plain(page.title)
		local height=math.max(service:GetTextSize(title,b.Label.TextSize,bold,bounds).Y,
			service:GetTextSize(title,b.Label.TextSize,medium,bounds).Y)
		b.Size=px(size,math.max(o.Height,height+12))
	end
	b.UICorner.CornerRadius=UDim.new(0,o.Radius)
	page.paint(true)
end

function Page:Configure(changes,quiet)
	local opts=table.clone(self.options)
	for k,v in pairs(changes) do opts[k]=v end
	assert(type(opts.Title)=="string" and plain(opts.Title):find("%S"),"Tab title required")
	assert(not opts.Accent or typeof(opts.Accent)=="Color3","Expected Color3 accent")
	assert(not opts.Order or type(opts.Order)=="number","Expected numeric tab order")
	self.title=opts.Title
	self.options=opts
	local b=self.nav
	b.Label.Text=self.title
	b.Badge.Text=opts.Badge and tostring(opts.Badge) or ""
	if changes.Icon~=nil or not self.ready then
		if self.glyph then self.glyph:Destroy() end
		self.glyph,self.tint=nil,nil
		if opts.Icon then
			self.glyph,self.tint=icon(b,opts.Icon,pct(0,.5),20,muted)
			if self.glyph:IsA("Frame") then
				new("UIScale",self.glyph,{Name="Scale",Scale=1})
			end
		end
	end
	if self.ready and not quiet then
		if changes.Pinned~=nil then self:SetPinned(changes.Pinned) end
		self.window:_tabsChanged("Edit",self)
	end
	return self
end

function Page:SetIcon(v) return self:Configure({Icon=v or false}) end
function Page:SetBadge(v) return self:Configure({Badge=v or false}) end
function Page:SetTitle(v) return self:Configure({Title=v}) end
function Page:SetOrder(v) return self:Configure({Order=v or false}) end

function Window:Tab(title,group,opts)
	if type(title)=="table" then
		opts=title
		title,group=opts.Title,group or opts.Group
	elseif type(group)=="table" and getmetatable(group)~=TabGroup then
		opts=group
		group=opts.Group
	end
	group=self:_tabGroup(group)
	local page=setmetatable({window=self,tabGroup=group,items={},width=696,index=#self.pages+1,options={Title=title}},Page)
	page.tabId=opts and opts.Id or tostring(page.index)
	assert(type(page.tabId)=="string" and page.tabId~="" and not self.byTabId[page.tabId],"Duplicate or invalid tab Id")
	page.body=scroll(self.deck,"Page"..page.index)
	page.surface=page.body
	page.body.Visible=false
	local b=button(self.nav,"Tab"..page.index,px(0,0),px(100,36),white,12)
	page.nav=b
	b.BackgroundTransparency=1
	local lbl=text(b,"Label",title,px(0,0),full,typeSize.tab,muted,medium,Enum.TextXAlignment.Center)
	local badge=text(b,"Badge","",px(0,0),px(0,20),13,ink,bold,Enum.TextXAlignment.Center)
	badge.BackgroundTransparency=0
	corner(badge,7)
	local fallback,fallbackTint=icon(b,"window",pct(.5,.5),20,muted)
	fallback.Name,fallback.Visible="Fallback",false
	local marker,pinTint=icon(b,"pin",pct(.5,.5),14,muted)
	marker.Name,marker.Visible,marker.Rotation="Pin",false,28
	local over=false
	local function paint(instant)
		local selected=self.current==page
		local color=tabColor(page)
		local on=selected and self.navigation.Style=="Solid"
		local fg=on and readable(color) or (selected and color:Lerp(ink,.25) or muted)
		local t=instant==true and 0 or self.speed
		move(lbl,t,{TextColor3=fg})
		lbl.Font=selected and bold or medium
		move(b,t,{BackgroundTransparency=not selected and over and .42 or 1})
		if page.tint then page.tint(fg) end
		if fallback.Visible then fallbackTint(fg) end
		if marker.Visible then pinTint(fg) end
		badge.BackgroundColor3=on and white or color:Lerp(white,.87)
		badge.TextColor3=color:Lerp(ink,.26)
	end
	page.paint=paint
	page:Configure(opts or {})
	page.ready=true
	self.byTabId[page.tabId]=page
	page.original=tabData(page)
	if page.options.Pinned then
		pin(page,true)
		table.insert(self.initialLayout.Pins,page.tabId)
	end
	b.MouseEnter:Connect(function() over=true paint() self:_showTabHint(page) end)
	b.MouseLeave:Connect(function() over=false paint() if self.hintPage==page then self:_hideTabHint() end end)
	b.InputBegan:Connect(function(input) self:_startTabGesture(page,input) end)
	b.Activated:Connect(function(input)
		local g=self.tabGesture
		if self.skipClick==page or (input and input==self.suppressTab) or (g and (g.armed or g.moved)) or self.popup then return end
		page:Select()
	end)
	table.insert(self.pages,page)
	table.insert(group.pages,page)
	self:_bind(paint)
	self:_layout()
	if not self.current then page:Select() end
	return page
end

function Window:_selection(t)
	local page=self.current
	if not page then return end
	local b=page.nav
	self.thumb.Visible=b.Visible and not self.mini
	local o=self.navigation
	local pos,size=b.Position,b.Size
	local color=tabColor(page)
	if o.Style=="Line" then
		if self.sidebar then
			pos+=px(0,6)
			size=px(4,b.Size.Y.Offset-12)
		else
			pos+=px(6,o.Height-3)
			size=px(math.max(1,size.X.Offset-12),3)
		end
	elseif o.Style=="Soft" then color=color:Lerp(white,.82) end
	self.thumb.UICorner.CornerRadius=UDim.new(0,o.Style=="Line" and 2 or o.Radius)
	move(self.thumb,t,{Position=pos,Size=size,BackgroundColor3=color})
end

function Window:_revealCurrent(duration)
	if self.mini or not self.current or not self.tabWidth or self.arrangingTabs then return end
	local t=duration or 0
	self:_selection(t)
	self:_revealTab(self.current,t)
end

function Window:_revealTab(page,t)
	if self.mini or not self.tabWidth then return end
	local b=page.nav
	if not b.Visible then return end
	local nav=self.nav
	local scale=self.scale.Scale
	if self.sidebar then
		local height=nav.AbsoluteWindowSize.Y
		local at=b.Position.Y.Offset*scale
		local to=nav.CanvasPosition.Y
		if at<to then to=at-38*scale
		elseif at+b.Size.Y.Offset*scale>to+height then to=at+(b.Size.Y.Offset+6)*scale-height end
		move(nav,t,{CanvasPosition=Vector2.new(0,math.clamp(to,0,math.max(0,nav.AbsoluteCanvasSize.Y-height)))})
	else
		local width=nav.AbsoluteWindowSize.X
		local index=table.find(self.visibleTabs,page)
		if not index then return end
		local first=math.clamp(index-1-math.floor((self.visibleCount-1)/2),0,math.max(0,#self.visibleTabs-self.visibleCount))
		local x=math.min(first*self.tabWidth*scale,math.max(0,nav.AbsoluteCanvasSize.X-width))
		move(nav,t,{CanvasPosition=Vector2.new(math.round(x),0)})
	end
end

function Window:_stepTab(delta)
	if not self.current then return end
	local pages=stripPages(self,self.current.tabGroup)
	local i=table.find(pages,self.current)
	pages[(i-1+delta)%#pages+1]:Select()
end

function Window:SelectTab(index)
	local page=assert(self.pages[index],"Unknown tab")
	page:Select()
	return page
end

function Window:ShowTabs()
	self:_dismiss()
	local count=#self.pages
	if count==0 then return end
	local scale=self.scale.Scale
	local size=self.safe.AbsoluteSize/scale
	local w=math.min(494,size.X-24)
	local rows,height={},0
	local grouped=self.grouped or #self.pins.pages>0
	local function section(group)
		local pages=ordered(group)
		local count=#pages
		if count==0 then return end
		local cols=size.X>=580 and 3 or 2
		if grouped then
			-- Fit up to three short titles, then balance the rows within this group.
			local need=108
			for _,page in ipairs(pages) do
				need=math.max(need,captionWidth(page.title,17)+58)
			end
			local capacity=math.clamp(math.floor((w-26)/need),1,3)
			cols=math.ceil(count/math.ceil(count/capacity))
			if height>0 then height+=10 end
		end
		table.insert(rows,{group=group,y=height,cols=cols,pages=pages})
		height+=(grouped and 40 or 0)+math.ceil(count/cols)*52
	end
	for _,group in ipairs(sections(self)) do section(group) end
	local h=math.min(78+height,size.Y-24,self.stacked and 718 or 490)
	local shield=button(self.safe,"TabPicker",px(0,0),full,ink)
	self.popup=shield
	shield.BackgroundTransparency,shield.ZIndex=1,20
	box(shield,"Shade",px(-200,-200),u(1,400,1,400),ink).BackgroundTransparency=.78
	shield.Activated:Connect(function() self:_dismiss() end)
	local sheet=box(shield,"Panel",pct(.5,.5),px(w,h),glass,20)
	sheet.AnchorPoint=center
	sheet.Active=true
	stroke(sheet,white,0,1.5)
	local zoom=new("UIScale",sheet,{Scale=scale*.95})
	move(zoom,self.speed,{Scale=scale},Enum.EasingStyle.Back)
	sheet.Position=u(.5,0,.5,14)
	move(sheet,self.speed,{Position=pct(.5,.5)})
	text(sheet,"Title","全部标签",px(21,0),px(130,60),21,ink,bold)
	local status=grouped and string.format("%d 组  ·  %d 页",#rows,count) or string.format("%02d  /  %02d",self.current.index,count)
	text(sheet,"Count",status,u(1,-192,0,0),px(124,60),16,subtle,bold,Enum.TextXAlignment.Right)
	local close=button(sheet,"Close",u(1,-51,0,13),px(34,34),white,17)
	icon(close,"close",pct(.5,.5),16,muted)
	close.Activated:Connect(function() self:_dismiss() end)
	local list=scroll(sheet,"List")
	list.Size,list.Position=u(1,-26,1,-70),px(13,58)
	local focus=0
	for n,row in ipairs(rows) do
		local section,y,cols=row.group,row.y,row.cols
		local cell=(w-26)/cols
		if grouped then
			local selected=section==(self.current.pinned and self.pins or self.current.tabGroup)
			local tint=selected and self.accent:Lerp(ink,.3) or muted
			local heading=button(list,"Group"..n,px(4,y),u(1,-8,0,40),white,10)
			heading.BackgroundTransparency=1
			hover(heading,.42)
			icon(heading,section.isPins and "pin" or "stack",u(0,15,.5,0),17,tint)
			text(heading,"Title",section.title,px(31,0),u(1,-97,1,0),18,tint,bold)
			text(heading,"Count",#row.pages.." 页",u(1,-67,0,0),u(0,44,1,0),14,subtle,medium,Enum.TextXAlignment.Right)
			icon(heading,"right",u(1,-10,.5,0),14,subtle)
			heading.Activated:Connect(function()
				local last=section.last
				if not last or not table.find(row.pages,last) then last=row.pages[1] end
				last:Select()
			end)
			y+=40
		end
		for j,page in ipairs(row.pages) do
			local active=page==self.current
			local rowY=y+math.floor((j-1)/cols)*52
			if active then focus=rowY end
			local at=px((j-1)%cols*cell+4,rowY+4)
			local accent=tabColor(page)
			local fg=active and readable(accent) or ink
			local b=button(list,"Item"..page.index,at,px(cell-8,44),active and accent or white,12)
			stroke(b,active and accent or line,active and 0 or .52)
			if self.navigation.Icons and page.options.Icon then
				icon(b,page.options.Icon,px(22,22),19,active and fg or accent)
			else
				text(b,"Index",string.format("%02d",page.index),px(12,0),u(0,25,1,0),14,active and fg or subtle,bold)
			end
			text(b,"Title",page.title,px(39,0),u(1,-45,1,0),17,fg,active and bold or medium)
			b.Activated:Connect(function() page:Select() end)
		end
	end
	list.CanvasSize=px(0,height+4)
	list.CanvasPosition=Vector2.new(0,math.max(0,(focus-(h-124)/2)*scale))
end

function Window:_sectionHeader(group,y,width)
	local b=group.header
	if not b then
		b=button(self.nav,"TabGroup",px(0,y),px(width,36),white,9)
		group.header=b
		b.BackgroundTransparency=1
		hover(b,.54)
		if group.isPins then icon(b,"pin",px(19,18),16,self.accent).Name="Pin" end
		text(b,"Title",group.title,px(group.isPins and 36 or 11,0),u(1,group.isPins and -92 or -66,1,0),15,group.isPins and self.accent or subtle,bold)
		text(b,"Count","",u(1,-51,0,0),u(0,22,1,0),14,subtle,medium,Enum.TextXAlignment.Right)
		icon(b,"down",u(1,-15,.5,0),14,subtle)
		b.Activated:Connect(function()
			group.folded=not group.folded
			self:_layoutTabs(true)
		end)
	end
	b.Visible=true
	b.Position=px(5,y)
	b.Size=px(width,36)
	b.Count.Visible=width>=146
	b.Title.Size=u(1,-b.Title.Position.X.Offset-(b.Count.Visible and 55 or 29),1,0)
	b.Count.Text=tostring(#group.pages)
	move(b.Icon,self.speed,{Rotation=group.folded and -90 or 0})
end

function Window:_sideTabs()
	local nav,pad,o=self.nav,self.navPad,self.navigation
	local width=self.rail-10
	local h=math.max(1,self.height-self.navHead-8)
	local x=o.Position=="Right" and self.width-pad-width or pad
	nav.Position=px(x+width/2,self.navHead+h/2)
	nav.Size=px(width,h)
	nav.ScrollingDirection=Enum.ScrollingDirection.Y
	nav.ScrollBarThickness=self.iconRail and 0 or 3
	nav.ScrollBarImageTransparency=.52
	nav.ScrollingEnabled=true
	nav.BackgroundColor3=white
	nav.BackgroundTransparency=.38
	self.prevTab.Visible,self.nextTab.Visible,self.allTabs.Visible=false,false,false
	local y=6
	for _,group in ipairs(sections(self)) do
		local pages=ordered(group)
		if #pages==0 then continue end
		if self.iconRail then
			if y>6 then
				if not group.rule then
					group.rule=box(nav,"Divider",px(10,y),px(1,1),line,1)
					group.rule.BackgroundTransparency=.28
				end
				group.rule.Visible=true
				group.rule.Position=px(11,y+3)
				group.rule.Size=px(width-22,1)
				y+=10
			end
		elseif self.grouped or #self.pins.pages>0 then
			if y>6 then y+=4 end
			self:_sectionHeader(group,y,width-12)
			group.header.Count.Text=tostring(#pages)
			y+=38
		end
		for _,page in ipairs(pages) do
			local b=page.nav
			b.Visible=self.iconRail or not group.folded or (not self.grouped and #self.pins.pages==0)
			if b.Visible then
				b.Position,b.Size=px(6,y),px(width-(self.iconRail and 12 or 14),o.Height)
				self:_styleTab(page)
				y+=b.Size.Y.Offset+o.Gap
			end
		end
	end
	nav.CanvasSize=px(0,y+5)
	self.tabWidth,self.visibleCount=width,math.floor(h/(o.Height+o.Gap))
end

function Window:_layoutTabs(keepScroll)
	self:_hideTabHint()
	self.sidebarToggle.Visible=self.sidebar and not self.forcedRail and not self.mini
	self.brand.Visible=true
	self.grouped=#self.ungrouped.pages<#self.pages
	if self.mini then
		self.nav.Visible,self.prevTab.Visible,self.nextTab.Visible,self.allTabs.Visible=false,false,false,false
		self.path.Visible,self.overview.Visible=false,false
		return
	end
	if not self.tabSpace then return end
	self.arrangingTabs=true
	self.nav.Visible=true
	for _,g in ipairs(sections(self)) do
		if g.header then g.header.Visible=false end
		if g.rule then g.rule.Visible=false end
	end
	local first=self.current or self.pages[1]
	local group=first and first.tabGroup or self.ungrouped
	self.visibleTabs=stripPages(self,group)
	self.path.Visible,self.overview.Visible=self.sidebar,self.sidebar
	local wideSearch=self.sidebar and self.width>=690
	self.searchButton.Caption.Visible=wideSearch
	self.searchButton.Position=u(1,wideSearch and -210 or -117,.5,0)
	self.searchButton.Size=px(wideSearch and 210 or 36,36)
	self.searchButton.Icon.Position=wideSearch and u(0,19,.5,0) or pct(.5,.5)
	self.dragArea.Size=u(1,wideSearch and -321 or -137,1,0)
	if self.sidebar then
		local headWidth=math.max(184,self.rail)
		if self.forcedRail then
			self.brand.Visible=self.width>=354
			headWidth=self.brand.Visible and 135 or 51
		end
		self.brand.Size=u(0,self.forcedRail and 74 or headWidth-108,1,0)
		self.sidebarToggle.Position=u(0,headWidth-48,.5,-18)
		local flip=(self.iconRail~=(self.navigation.Position=="Right"))
		move(self.sidebarToggle.Icon,self.speed,{Rotation=flip and 180 or 0})
		local path=self.grouped and self.width>=555 and group.title.."   /   " or ""
		self.path.Text=path..(first and first.title or "")
		self.path.Position=px(headWidth+self.navPad+6,0)
		local pathWidth=math.clamp(self.width-headWidth-(wideSearch and 370 or 175)-self.navPad,0,captionWidth(self.path.Text,18)+6)
		self.path.Visible=pathWidth>0
		self.path.Size=u(0,pathWidth,1,0)
		self.overview.Position=u(0,headWidth+self.navPad-3,.5,-18)
		self.overview.Size=px(pathWidth+36,36)
		self:_sideTabs()
	else
		self:_stripTabs(group)
	end
	self.arrangingTabs=false
	if keepScroll==true then self:_selection(self.speed) elseif not keepScroll then self:_revealCurrent() end
end

function Window:_stripTabs(group)
	local grouped=self.grouped
	local pages=self.visibleTabs
	local count=math.max(1,#pages)
	local available,y=self.tabSpace,self.tabY
	local o=self.navigation
	local nav=self.nav
	nav.ScrollingDirection=Enum.ScrollingDirection.X
	nav.ScrollBarThickness,nav.ScrollBarImageTransparency=0,1
	nav.BackgroundColor3,nav.BackgroundTransparency=white,.44
	local menu=self.allTabs
	local left=0
	if grouped then
		left=math.clamp(captionWidth(group.title,17)+68,106,math.max(106,math.min(174,available*.38)))
		menu.GroupName.Text=group.title
		if self.stacked then left=math.min(92,captionWidth(group.title,17)+42) end
	end
	menu.GroupName.Position=px(self.stacked and 9 or 34,0)
	menu.GroupName.Size=u(1,self.stacked and -28 or -55,1,0)
	menu.GroupName.Visible,menu.Stack.Visible,menu.Count.Visible=grouped,grouped and not self.stacked,not grouped
	menu.Size=px(grouped and left-8 or 48,o.Height+2)
	menu.Count.Text=tostring(#self.pages)
	local slot,required=62,8
	for _,page in ipairs(self.pages) do
		page.nav.Visible=page.pinned or page.tabGroup==group
		if page.nav.Visible then
			local iconSpace=page.glyph and o.Icons and o.IconSize+7 or 0
			local badge=page.nav.Badge.Text
			local badgeSpace=o.Badges and badge~="" and math.clamp(captionWidth(badge,13)+14,22,54)+7 or 0
			page.slot=math.clamp(captionWidth(page.title,o.FontSize)+18,62,122)+iconSpace+(page.pinned and 16 or badgeSpace)
			slot=math.max(slot,page.slot)
			required+=page.slot
		end
	end
	required+=(count-1)*o.Gap
	local overflow=required+left>available and count>1
	local total=(self.stacked or overflow or self.bottomTabs) and available or math.min(available,math.max(288,left+count*math.max(86,slot+o.Gap)+8))
	if not self.stacked then self.brand.Size=u(0,self.bottomTabs and self.width-220 or (self.width-total)/2-68,1,0) end
	local right=overflow and not grouped and 48 or 0
	local arrows=overflow and not self.stacked and available-left-right>=230
	local width=total-left-right-(arrows and 80 or 0)
	local target=self.stacked and math.min(slot,o.FontSize*3+o.IconSize+16) or slot
	local visible=overflow and math.min(count,math.max(1,math.floor((width-8+o.Gap)/(target+o.Gap)))) or count
	local pitch=(width-8+o.Gap)/visible
	local tabW=pitch-o.Gap
	self.visibleCount,self.tabWidth=visible,pitch
	nav.Size=px(width,o.Height+8)
	nav.Position=u(.5,(left-right)/2,0,y)
	nav.CanvasSize=px(pitch*count-o.Gap+8,0)
	nav.ScrollingEnabled=overflow
	self.prevTab.Position=u(.5,left+18-total/2,0,y)
	self.nextTab.Position=u(.5,total/2-right-18,0,y)
	self.prevTab.Visible,self.nextTab.Visible=arrows,arrows
	menu.Position=u(.5,grouped and (left-8-total)/2 or total/2-22,0,y)
	menu.Visible=grouped or overflow
	local x=4
	for _,page in ipairs(pages) do
		local size=not overflow and slot>tabW and page.slot+(width-required)/count or tabW
		page.nav.Size=px(size,o.Height)
		page.nav.Position=px(x,4)
		self:_styleTab(page)
		x+=size+o.Gap
	end
end
-- Sub-tabs keep separate scroll canvases, but share the parent's navigation slot.
local Sub={}
function Sub:__index(key)
	if key=="Group" or key=="Actions" or key=="Custom" or key=="_arrange" then return Page[key] end
	return Sub[key]
end

function Window:_contentPages()
	local all={}
	local function collect(page)
		table.insert(all,page)
		if page.subTabs then
			for _,sub in ipairs(page.subTabs) do collect(sub) end
		end
	end
	for _,page in ipairs(self.pages) do collect(page) end
	return all
end

function Window:_activePage()
	local page=self.current
	while page and page.activeSub do page=page.activeSub end
	return page
end

-- Each parent owns a separate overview button. A nested parent's own button
-- and badge still belong to the strip one level above.
local function subButton(page,entry,label,symbol)
	local slot=entry==page and page.overview or entry
	local nested=page.parentPage~=nil
	local win=page.window
	local inset=symbol and 22 or 0
	local width=math.clamp(captionWidth(label,15)+24+inset,62,208)
	local b=button(page.subBar,"SubTab"..(entry==page and 0 or entry.index),px(0,0),px(width,32),white,10)
	slot.subButton=b
	slot.subWidth=width
	local indicator
	if nested then
		indicator=box(b,"Underline",u(0,9,1,-3),u(1,-18,0,2),win.accent,2)
	end
	local title=text(b,"Label",label,px(8+inset,0),u(1,-16-inset,1,0),15,muted,medium,Enum.TextXAlignment.Center)
	title.TextTruncate=Enum.TextTruncate.AtEnd
	local tint
	if symbol then local _,paint=icon(b,symbol,px(18,16),16,muted) tint=paint end
	local over=false
	function slot.paintSub(t)
		local selected=(page.activeSub or page)==entry
		local color=selected and win.accent:Lerp(ink,.32) or (over and ink or muted)
		if indicator then
			move(indicator,t,{BackgroundColor3=win.accent,BackgroundTransparency=selected and 0 or 1,
				Size=selected and u(1,-18,0,2) or px(0,2)})
			move(b,t,{BackgroundTransparency=over and .45 or 1})
			title.Font=selected and bold or medium
		else
			move(b,t,{BackgroundColor3=selected and win.accent:Lerp(white,.81) or white,
				BackgroundTransparency=selected and 0 or (over and .26 or .72)})
		end
		move(title,t,{TextColor3=color})
		if tint then tint(color) end
	end
	win:_bind(function() slot.paintSub(0) end)
	b.MouseEnter:Connect(function() over=true slot.paintSub(win.speed) end)
	b.MouseLeave:Connect(function() over=false slot.paintSub(win.speed) end)
	b.Activated:Connect(function() page:SelectSubTab(entry) end)
end

function Page:_layoutSubs(t)
	local bar=self.subBar
	local x=3
	local current=self.activeSub or self
	local function place(entry)
		local slot=entry==self and self.overview or entry
		local b=slot.subButton
		if entry~=self and entry.subBadge then
			local badge=entry.subBadge
			local gap=badge.width>0 and self.window.navigation.Badges and badge.width+badge.gap or 0
			badge.node.Visible=gap>0
			b.Size=px(entry.subWidth+gap,32)
			b.Label.Size=u(1,-8-b.Label.Position.X.Offset-gap,1,0)
			badge.node.Position=px(entry.subWidth+badge.gap-8,16)
		end
		b.Visible=entry~=self or #self.items>0
		local surface=entry==self and entry.body or entry.surface
		surface.Visible=entry==current
		if not b.Visible then return end
		b.Position=px(x,2)
		x+=b.Size.X.Offset+5
		slot.paintSub(t)
	end
	place(self)
	for _,sub in ipairs(self.subTabs) do place(sub) end
	bar.CanvasSize=px(x,0)
	local b=(current==self and self.overview or current).subButton
	local scale=self.window.scale.Scale
	local width=(self.width+6)*scale
	x*=scale
	local left=b.Position.X.Offset*scale
	local right=left+b.Size.X.Offset*scale
	local origin=math.clamp(bar.CanvasPosition.X,right-width+3,math.max(left-3,right-width+3))
	move(bar,t,{CanvasPosition=Vector2.new(math.clamp(origin,0,math.max(0,x-width)),0)})
end

function Page:_layoutTree(width)
	self:_arrange(width)
	if not self.subTabs then return end
	for _,sub in ipairs(self.subTabs) do sub:_layoutTree(width) end
	self:_layoutSubs(0)
end

function Page:SubTab(title,opts)
	assert(not (self.parentPage and self.parentPage.parentPage),"Only three tab levels are supported")
	if type(title)=="table" then opts=title title=opts.Title end
	opts=opts or {}
	assert(type(title)=="string" and plain(title):find("%S"),"Expected a sub-tab title")
	local index=#(self.subTabs or {})+1
	local id=opts.Id or tostring(index)
	assert(type(id)=="string" and id~="" and not (self.subIds and self.subIds[id]),"Duplicate or invalid sub-tab Id")
	if not self.subTabs then
		self.window:_settlePages()
		self.subTabs,self.subIds={},{}
		local parent=self.parentPage
		self.overview=parent and {} or nil
		self.subOffset=parent and 36 or 42
		local host=box(self.body.Parent,"SubPages"..self.index,px(0,parent and parent.subOffset or 0),self.body.Size)
		host.ClipsDescendants=true
		host.Visible,host.Interactable=self.body.Visible,self.body.Interactable
		self.surface=host
		if parent then self.body.Name="Overview" end
		self.body.Parent=host
		self.body.Interactable=true
		move(self.body,0,{Position=px(0,self.subOffset)})
		self.body.Size=u(1,0,1,-self.subOffset)
		local bar=scroll(host,"SubTabs")
		bar.Size,bar.ScrollingDirection,bar.ScrollBarThickness=u(1,0,0,parent and 36 or 38),Enum.ScrollingDirection.X,2
		self.subBar=bar
		subButton(self,self,self.options.OverviewTitle or "概览",nil)
	end
	local sub=setmetatable({parentPage=self,window=self.window,items={},width=self.width,index=index,
		title=title,options=opts,tabId=id,body=scroll(self.surface,"Content"..index)},Sub)
	sub.surface=sub.body
	sub.body.Position,sub.body.Size=px(0,self.subOffset),u(1,0,1,-self.subOffset)
	table.insert(self.subTabs,sub)
	self.subIds[id]=sub
	if index==1 and #self.items==0 then self.activeSub=sub end
	subButton(self,sub,title,opts.Icon)
	if opts.Badge then sub:SetBadge(opts.Badge) else self:_layoutSubs(0) end
	return sub
end

function Page:GetActiveSubTab() return self.activeSub end

function Page:SelectSubTab(key)
	if not self.subTabs then return false end
	local entry
	if key==self or key==0 then
		if #self.items==0 then return false end
		entry=self
	elseif type(key)=="table" and key.parentPage==self then entry=key
	elseif type(key)=="number" then entry=self.subTabs[key]
	elseif type(key)=="string" then entry=self.subIds[key] end
	if not entry then return false end
	local win=self.window
	local old=self.activeSub or self
	if old~=entry then
		local parent=self.parentPage
		local active=win.current==(parent or self) and (not parent or parent.activeSub==self)
		local t=active and win.speed or 0
		if active then win:_dismiss() end
		self.activeSub=nil
		if entry~=self then self.activeSub=entry end
		self:_layoutSubs(t)
		local dir=(entry==self or (old~=self and old.index>entry.index)) and -1 or 1
		local surface=entry==self and self.body or entry.surface
		move(surface,0,{Position=px(12*dir,self.subOffset)})
		move(surface,t,{Position=px(0,self.subOffset)})
	end
	if self.parentPage then
		self.parentPage:SelectSubTab(self)
	elseif win.current~=self then self:Select() end
	return true
end

Sub.SubTab=Page.SubTab
Sub.GetActiveSubTab=Page.GetActiveSubTab
Sub.SelectSubTab=Page.SelectSubTab
Sub._layoutSubs=Page._layoutSubs
Sub._layoutTree=Page._layoutTree

function Sub:GetBadge()
	if self.subBadge then
		local v=self.subBadge.value
		return type(v)=="table" and table.clone(v) or v
	end
end

function Sub:UpdateBadge(patch)
	return self:SetBadge(self.window:_patchBadge(self:GetBadge(),patch))
end

function Sub:SetBadge(value)
	if not self.subBadge then self.subBadge=self.window:_newBadge(self.subButton) end
	self.subBadge:set(value)
	self.parentPage:_layoutSubs(0)
	return self
end

function Sub:Select() return self.parentPage:SelectSubTab(self) end

function Window:_settlePages()
	self.slide=nil
	self.departing=nil
	for _,page in ipairs(self.pages) do
		local active=page==self.current and not self.mini
		page.surface.Visible=active
		page.surface.Interactable=active
		move(page.surface,0,{Position=px(0,0)})
	end
end

function Page:Select()
	local win=self.window
	win:_dismiss()
	local old=win.current
	local t=win.speed>0 and old and old~=self and not win.mini and win.frame.Visible and win.transitionTime or 0
	win.current=self
	self.tabGroup.last=self
	local group=self.pinned and win.pins or self.tabGroup
	group.last=self
	local folded=group.folded
	group.folded=false
	if win.sidebar or folded or (old and old.tabGroup~=self.tabGroup) then win:_layoutTabs("select") end
	if old then old.paint() end
	self.paint()
	if old~=self then
		win:_revealCurrent(t)
		if t==0 then
			win:_settlePages()
		else
			local from=old
			-- Interrupt from whichever page is still occupying most of the viewport.
			if win.departing and self~=win.departing and math.abs(old.surface.Position.X.Scale)>.5 then
				from=win.departing
			end
			local dir=self.index>from.index and 1 or -1
			local reversing=win.departing==self
			local start=reversing and self.surface.Position or pct(dir,0)
			local origin=reversing and from.surface.Position or px(0,0)
			win:_settlePages()
			win.departing=from
			local a,b=from.surface,self.surface
			a.Visible,a.Interactable,b.Interactable=true,false,false
			a.Position,b.Position=origin,start
			move(a,t,{Position=pct(-dir,0)})
			local slide=move(b,t,{Position=px(0,0)})
			win.slide=slide
			if slide then
				slide.Completed:Once(function(state)
					if not win.dead and win.slide==slide and state==Enum.PlaybackState.Completed then win:_settlePages() end
				end)
			else win:_settlePages() end
		end
	else
		win:_revealCurrent()
	end
	if self.onSelect then self.onSelect() end
end

-- @endstudio

function Window:_layout(animate)
	local size=self.safe.AbsoluteSize
	if size.X<1 or size.Y<1 then return end
	if not self.popupLayout then self:_dismissPopup() end
	self:_settlePages()
	local t=animate and self.speed*1.4 or 0
	local stacked=size.X<620 and (size.X<540 or size.Y>=size.X)
	local short=not stacked and size.Y<=440
	local s=math.clamp(math.min(size.X/864,size.Y/552),.8,1.16)
	local maxW,maxH,edge=808,580,24
	local side=not self.mini and self:_navSpace(size)
	if stacked then
		s=math.clamp(math.min((size.X-16)/400,(size.Y-16)/780),.81,1.12)
		maxW,maxH,edge=436,816,16
	elseif short then
		-- A short viewport still has space for two full columns.
		s=math.min((size.X-18)/700,math.clamp((size.Y-12)/404,.77,1.04))
		maxW,maxH,edge=896,430,12
	end
	if side and not stacked then
		s=math.min(s,math.max(.82,(size.X-edge)/964))
		maxW=1050
	end
	if side then
		-- Keep room for a labelled sidebar and one column on portrait screens.
		local minWidth=self.navigation.Position=="Auto" and 300+self.navigation.CompactWidth or 436
		s=math.min(s,math.max(.5,(size.X-edge)/minWidth))
	end
	local w=math.min(maxW,math.floor((size.X-edge)/s))
	local h=math.min(maxH,math.floor((size.Y-edge)/s))
	local narrow=h<430 and not stacked
	local pad,head,bar
	if stacked then
		pad,head,bar=13,112,55
		if self.compact then pad,head,bar=10,98,47 end
	else
		pad,head=22,narrow and 62 or 80
		if self.compact then pad,head=short and 10 or 14,short and 54 or 62 end
		bar=head
	end
	local nav=self.navigation
	self.sidebar=side
	self.bottomTabs=nav.Position=="Bottom"
	-- Only automatic navigation may override the saved collapse preference.
	local expandedBody=w-2*pad-10-nav.Width
	self.forcedRail=side and nav.Position=="Auto" and (stacked or expandedBody<660 or expandedBody*s<580 or h-bar-8<nav.Height*5+38)
	self.iconRail=side and (nav.Collapsed or self.forcedRail)
	local sideWidth=math.min(nav.Width,math.max(116,w-2*pad-280))
	self.rail=side and (self.iconRail and nav.CompactWidth or sideWidth)+10 or 0
	local tabH=nav.Height+8
	local extra=self.bottomTabs and tabH+9 or 0
	if self.bottomTabs or (stacked and side) then
		head=bar+3
	elseif stacked then
		head+=tabH-44
	elseif not side then
		bar=math.max(bar,tabH+6)
		head=bar
	end
	if self.mini then w=math.min(w,290) h=54 bar=54 end
	self.navPad,self.navHead,self.height=pad,head,h
	self.tabSpace=(stacked or self.bottomTabs) and w-pad*2 or math.min(w-304,556)
	self.tabY=self.bottomTabs and h-tabH/2-6 or (stacked and bar+tabH/2 or bar/2)
	self.stacked,self.width,self.narrow=stacked or (side and w-2*pad-self.rail<600),w,narrow
	move(self.scale,0,{Scale=s})
	self.resizing=t>0
	self.frame.ClipsDescendants=t>0
	local resize=move(self.frame,t,{Size=px(w,h)})
	self.resize=resize
	if resize then
		resize.Completed:Once(function()
			if self.resize~=resize or self.dead then return end
			self.frame.ClipsDescendants=false
			self.resizing=false
			self:_position(self.offset)
		end)
	end
	self.title.Size=u(1,0,0,bar)
	self.searchButton.Visible=not self.mini
	if self.mini or stacked then self.brand.Size=u(0,w-(self.mini and 164 or 206),1,0) end
	self.logo.Position=u(0,36,.5,0)
	self:_layoutTabs()
	for _,layer in ipairs(self.layers) do layer:_layout() end
	self:_placeNotices()
	move(self.collapse.Icon,t,{Rotation=self.mini and 90 or 0})
	local bodyWidth=w-2*pad-self.rail
	move(self.deck,0,{Position=px(pad-3+(nav.Position=="Right" and 0 or self.rail),head-2)})
	self.deck.Size=px(bodyWidth+6,math.max(0,h-head-9-extra))
	self.deck.Visible=not self.mini
	for _,page in ipairs(self.pages) do
		page.surface.Visible=page==self.current and not self.mini
		page:_layoutTree(bodyWidth)
	end
	if self.lastView~=size then
		self.lastView=size
		self:_refreshHUD()
	end
	self:_position(self.offset)
	if self.popupLayout then self.popupLayout() end
end

-- Keep both screens together. Ordinary LocalScripts cannot write to CoreGui.
local function mountScreens(gui,backGui,parent)
	local created
	if not parent then
		local ok,root=pcall(function()
			local core=game:GetService("CoreGui")
			local folder=core:FindFirstChild("AsterUI")
			if not folder then
				created=Instance.new("Folder")
				created.Name="AsterUI"
				created:SetAttribute("AsterUIContainer",true)
				created.Parent=core
				folder=created
			elseif not folder:IsA("Folder") then
				return nil
			end
			gui.Parent=folder
			backGui.Parent=folder
			return folder
		end)
		if ok and root then return root end
		parent=Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	gui.Parent=parent
	backGui.Parent=parent
	if created then created:Destroy() end
	return nil
end

local function releaseContainer(folder)
	-- Destroying may fire before the window is detached from the folder.
	if folder.Parent and folder:GetAttribute("AsterUIContainer") and #folder:GetChildren()==0 then
		folder:Destroy()
	end
end

function UI.new(config)
	config=config or {}
	local order=config.DisplayOrder or 40
	assert(config.TransitionTime==nil or (type(config.TransitionTime)=="number" and config.TransitionTime>=0 and config.TransitionTime<=1),"TransitionTime must be 0..1")
	local self=setmetatable({pages={},visits={},undo={},redo={},recentColors={},layers={},flags={},flagOrder={},usedKeys={},paints={},shadows={},offset=Vector2.zero,speed=.16,version=0,
		accent=config.Accent or defaultAccent,queue={},noticeDefaults={Duration=config.Duration or 3,
			MaxVisible=config.MaxNotifications or 3,Position=config.BottomNotice and "BottomRight" or "TopRight"}},Window)
	self:SetNotifications(config.Notifications or {})
	self.shortcutDefaults=table.clone(config.ShortcutDefaults or {})
	self.badgeDefaults=table.clone(config.BadgeDefaults or {})
	self:SetTooltips(if config.Tooltips==nil then true else config.Tooltips)
	self.gui=new("ScreenGui",nil,{Name=config.Name or "AsterUI",ResetOnSpawn=false,DisplayOrder=order,
		ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.backGui=new("ScreenGui",nil,{Name=self.gui.Name.."Backdrop",ResetOnSpawn=false,DisplayOrder=order-1,
		ScreenInsets=Enum.ScreenInsets.None,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.transitionTime=config.TransitionTime or .28
	self.compact=config.Density==nil or config.Density=="Compact"
	self.balance=config.Balance~=false
	self.headerHeight=self.compact and 46 or 60
	self.rowHeight=self.compact and 48 or 62
	self.mini=false
	self.bindings,self.floats,self.keyOwners,self.heldKeys={},{},{},{}
	self:SetMotion(config.Motion~=false)
	local container=mountScreens(self.gui,self.backGui,config.Parent)
	self.keys=new("InputContext",self.gui,{Name="AsterKeys",Enabled=true,Priority=1150,Sink=false})
	local released=game:GetService("UserInputService").InputEnded:Connect(function(io)
		if io.KeyCode.Name==self.capturedKey then self.capturedKey=nil end
	end)
	local function releaseHeld() self.capturedKey=nil self:_releaseHolds() end
	local blurred=game:GetService("UserInputService").WindowFocusReleased:Connect(releaseHeld)
	local focused=game:GetService("UserInputService").TextBoxFocused:Connect(releaseHeld)
	local menu=game:GetService("GuiService").MenuOpened:Connect(releaseHeld)
	self.gui.Destroying:Connect(function()
		self:CancelListening()
		released:Disconnect()
		blurred:Disconnect()
		focused:Disconnect()
		menu:Disconnect()
		self:_releaseHolds()
		self.dead=true
		for _,widget in ipairs(self.floats) do
			if widget.cleanup then widget.cleanup() end
			if widget.tick then widget.tick:Disconnect() widget.tick=nil end
			widget.dead=true
		end
		self:_dismissPopup()
		self:ClearNotifications()
		self.backGui:Destroy()
		if container then task.defer(releaseContainer,container) end
	end)
	self.backdrop=box(self.backGui,"Mist",px(0,0),full,glass)
	self.backdrop.BackgroundTransparency=.9
	self.scrim=box(self.backGui,"ModalShade",px(0,0),full,ink)
	self.scrim.BackgroundTransparency=1
	self.safe=box(self.gui,"SafeArea",px(0,0),full)
	self.frame=box(self.safe,"Window",pct(.5,.5),px(740,432),glass,23)
	local win=self.frame
	win.AnchorPoint,win.Active=center,true
	self.scale=new("UIScale",win,{Scale=1})
	self:SetGlass(config.Opacity or .87)
	stroke(win,white,.14,1.45)
	new("UIGradient",win,{Color=ColorSequence.new(white,hex("E9EFFF")),Rotation=58})
	-- The shadow frames sit behind the glass, outside its child hierarchy.
	for i=1,12 do
		local shadow=box(self.safe,"Shadow",win.Position,win.Size,hex("172966"),23+i*1.9)
		shadow.ZIndex,shadow.AnchorPoint,shadow.BackgroundTransparency=0,center,1-.038*(1-i/14)
		table.insert(self.shadows,shadow)
	end
	local function syncShadows()
		for i,shadow in ipairs(self.shadows) do
			shadow.Size=px(win.AbsoluteSize.X+i*4,win.AbsoluteSize.Y+i*4)
			shadow.Position=win.Position+px(0,4+i*.82)
			shadow.Visible=win.Visible and self.shadowEnabled~=false
		end
	end
	win:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncShadows)
	win:GetPropertyChangedSignal("Position"):Connect(syncShadows)
	win:GetPropertyChangedSignal("Visible"):Connect(syncShadows)
	self.title=box(win,"Header",px(0,0),u(1,0,0,80))
	local drag=box(self.title,"DragArea",px(0,0),u(1,-137,1,0))
	self.dragArea=drag
	drag.ZIndex=2
	self.detector=new("UIDragDetector",drag,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset})
	local start,origin
	self.detector.DragStart:Connect(function(at) start,origin=at,self.offset end)
	self.detector.DragContinue:Connect(function(at) if start then self:_position(origin+at-start) end end)
	local logo,paintLogo=mark(self.title,u(0,36,.5,0),28)
	self.logo=logo
	self.brand=text(self.title,"Brand",config.Title or "Aster",px(60,0),u(0,110,1,0),typeSize.brand,ink,bold)
	self.nav=scroll(win,"Tabs")
	self.nav.AnchorPoint=center
	self.nav.BackgroundColor3,self.nav.BackgroundTransparency=hex("4E6FB3"),.83
	self.nav.ScrollingDirection=Enum.ScrollingDirection.X
	self.nav.ScrollBarThickness=0
	self.nav.ScrollBarImageTransparency=1
	corner(self.nav,15)
	self.thumb=box(self.nav,"Selection",px(4,4),px(0,36),white,12)
	self.thumb.Visible=false
	self:_bind(function(c) if self.current then self:_selection(0) else self.thumb.BackgroundColor3=c end end)
	self.deck=box(win,"Pages",px(0,0),full)
	self.deck.ClipsDescendants=true
	local function navigationButton(name,id,width,callback)
		local b=button(win,name,px(0,0),px(width,40),white,14)
		b.BackgroundTransparency=.52
		b.AnchorPoint=center
		icon(b,id,pct(.5,.5),16,muted)
		hover(b,.08)
		b.Activated:Connect(callback)
		return b
	end
	self.prevTab=navigationButton("PreviousTab","left",34,function() self:_stepTab(-1) end)
	self.nextTab=navigationButton("NextTab","right",34,function() self:_stepTab(1) end)
	self.allTabs=navigationButton("AllTabs","down",48,function() self:ShowTabs() end)
	self.allTabs.Icon.Position=u(1,-12,.5,0)
	text(self.allTabs,"Count","0",px(2,0),u(1,-19,1,0),16,ink,bold,Enum.TextXAlignment.Center)
	self:_initTabs(config.Navigation)
	local function reveal() self:_revealCurrent() end
	self.nav:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(reveal)
	self.nav:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(reveal)
	local function windowButton(id,symbol,x,callback)
		local b=button(self.title,id,u(1,x,.5,0),px(36,36),white,20)
		b.AnchorPoint,b.BackgroundTransparency=center,.52
		icon(b,symbol,pct(.5,.5),17,muted)
		hover(b,.08)
		b.Activated:Connect(callback)
		return b
	end
	self.searchButton=windowButton("Search","search",-117,function() self:OpenSearch() end)
	self.path=text(self.title,"Path","",px(0,0),px(0,0),18,ink,bold)
	text(self.searchButton,"Caption","搜索标签和控件",px(37,0),u(1,-46,1,0),16,muted,medium)
	self.collapse=windowButton("Minimize","minus",-76,function() self:SetMinimized(not self.mini) end)
	windowButton("Close","close",-35,function() self:SetVisible(false) end)
	self.launcher=button(self.safe,"Launcher",u(.5,0,0,12),px(48,48),glass,17)
	self.launcher.Visible,self.launcher.ZIndex=false,9
	stroke(self.launcher,white)
	local _,paintSmall=mark(self.launcher,pct(.5,.5),27)
	self:_attachLauncher(config.LauncherPosition,config.LauncherLayoutFlag)
	self.tray=box(self.safe,"Notifications",px(0,0),px(316,0))
	self.toastScale=new("UIScale",self.tray,{Scale=1})
	self.tray.ZIndex=12
	win:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:_placeNotices() end)
	self:_bind(function(c) paintLogo(c) paintSmall(c) end)
	self.safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:_layout() end)
	self:_layout()
	syncShadows()
	if config.Watermark then self:Watermark(config.Watermark==true and {} or config.Watermark) end
	if config.Hotkeys then self:Hotkeys(config.Hotkeys==true and {} or config.Hotkeys) end
	self:_refreshHUD()
	return self
end


-- Keep the original ScrollingFrames (and their individual scroll positions).
-- Only the two pages in flight are visible, even in a long tab strip.
-- A group owns its rows for its entire lifetime. Only the card changes columns.
local function placeGroup(item,x,y,width)
	local group=item.owner
	if group.fitters and group.fittedWidth~=width then
		group.fittedWidth=width
		for _,fit in pairs(group.fitters) do fit(width) end
	end
	local top=group.window.headerHeight
	local nextY=top
	local switches=group.window.stacked and group.switchWidths
	local previous
	for _,row in ipairs(group.rows) do
		if not row.Visible then continue end
		local h=row.Size.Y.Offset
		local fits=switches and switches[row] and switches[row]+(row:GetAttribute("BadgeSpace") or 0)+100<=width/2
		if fits and previous then
			-- Two adjacent short switches can share a row on narrow screens.
			previous.Size=u(.5,0,0,h)
			row.Position,row.Size=px(width/2,nextY-h),u(.5,0,0,h)
			previous=nil
		else
			row.Position,row.Size=px(0,nextY),u(1,0,0,h)
			nextY+=h
			previous=fits and row or nil
		end
	end
	local ratio=group.fold and group.fold.Value or 1
	item.height=top+6+math.round((nextY-top)*ratio)
	item.frame.Position,item.frame.Size=px(x,y),px(width,item.height)
	return item.height
end

function Page:_arrange(width)
	self.width=width or self.width
	local win=self.window
	local gap=win.compact and 10 or (win.stacked and 12 or 16)
	local w=math.floor((self.width-gap)/2)
	local items=self.items
	local y,i=3,1
	while i<=#items do
		local first=items[i]
		if not first.group then
			first.frame.Position,first.frame.Size=px(3,y),px(self.width,first.height)
			y+=first.height+gap
			i+=1
			continue
		end
		local stop=i+1
		if not win.stacked and not first.full then
			while items[stop] and items[stop].group and not items[stop].full do stop+=1 end
		end
		if stop==i+1 then
			y+=placeGroup(first,3,y,self.width)+gap
		else
			local bottom={y,y}
			for j=i,stop-1 do
				local item=items[j]
				local col=bottom[1]<=bottom[2] and 1 or 2
				item.col,item.top=col,bottom[col]
				bottom[col]+=placeGroup(item,3+(col-1)*(w+gap),item.top,w)+gap
			end
			y=math.max(bottom[1],bottom[2])
		end
		i=stop
	end
	self.body.CanvasSize=px(0,math.max(0,y-gap+5))
end

function Page:Custom(height)
	local area=box(self.body,"Section"..(#self.items+1),px(0,0),full)
	local item={frame=area,height=height}
	table.insert(self.items,item)
	if self.subTabs and #self.items==1 then self:_layoutSubs(0) end
	self:_arrange()
	return area,item
end

function Page:Group(title,symbol,opts)
	local head=self.window.headerHeight
	local area,item=self:Custom(head+6)
	item.group=true
	item.full=opts and opts.FullWidth==true
	item.balance=not opts or opts.Balance~=false
	area.BackgroundColor3,area.BackgroundTransparency=white,.075
	corner(area,17)
	stroke(area,white,.12,1.2)
	local plate=box(area,"IconPlate",px(29,head/2+1),px(30,30),white,10)
	plate.AnchorPoint=center
	local _,tint=icon(plate,symbol or "window",pct(.5,.5),19,muted)
	text(area,"Heading",title,px(53,0),u(1,opts and opts.Collapsible and -102 or -66,0,head+2),typeSize.heading,ink,bold)
	self.window:_bind(function(c)
		plate.BackgroundColor3=c:Lerp(white,.865)
		tint(c:Lerp(ink,.07))
	end)
	local g=setmetatable({page=self,window=self.window,item=item,frame=area,count=0,rows={}},Group)
	item.owner=g
	g.searchable=not opts or opts.Searchable~=false
	g.symbol=symbol or "window"
	g:_flow()
	if opts and opts.Collapsible then
		local hit=button(area,"Fold",px(0,0),u(1,0,0,head))
		g.caret=icon(hit,"down",u(1,-29,.5,0),16,muted)
		hit.Activated:Connect(function() g:Collapse(not g.collapsed) end)
		g:Collapse(opts.Collapsed==true,true)
	end
	return g
end

function Group:_refit(row)
	if self.fitters and self.fitters[row] then
		self.fittedWidth=nil
		self.page:_arrange()
	end
end

function Group:_flow()
	local ratio=self.fold and self.fold.Value or (self.collapsed and 0 or 1)
	for _,row in ipairs(self.rows) do
		row.Visible=(ratio>0 or not self.collapsed) and not row:GetAttribute("Hidden")
	end
	self.frame.ClipsDescendants=ratio<1
	self.page:_arrange()
end

function Group:Collapse(value,instant)
	self.collapsed=value==true
	if value and self.window.tipSession and self.window.tipSession.target:IsDescendantOf(self.frame) then self.window:HideTooltip(true) end
	if value and self.window.holding and self.window.holding.group==self then self.window.holding:Cancel() end
	local focused=game:GetService("UserInputService"):GetFocusedTextBox()
	if value and focused and focused:IsDescendantOf(self.frame) then focused:ReleaseFocus() end
	if value and self.window.colorOwner and self.window.colorOwner.group==self then self.window.colorOwner:Close() end
	if value and self.window.popupOwner and self.window.popupOwner.group==self then
		self.window:_dismissPopup()
	end
	local t=not instant and self.page==self.window:_activePage() and self.window.speed*1.35 or 0
	if self.caret then move(self.caret,t,{Rotation=value and -90 or 0}) end
	if not self.fold then
		self.fold=new("NumberValue",self.frame,{Name="Expansion",Value=1})
		self.fold.Changed:Connect(function() self:_flow() end)
	end
	move(self.fold,t,{Value=value and 0 or 1})
	self:_flow()
end

function Group:_row(opts,height)
	local y=self.item.height-6
	local h=height or self.window.rowHeight
	self.count+=1
	local r=box(self.frame,opts.Id or ("Row"..self.count),px(0,y),u(1,0,0,h))
	box(r,"Divider",px(20,0),u(1,-40,0,1),line).BackgroundTransparency=.74
	local label=text(r,"Label",opts.Label,px(20,0),u(.5,-20,1,0),typeSize.label,labelColor,medium)
	if opts.Searchable==false then r:SetAttribute("Searchable",false) end
	local words=type(opts.Keywords)=="table" and table.concat(opts.Keywords," ") or opts.Keywords or ""
	r:SetAttribute("SearchTerms",(opts.Flag or "").." "..words)
	table.insert(self.rows,r)
	if opts.Tooltip then self.window:SetTooltip(r,opts.Tooltip) end
	self:_flow()
	return r,label
end

function Group:Value(opts)
	local row=self:_row(opts)
	return text(row,"Value",opts.Text or "",pct(.45,0),u(.55,-20,1,0),typeSize.value,ink,bold,Enum.TextXAlignment.Right)
end

-- Shared state and lifecycle for all value controls.
local HttpService=game:GetService("HttpService")
local UserInputService=game:GetService("UserInputService")
local danger=hex("CE2241")
local function copy(value)
	return type(value)=="table" and table.clone(value) or value
end
local function same(a,b)
	if type(a)~="table" or type(b)~="table" then return a==b end
	if #a~=#b then return false end
	for i,v in ipairs(a) do if v~=b[i] then return false end end
	return true
end

local function wrap(p,name,str,pos,size,sz,c)
	local t=text(p,name,str,pos,size,sz,c or muted,regular)
	t.TextWrapped=true
	t.TextYAlignment=Enum.TextYAlignment.Center
	return t
end

-- A common drawing surface for editors and pickers. Roblox handles only native
-- editing (IME composition, cursor, selection, clipboard and soft keyboard).
local function surface(root,win)
	local rim=stroke(root,line,.38,1)
	local halo=box(root,"Halo",px(0,0),full,nil,11)
	local ring=stroke(halo,win.accent,1,3.5)
	halo.ZIndex=0
	local hot,focused,invalid=false,false,false
	local function paint(instant)
		local t=instant and 0 or math.min(win.speed,.12)
		local color=invalid and danger or win.accent
		local edge=(focused or invalid) and color or (hot and color:Lerp(line,.45) or line)
		local bg=focused and white or (hot and hex("F8FAFF") or hex("EDF2FF"))
		move(root,t,{BackgroundColor3=bg})
		move(rim,t,{Color=edge,Transparency=(focused or invalid) and .05 or (hot and .2 or .46)})
		move(ring,t,{Color=color,Transparency=focused and .84 or 1})
	end
	root.MouseEnter:Connect(function() hot=true paint() end)
	root.MouseLeave:Connect(function() hot=false paint() end)
	paint(true)
	return function(active,bad)
		focused,invalid=active,bad
		paint()
	end
end

local function limitText(s,maximum)
	local count=0
	for i in utf8.graphemes(s) do
		if count==maximum then return s:sub(1,i-1),count,true end
		count+=1
	end
	return s,count,false
end

-- Take complete graphemes without counting markup or leaving an open span.
local function richLimit(s,maximum)
	if not s:find("[<&]") then return limitText(s,maximum) end
	local value=rich(s)
	local _,count,over=limitText(plain(value),maximum)
	if not over then return s,count,false end
	if maximum==0 then return "",0,true end
	local parts,stack={},{}
	local i,n=1,0
	while i<=#value and n<maximum do
		local a,b,closing,name,rest=value:find("^<(/?)(%a+)([^>]*)>",i)
		if a and tags[name] and (rest=="" or rest:match("^[%s/]")) then
			if name=="br" then n+=1
			elseif closing=="/" then table.remove(stack)
			elseif not rest:match("/%s*$") then table.insert(stack,name) end
			table.insert(parts,value:sub(a,b))
			i=b+1
		else
			local _,e,key=value:find("^&(%a+);",i)
			if e and entities[key] then
				table.insert(parts,value:sub(i,e))
				i=e+1
				n+=1
			else
				local stop=value:find("[<&]",i+1) or #value+1
				local prefix,size=limitText(value:sub(i,stop-1),maximum-n)
				table.insert(parts,prefix)
				i=stop
				n+=size
			end
		end
	end
	for j=#stack,1,-1 do table.insert(parts,"</"..stack[j]..">") end
	return table.concat(parts),n,true
end

-- Native editing still receives the original string, including tag syntax.
local function richField(o)
	local preview
	local function paint()
		local empty=o.Text==""
		local source=empty and o.PlaceholderText or o.Text
		local show=not o:IsFocused() and source:find("[<&]")~=nil and rich(source)~=plain(source)
		o.RichText=not o:IsFocused()
		o.TextTransparency=show and 1 or 0
		if show then
			if not preview then
				preview=text(o,"Formatted","",px(0,0),full,o.TextSize,ink,o.Font)
			end
			preview.Text,preview.TextColor3=rich(source),empty and o.PlaceholderColor3 or o.TextColor3
			preview.TextSize,preview.FontFace=o.TextSize,o.FontFace
			preview.TextWrapped=o.TextWrapped
			preview.TextXAlignment,preview.TextYAlignment=o.TextXAlignment,o.TextYAlignment
		end
		if preview then preview.Visible=show end
	end
	o:GetPropertyChangedSignal("Text"):Connect(paint)
	o:GetPropertyChangedSignal("PlaceholderText"):Connect(paint)
	o.Focused:Connect(paint)
	o.FocusLost:Connect(paint)
	paint()
end

local function field(p,name,pos,size,placeholder,value,win,opts)
	opts=opts or {}
	local root=box(p,name.."Surface",pos,size,white,11)
	local paint=surface(root,win)
	local multi=opts.MultiLine==true
	local left=opts.Icon and 39 or (opts.Compact and 5 or 13)
	local clearable=opts.Clearable~=false and not opts.Compact
	local top=multi and 11 or 0
	local right=clearable and 36 or (opts.Compact and 5 or 13)
	local parent=root
	local areaPos,areaSize=px(left,top),u(1,-left-right,1,-2*top)
	if multi then
		parent=scroll(root,"Lines")
		parent.Position,parent.Size=areaPos,areaSize
		areaPos,areaSize=px(0,0),u(1,-5,1,0)
	end
	local o=new("TextBox",parent,{Name=name,Position=areaPos,Size=areaSize,BackgroundTransparency=1,BorderSizePixel=0,
		Text=value or "",PlaceholderText=placeholder or "",TextSize=17,TextColor3=ink,PlaceholderColor3=subtle,
		Font=regular,ClearTextOnFocus=false,ClipsDescendants=true,MultiLine=multi,TextWrapped=multi,
		TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		AutoLocalize=false})
	if opts.RichText~=false then richField(o) end
	if multi then
		local measure=game:GetService("TextService")
		local function follow()
			local scale=win.scale.Scale
			local width=(o.AbsoluteSize.X/scale)
			local viewport=parent.AbsoluteWindowSize.Y
			if width<=1 or viewport<=1 then return end
			local function lines(s)
				if s=="" or s:sub(-1)=="\n" then s=s.." " end
				return measure:GetTextSize(s,o.TextSize,o.Font,Vector2.new(width,1e6)).Y
			end
			local value=o.Text
			if opts.RichText~=false and not o:IsFocused() then value=plain(value) end
			local height=math.max(1,math.floor(viewport/scale),lines(value)+3)
			o.Size=u(1,-5,0,height)
			parent.CanvasSize=px(0,height)
			if not o:IsFocused() or o.CursorPosition<1 then return end
			-- CursorPosition is a byte offset, even for a composed character.
			local bottom=(lines(value:sub(1,o.CursorPosition-1))+2)*scale
			local y=math.max(0,math.min(bottom-20*scale,math.max(bottom-viewport,parent.CanvasPosition.Y)))
			parent.CanvasPosition=Vector2.new(0,y)
		end
		parent:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(follow)
		o:GetPropertyChangedSignal("FontFace"):Connect(follow)
		o:GetPropertyChangedSignal("TextSize"):Connect(follow)
		o:GetPropertyChangedSignal("Text"):Connect(follow)
		o:GetPropertyChangedSignal("CursorPosition"):Connect(follow)
		o.Focused:Connect(follow)
		o.FocusLost:Connect(follow)
		follow()
	end
	local tint,clear
	local function focus()
		if root.Parent and root.Interactable and not o:IsFocused() then o:CaptureFocus() end
	end
	local hit=button(root,"Inset",px(0,0),full)
	hit.ZIndex=0
	hit.Activated:Connect(focus)
	if opts.Icon then
		local lead=button(root,"Lead",px(0,0),px(38,multi and 40 or size.Y.Offset))
		local _,set=icon(lead,opts.Icon,pct(.55,.5),17,subtle)
		tint=set
		lead.Activated:Connect(focus)
	end
	if clearable then
		clear=button(root,"Clear",u(1,-36,0,0),px(36,multi and 40 or size.Y.Offset))
		local disk=box(clear,"Disk",pct(.46,.5),px(17,17),hex("B8CAE9"),10)
		disk.AnchorPoint=center
		icon(disk,"close",pct(.5,.5),11,muted)
		clear.MouseEnter:Connect(function() move(disk,.1,{BackgroundColor3=line}) end)
		clear.MouseLeave:Connect(function() move(disk,.1,{BackgroundColor3=hex("B8CAE9")}) end)
		clear.Activated:Connect(function() o.Text="" focus() end)
		local function refresh() clear.Visible=o.Text~="" end
		o:GetPropertyChangedSignal("Text"):Connect(refresh)
		refresh()
	end
	local view={root=root,focus=focus}
	local bad=false
	function view:Paint(invalid)
		if invalid~=nil then bad=invalid end
		local active=o:IsFocused()
		paint(active,bad)
		if tint then tint(bad and danger or (active and win.accent or subtle)) end
	end
	local function redraw()
		if not multi then
			o.TextTruncate=o:IsFocused() and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
		end
		view:Paint()
	end
	o.Focused:Connect(redraw)
	o.FocusLost:Connect(redraw)
	redraw()
	return o,view
end

function Window:_tabField(parent,name,pos,size,value,placeholder)
	return field(parent,name,pos,size,placeholder,value,self,{Clearable=false})
end

local function paintButton(b,variant,c)
	local filled=variant=="Primary" or variant=="Danger"
	b.Caption.TextSize=filled and 18 or typeSize.value
	local bg=variant=="Danger" and danger or c
	b.BackgroundColor3=filled and bg or (variant=="Ghost" and c or white)
	b.BackgroundTransparency=variant=="Ghost" and .93 or 0
	b.Caption.TextColor3=filled and readable(bg) or (variant=="Ghost" and c:Lerp(ink,.3) or muted)
	local rim=b:FindFirstChild("Outline")
	if rim then rim.Enabled=not filled and variant~="Ghost" end
end

local function action(p,name,title,pos,size,variant,c,cb)
	local b=button(p,name,pos,size,white,11)
	text(b,"Caption",title,px(4,0),u(1,-8,1,0),17,ink,bold,Enum.TextXAlignment.Center)
	stroke(b,line,.2).Name="Outline"
	paintButton(b,variant,c)
	local wash=box(b,"Hover",px(0,0),full,ink,11)
	wash.BackgroundTransparency=1
	b.MouseEnter:Connect(function() move(wash,.12,{BackgroundTransparency=.94}) end)
	b.MouseButton1Down:Connect(function() move(wash,.07,{BackgroundTransparency=.84}) end)
	b.MouseButton1Up:Connect(function() move(wash,.12,{BackgroundTransparency=.94}) end)
	b.MouseLeave:Connect(function() move(wash,.14,{BackgroundTransparency=1}) end)
	if cb then onActivate(b,function() if b.Interactable then cb() end end) end
	return b
end

local function attach(group,row,opts,customBadge)
	local c={Frame=row,enabled=true,visible=true,group=group}
	if not customBadge then group:_badges(c,row.Label,opts.Badge) end
	function c:SetTooltip(value)
		group.window:SetTooltip(self.tooltipTarget or row,value)
		if self._updateHelp then self:_updateHelp() end
		return self
	end
	function c:GetTooltip() return group.window:GetTooltip(self.tooltipTarget or row) end
	function c:ShowTooltip() return group.window:ShowTooltip(self.tooltipTarget or row) end
	function c:HideTooltip()
		local s=group.window.tipSession
		if s and (s.target==row or s.target:IsDescendantOf(row)) then group.window:HideTooltip(true) end
		return self
	end
	local veil=box(row,"Disabled",px(1,1),u(1,-2,1,-2),white,12)
	veil.ZIndex,veil.BackgroundTransparency,veil.Visible=7,.5,false
	function c:SetEnabled(value)
		self.enabled=value==true
		if not self.enabled and self.heldBy then self.heldBy:Release() end
		if not self.enabled and self._deactivate then self:_deactivate() end
		veil.Visible=not self.enabled
		if self.shortcut or self.hasShortcut then group.window:_queueHUD() end
		row.Interactable=self.enabled and not self.loading
		for _,v in ipairs(row:GetDescendants()) do
			if v:IsA("UIDragDetector") then v.Enabled=self.enabled end
		end
		return self
	end
	function c:SetVisible(value)
		self.visible=value==true
		if not self.visible then self:HideTooltip() end
		if not self.visible and self._deactivate then self:_deactivate() end
		row:SetAttribute("Hidden",not self.visible)
		if self.shortcut then group.window:_queueHUD() end
		group:_flow()
		return self
	end
	function c:SetLabel(value)
		row.Label.Text=value
		if group.switchWidths and group.switchWidths[row] then
			group.switchWidths[row]=captionWidth(value,typeSize.label)
			group.page:_arrange()
		else
			group:_refit(row)
		end
		if self.shortcut then group.window:_queueHUD() end
		return self
	end
	if opts.Disabled then c:SetEnabled(false) end
	if opts.Visible==false then c:SetVisible(false) end
	return c
end

-- @studio Badges Window,Group,attach,text,new,px,u,corner,move,captionWidth,readable,white,ink,bold,hex,stroke,icon,plain
local tones={Success=hex("09845E"),Warning=hex("AE5B00"),Danger=hex("CC2849"),Info=hex("2458DC"),Neutral=hex("50617D"),Purple=hex("7546D8")}
local function clone(v) return type(v)=="table" and table.clone(v) or v end
local function options(v)
	if type(v)=="table" then return table.clone(v) end
	if v==true then return {Dot=true} end
	return {Text=v}
end

function Window:_patchBadge(v,patch)
	assert(type(patch)=="table","UpdateBadge expects an options table")
	local result=options(v)
	for key,val in pairs(patch) do result[key]=val end
	return result
end

local function bounded(v,default,lo,hi)
	if type(v)~="number" or v~=v then return default end
	return math.clamp(math.round(v),lo,hi)
end

function Window:_newBadge(parent)
	local node=text(parent,"Badge","",px(0,0),px(0,20),13,ink,bold,Enum.TextXAlignment.Center)
	node.AnchorPoint=Vector2.new(0,.5)
	node.Visible=false
	corner(node,10)
	local rim=stroke(node,ink,0,1)
	local pad=new("UIPadding",node,{})
	local win=self
	local state={node=node,width=0,spec={}}
	local function paint(accent)
		local spec=state.spec
		local color=spec.Color or tones[spec.Tone] or accent
		local solid=state.style=="Solid" or state.round
		local bg=state.round and color or spec.Background or (solid and color or color:Lerp(white,.86))
		local fg=spec.TextColor or (solid and readable(bg) or color:Lerp(ink,.34))
		node.BackgroundColor3,node.TextColor3=bg,fg
		rim.Color=spec.BorderColor or color
		if state.tint then state.tint(fg) end
	end
	self:_bind(paint)

	function state:fit(limit)
		local spec=self.spec
		local small=self.width>limit
		local dot=self.dot or (small and spec.Overflow~="Truncate")
		local width=dot and self.dotSize or math.min(self.width,limit)
		local height=dot and self.dotSize or self.height
		local visible=self.width>0 and width<=(limit+.01) and width>0 and not (small and spec.Overflow=="Hide")
		node.Visible=visible
		if not visible then return 0 end
		local showIcon=self.glyph and not dot and width>=self.iconSize+4
		local space=showIcon and self.caption~="" and self.iconSize+4 or 0
		local radius=dot and height/2 or bounded(spec.Radius,math.ceil(height/2),0,math.ceil(height/2))
		node.UICorner.CornerRadius=UDim.new(0,radius)
		node.Text=dot and "" or self.caption
		node.Size=px(width,height)
		pad.PaddingLeft=UDim.new(0,space)
		if self.glyph then
			self.glyph.Visible=showIcon
			self.glyph.Position=u(0,space==0 and width/2 or math.max(2,math.min(self.padding,(width-space)/2))+self.iconSize/2-space,.5,0)
		end
		if self.round~=dot then self.round=dot paint(win.accent) end
		rim.Enabled=not dot and self.border>0
		local alpha=dot and 0 or self.alpha
		if alpha~=self.target then
			self.target=alpha
			move(node,0,{BackgroundTransparency=alpha,TextTransparency=0})
		end
		return width+self.gap
	end

	function state:set(value)
		local spec=win:_patchBadge(win.badgeDefaults,options(value))
		for _,key in ipairs({"Color","TextColor","Background","BorderColor"}) do
			assert(not spec[key] or typeof(spec[key])=="Color3","Badge."..key.." must be Color3")
		end
		local raw=spec.Text
		local caption=raw and tostring(raw) or ""
		if type(raw)=="number" and type(spec.Max)=="number" and raw>spec.Max then caption=tostring(spec.Max).."+" end
		local height=bounded(spec.Height,20,14,26)
		local size=bounded(spec.TextSize,math.min(13,height-2),10,height-2)
		local font=spec.Font or bold
		assert(typeof(font)=="EnumItem" and font.EnumType==Enum.Font,"Badge.Font must be Enum.Font")
		local padding=bounded(spec.Padding,8,2,20)
		local iconSize=bounded(spec.IconSize,math.min(14,height-2),8,height-2)
		local span=spec.Icon and iconSize+(caption~="" and 4 or 0) or 0
		local width=game:GetService("TextService"):GetTextSize(plain(caption),size,font,Vector2.new(4096,64)).X
		local cap=bounded(spec.MaxWidth,98,24,180)
		width=math.clamp(width+2*padding+span,bounded(spec.MinWidth,math.min(height+2,cap),0,cap),cap)
		self.dot=spec.Dot==true
		self.dotSize=bounded(spec.DotSize,8,4,16)
		if self.dot then width=self.dotSize end
		if not value or spec.Visible==false or (raw==0 and spec.HideZero) or (not self.dot and caption=="" and not spec.Icon) then width=0 end
		self.width,self.gap=width,bounded(spec.Gap,7,0,20)
		self.spec,self.value,self.caption=spec,clone(value),caption
		self.style=spec.Style or (spec.Solid and "Solid" or "Soft")
		self.height,self.padding=height,padding
		self.alpha=typeof(spec.Transparency)=="number" and math.clamp(spec.Transparency,0,1) or (self.style=="Outline" and 1 or 0)
		self.border=bounded(spec.BorderWidth,self.style=="Outline" and 1 or 0,0,3)
		rim.Thickness=self.border
		node.TextSize,node.Font=size,font
		if self.iconId~=spec.Icon or self.iconSize~=iconSize then
			if self.glyph then self.glyph:Destroy() end
			self.iconId,self.iconSize,self.glyph,self.tint=spec.Icon,iconSize,nil,nil
			if spec.Icon then self.glyph,self.tint=icon(node,spec.Icon,px(0,0),iconSize,ink) end
		end
		paint(win.accent)
		self:fit(cap)
		if width>0 and win.speed>0 and spec.Animate~=false then
			move(node,0,{BackgroundTransparency=math.max(self.target,.6),TextTransparency=.65})
			move(node,win.speed,{BackgroundTransparency=self.target,TextTransparency=0})
		elseif width>0 then move(node,0,{BackgroundTransparency=self.target,TextTransparency=0}) end
	end
	return state
end

function Group:_badges(c,label,initial,right)
	local group,win,row=self,self.window,c.Frame
	local badge,pad
	local function layout()
		local width=label.AbsoluteSize.X/win.scale.Scale
		local gap=badge:fit(width-25-badge.gap)
		pad.PaddingRight=UDim.new(0,gap)
		local at=width-gap
		local align=badge.spec.Align or (right and "Right" or "Inline")
		if align=="Inline" and label.TextXAlignment==Enum.TextXAlignment.Left then
			at=math.min(at,captionWidth(label.Text,label.TextSize))
		end
		badge.node.Position=u(0,math.max(0,at)+badge.gap,.5,0)
	end
	function c:GetBadge() if badge then return clone(badge.value) end end
	function c:UpdateBadge(patch) return self:SetBadge(win:_patchBadge(self:GetBadge(),patch)) end
	function c:SetBadge(v)
		if not badge then
			if not v then return self end
			badge=win:_newBadge(label)
			pad=new("UIPadding",label,{})
			for _,key in ipairs({"AbsoluteSize","Text","TextSize"}) do
				label:GetPropertyChangedSignal(key):Connect(layout)
			end
		end
		badge:set(v)
		layout()
		if group.switchWidths and group.switchWidths[row] then
			row:SetAttribute("BadgeSpace",badge.width>0 and badge.width+badge.gap or 0)
			group.page:_arrange()
		end
		return self
	end
	if initial then c:SetBadge(initial) end
end

function Group:Badge(opts)
	local row,label=self:_row(opts)
	label.Size=u(1,-40,1,0)
	local c=attach(self,row,opts,true)
	local spec=opts.Badge
	if spec==nil then
		spec=table.clone(opts)
		spec.Visible=nil
	end
	self:_badges(c,label,spec,true)
	c.Set,c.Get,c.Update=c.SetBadge,c.GetBadge,c.UpdateBadge
	return c
end
-- @endstudio

local function control(group,row,opts,draw,normalize)
	local c=attach(group,row,opts)
	local win=group.window
	local expected=typeof(opts.Default)
	function c:Get() return copy(self.value) end
	function c:_normalize(value)
		assert(typeof(value)==expected,"Wrong type for "..tostring(opts.Label))
		if expected=="string" then assert(utf8.len(value),"Invalid UTF-8") end
		if expected=="number" then assert(value==value and math.abs(value)<math.huge,"Invalid number") end
		if normalize then return normalize(value) end
		return value
	end
	function c:Set(value,silent)
		local nextValue=copy(self:_normalize(value))
		local old=self.value
		self.value=nextValue
		draw(nextValue,old==nil)
		if self.shortcut or self.hasShortcut or (self.hotkeyReaders or 0)>0 then win:_queueHUD() end
		if not silent and not same(nextValue,old) and opts.Changed then opts.Changed(copy(nextValue),copy(old)) end
		return self
	end
	c:Set(opts.Default,true)
	c.default=c:Get()
	function c:Reset(silent) return self:Set(self.default,silent) end
	if opts.Flag then
		assert(type(opts.Flag)=="string" and not win.flags[opts.Flag],"Duplicate or invalid flag")
		win.flags[opts.Flag]=c
		table.insert(win.flagOrder,opts.Flag)
	end
	return c
end

function Window:GetControl(flag) return self.flags[flag] end

function Window:ExportConfig(pretty)
	local lines={}
	for _,flag in ipairs(self.flagOrder) do
		local v=self.flags[flag]:Get()
		if typeof(v)=="Color3" then v="#"..v:ToHex() end
		local key=HttpService:JSONEncode(flag)
		local value=HttpService:JSONEncode(v)
		table.insert(lines,(pretty and "  " or "")..key..(pretty and ": " or ":")..value)
	end
	if #lines==0 then return "{}" end
	return pretty and "{\n"..table.concat(lines,",\n").."\n}" or "{"..table.concat(lines,",").."}"
end

local function checkKeys(win,changes)
	-- Check the final map, allowing a swap such as K <-> J.
	local occupied=table.clone(win.usedKeys)
	for _,pair in ipairs(changes) do
		local c=pair[1]
		if c.shortcut then occupied[c:Get()]=nil end
	end
	for _,pair in ipairs(changes) do
		local c,v=pair[1],pair[2]
		if c.shortcut and v~="None" then
			if occupied[v] then return false,"快捷键 "..v.." 已被占用" end
			occupied[v]=c.shortcut
		end
	end
	return true
end

local function applyValues(win,changes,silent)
	local valid,why=checkKeys(win,changes)
	if not valid then return false,why end
	win:CancelListening()
	win:_releaseHolds()
	for _,pair in ipairs(changes) do
		local c=pair[1]
		if c.shortcut then
			win.usedKeys[c:Get()]=nil
			c.shortcut.Enabled=false
		end
	end
	for _,pair in ipairs(changes) do if pair[1].shortcut then pair[1]:Set(pair[2],silent) end end
	for _,pair in ipairs(changes) do if not pair[1].shortcut then pair[1]:Set(pair[2],silent) end end
	return true,#changes
end

local function sameSetting(c,a,b)
	if c.equals then return c.equals(a,b) end
	if not c.layoutLabel then return same(a,b) end
	return a.Collapsed==b.Collapsed and same(a.Position,b.Position)
		and same(a.Landscape,b.Landscape) and same(a.Portrait,b.Portrait)
end

-- Decode and validate independently of rendering or writing settings.
local function prepare(win,source)
	local ok,values=pcall(function() return HttpService:JSONDecode(source) end)
	if not ok or type(values)~="table" or not source:match("^%s*{") then
		return nil,"请粘贴完整的 JSON 配置对象"
	end
	local changes,preview={},{}
	for _,flag in ipairs(win.flagOrder) do
		local raw,c=values[flag],win.flags[flag]
		if raw~=nil then
			local name=c.layoutLabel or c.Frame.Label.Text
			local valid,value=pcall(function()
				if typeof(c.default)=="Color3" then
					assert(type(raw)=="string" and raw:match("^#%x%x%x%x%x%x$"))
					raw=hex(raw:sub(2))
				end
				local normalized=c:_normalize(raw)
				if c.validate then assert(c.validate(normalized)) end
				return normalized
			end)
			if not valid then return nil,"请检查「"..name.."」的值（"..flag.."）" end
			local old=c:Get()
			table.insert(changes,{c,value})
			if not sameSetting(c,old,value) then
				table.insert(preview,{Flag=flag,Label=name,Page=c.tabLayout and "导航" or c.layoutLabel and "悬浮组件" or c.group.page.title,
					Before=old,After=copy(value),Layout=c.layoutLabel})
			end
		end
	end
	if #changes==0 then return nil,"没有与当前窗口匹配的设置" end
	local safe,err=checkKeys(win,changes)
	if not safe then return nil,err end
	return changes,preview
end

function Window:PreviewConfig(source)
	local changes,report=prepare(self,source)
	if not changes then return false,report end
	return true,report,#changes
end

-- Each history record only owns the fields changed by this operation.
-- Later edits to those fields must never be overwritten by undo or redo.
local function pushRecord(stack,record)
	table.insert(stack,record)
	if #stack>15 then table.remove(stack,1) end
end

function Window:ImportConfig(source,silent)
	local changes,report=prepare(self,source)
	if not changes then return false,report end
	local ok,result=applyValues(self,changes,silent)
	if ok and #report>0 then
		pushRecord(self.undo,report)
		table.clear(self.redo)
	end
	return ok,result
end

local function restoreConfig(win,from,to,expected,target,silent)
	local record=from[#from]
	if not record then return false,"目前没有可恢复的配置" end
	local changes={}
	for _,part in ipairs(record) do
		local c=win.flags[part.Flag]
		if not c or c.layoutLabel~=part.Layout then return false,"「"..part.Label.."」已移除或替换" end
		if not sameSetting(c,c:Get(),part[expected]) then return false,"「"..part.Label.."」已修改，未覆盖当前设置" end
		local valid,value=pcall(function()
			local v=c:_normalize(part[target])
			assert(sameSetting(c,v,part[target]))
			return v
		end)
		if not valid then return false,"「"..part.Label.."」的可选范围已更改" end
		table.insert(changes,{c,value})
	end
	local ok,result=applyValues(win,changes,silent)
	if ok then pushRecord(to,table.remove(from)) end
	return ok,result
end

function Window:UndoConfig(silent)
	return restoreConfig(self,self.undo,self.redo,"After","Before",silent)
end

function Window:RedoConfig(silent)
	return restoreConfig(self,self.redo,self.undo,"Before","After",silent)
end

function Window:ConfigHistory()
	return #self.undo,#self.redo
end

function Window:ResetConfig(silent)
	local values={}
	for _,k in ipairs(self.flagOrder) do
		local c=self.flags[k]
		table.insert(values,{c,c.default})
	end
	return applyValues(self,values,silent)
end

local keyNames={
	LeftControl="LCtrl",RightControl="RCtrl",LeftShift="LShift",RightShift="RShift",
	LeftAlt="LAlt",RightAlt="RAlt",CapsLock="Caps",PageDown="PgDn",PageUp="PgUp",
	Return="Enter",Insert="Ins",Space="Space",Backquote="`",Semicolon=";",Quote="'",
	Comma=",",Period=".",Slash="/",BackSlash="\\",Minus="-",Equals="=",LeftBracket="[",RightBracket="]",
	Zero="0",One="1",Two="2",Three="3",Four="4",Five="5",Six="6",Seven="7",Eight="8",Nine="9",
	KeypadPeriod="Num.",KeypadDivide="Num/",KeypadMultiply="Num*",KeypadMinus="Num-",
	KeypadPlus="Num+",KeypadEnter="NumEnt",KeypadEquals="Num=",Print="PrtSc",
	ScrollLock="ScrLk",NumLock="Num",LeftMeta="LMeta",RightMeta="RMeta",
}
local function keyName(key)
	local num=key:match("^Keypad(%a+)$")
	if num and keyNames[num] then return "Num"..keyNames[num] end
	return keyNames[key] or key
end

-- @studio Keybinds Window,Group,control,field,UserInputService,new,box,px,pct,u,full,center,button,text,icon,stroke,corner,hover,move,onActivate,scroll,readable,ink,white,muted,subtle,line,glass,medium,bold,regular,danger,plain,captionWidth,keyName
-- A capture listens for one key. Assigned shortcuts still use non-sinking InputActions.
local allowedKeys={}
local ordered={}
for _,k in ipairs(Enum.KeyCode:GetEnumItems()) do
	local n=k.Name
	if k.Value>0 and k.Value<1000 and n~="Escape" and n~="Backspace" and n~="Delete"
		and n~="Left" and n~="Right" and n~="Unknown" and not n:match("^World") then
		allowedKeys[n]=k
		table.insert(ordered,n)
	end
end
local function priority(name)
	if #name==1 and name:match("%u") then return 1 end
	if name:match("^F%d+$") then return 2 end
	if keyName(name):match("^%d$") then return 3 end
	if name:match("^Keypad") then return 5 end
	return 4
end
table.sort(ordered,function(a,b)
	local x,y=priority(a),priority(b)
	if x~=y then return x<y end
	if x==4 then return a<b end
	return allowedKeys[a].Value<allowedKeys[b].Value
end)

function Window:CancelListening()
	local capture=self.listening
	if not capture then return end
	self.listening=nil
	for _,signal in ipairs(capture.signals) do signal:Disconnect() end
	if capture.timeout then task.cancel(capture.timeout) end
	if capture.button.Parent then capture.paint() end
end

function Window:_releaseHolds()
	for bind in pairs(table.clone(self.heldKeys)) do bind:Release() end
end

function Window:Toggle()
	self:SetVisible(not self.frame.Visible or self.mini==true)
end

local function conflict(win,name)
	local owner=win.keyOwners[win.usedKeys[name]]
	return owner and plain(owner.Frame.Label.Text) or "其他操作"
end

local function picker(c,win,changeMode)
	local layer=win:_sheet("选择按键","key",470,450)
	local body=layer.body
	body.CanvasSize=px(0,0)
	body.ScrollingEnabled=false
	local search=field(body,"Query",px(4,4),u(1,-164,0,38),"搜索键位","",win,{Icon="search"})
	local reset=button(body,"Reset",u(1,-152,0,4),px(78,38),white,10)
	text(reset,"Title","恢复默认",px(0,0),full,14,muted,bold,Enum.TextXAlignment.Center)
	hover(reset,.38)
	local clear=button(body,"Clear",u(1,-66,0,4),px(62,38),danger:Lerp(white,.91),10)
	text(clear,"Title","清除",px(0,0),full,15,danger,bold,Enum.TextXAlignment.Center)
	hover(clear,.38)
	local status=text(body,"Status","",px(7,45),u(1,changeMode and -110 or -14,0,33),14,subtle,medium)
	if changeMode then
		local swap=button(body,"Mode",u(1,-98,0,47),px(94,28),win.accent:Lerp(white,.89),9)
		local caption=text(swap,"Label","",px(0,0),full,14,win.accent:Lerp(ink,.22),bold,Enum.TextXAlignment.Center)
		local function refreshMode()
			caption.Text=c.mode=="Hold" and "按住生效" or "按下切换"
		end
		onActivate(swap,function()
			if layer.closed then return end
			c:SetMode(c.mode=="Hold" and "Toggle" or "Hold")
			refreshMode()
		end)
		refreshMode()
	end
	local list=scroll(body,"Keyboard")
	list.Position,list.Size=px(3,80),u(1,-6,1,-80)
	list.ScrollBarThickness=2
	local cells={}
	local function choose(name)
		if layer.closed or win.layers[#win.layers]~=layer or not c.enabled then return end
		local ok=c:Set(name)
		if ok then layer:Close("select") return end
		status.TextColor3=danger
		status.Text=keyName(name).." 已分配给「"..conflict(win,name).."」"
	end
	onActivate(reset,function() choose(c.default) end)
	onActivate(clear,function() choose("None") end)
	local function refresh()
		if layer.closed then return end
		local q=search.Text:lower():match("^%s*(.-)%s*$")
		local area=layer.panel.Size.X.Offset-45
		local columns=math.clamp(math.floor(area/59),3,7)
		local pitch=area/columns
		local n=0
		for _,name in ipairs(ordered) do
			local short=keyName(name)
			if not (name.." "..short):lower():find(q,1,true) then continue end
			n+=1
			local slot=cells[n]
			if not slot then
				local b=button(list,"Key"..n,px(0,0),px(50,36),white,9)
				local label=text(b,"Label","",px(3,0),u(1,-6,1,0),14,ink,bold,Enum.TextXAlignment.Center)
				label.TextScaled=true
				new("UITextSizeConstraint",label,{MinTextSize=9,MaxTextSize=15})
				local dot=box(b,"Occupied",u(1,-9,0,4),px(5,5),danger,4)
				slot={button=b,label=label,dot=dot}
				cells[n]=slot
				onActivate(b,function() choose(slot.name) end)
				hover(b,.28)
			end
			local selected=name==c:Get()
			local used=not selected and win.usedKeys[name]~=nil
			local b=slot.button
			slot.name,slot.label.Text,slot.dot.Visible=name,short,used
			b.Position=px((n-1)%columns*pitch,math.floor((n-1)/columns)*44)
			b.Size,b.Visible=px(pitch-6,38),true
			b.BackgroundColor3=selected and win.accent or white
			slot.label.TextColor3=selected and readable(win.accent) or (used and subtle or ink)
		end
		for i=n+1,#cells do cells[i].button.Visible=false end
		list.CanvasSize=px(0,math.ceil(n/columns)*44)
		list.CanvasPosition=Vector2.zero
		status.TextColor3=subtle
		status.Text=n==0 and "没有匹配的键位" or ("当前  "..keyName(c:Get()).."     /     红点表示已占用")
	end
	search:GetPropertyChangedSignal("Text"):Connect(refresh)
	layer.panel:GetPropertyChangedSignal("Size"):Connect(refresh)
	refresh()
	return layer
end

local modeLabel={Hold="按住生效",Toggle="按下切换",Press="单次触发"}
function Group:Keybind(options)
	local opts=table.clone(options)
	local win,owningPage=self.window,self.page
	local target=opts.Target
	local mode=opts.Mode or ((target or opts.WindowToggle) and "Toggle" or "Press")
	assert(modeLabel[mode],"Expected Hold, Toggle or Press")
	assert(not target or (target.group and target.group.window==win and type(target:Get())=="boolean"),"Expected a boolean target in this window")
	assert(mode~="Hold" or not opts.WindowToggle,"Hold cannot toggle a window")
	assert(mode~="Toggle" or target or opts.WindowToggle,"Toggle requires Target or WindowToggle")
	assert(mode~="Press" or not (target or opts.WindowToggle),"Press is for standalone actions")
	local timeout=math.clamp(opts.ListenTimeout or 10,0,120)
	local shortcut=table.clone(win.shortcutDefaults)
	if type(opts.TouchShortcut)=="table" then
		for k,v in pairs(opts.TouchShortcut) do shortcut[k]=v end
	end
	local function mobile()
		return opts.TouchShortcut~=false and (shortcut.Desktop or UserInputService.PreferredInput==Enum.PreferredInput.Touch)
	end
	local function normalize(name)
		if name=="None" then return name end
		assert(allowedKeys[name],"Unsupported key "..tostring(name))
		return name
	end
	if typeof(opts.Default)=="EnumItem" then
		assert(opts.Default.EnumType==Enum.KeyCode,"Expected Enum.KeyCode")
		opts.Default=opts.Default.Name
	end
	opts.Default=normalize(opts.Default or "None")
	assert(not win.usedKeys[opts.Default],"Key already bound: "..opts.Default)
	local row,label=self:_row(opts,win.compact and 58 or 66)
	local right=opts.Picker==false and 112 or 149
	label.Position,label.Size=px(18,5),u(1,-right-18,0,25)
	local hint=text(row,"Hint","",px(19,29),u(1,-right-18,0,22),13,subtle,medium)
	local b=button(row,"Bind",u(1,-right,.5,-17),px(92,34),white,10)
	local rim=stroke(b,line,.15,1)
	local caption=text(b,"Caption","",px(4,0),u(1,-8,1,0),15,ink,bold,Enum.TextXAlignment.Center)
	caption.TextScaled=true
	new("UITextSizeConstraint",caption,{MinTextSize=10,MaxTextSize=15})
	local timer=box(b,"Countdown",u(0,8,1,-3),px(0,2),white,1)
	local input=new("InputAction",win.keys,{Name="Shortcut",Type=Enum.InputActionType.Bool,Enabled=false})
	local binding=new("InputBinding",input,{Name="Key"})
	local c
	local over=false
	local function paint(name)
		local capture=win.listening
		local listening=capture and capture.button==b
		local value=name or c:Get()
		local empty=value=="None"
		local accent=opts.Color or win.accent
		local warning=listening and capture.problem
		local color=warning and danger or accent
		local down=c and (c.down or c.flash)
		local pinned=c and c.touchButton~=nil
		local filled=listening or down or pinned
		local t=win.speed*.8
		move(b,t,{BackgroundColor3=filled and color or (over and accent:Lerp(white,.91) or glass)})
		move(rim,t,{Color=filled and color or (over and accent or line),Transparency=filled and .75 or .21})
		caption.Text=listening and "请按键…" or pinned and "移除快捷键" or (mobile() and empty and "添加快捷键") or keyName(value)
		caption.TextColor3=filled and readable(color) or (empty and subtle or ink)
		hint.Text=warning or (listening and "再点取消 · 删除键清除" or (opts.Hint or (mobile() and (pinned and "长按快捷键移动" or "点键帽添加快捷键")) or modeLabel[mode]))
		hint.TextColor3=warning and danger or (listening and accent or subtle)
		timer.Visible=listening==true and timeout>0 and win.speed>0
		timer.BackgroundColor3=readable(color)
	end
	local function assign(name)
		if name~="None" and win.usedKeys[name] and win.usedKeys[name]~=input then error("Key already bound: "..name) end
		if input.Enabled then win.usedKeys[binding.KeyCode.Name]=nil end
		input.Enabled=false
		if name~="None" then
			win.usedKeys[name]=input
			binding.KeyCode=allowedKeys[name]
			input.Enabled=true
		end
		paint(name)
	end
	c=control(self,row,opts,assign,normalize)
	c.shortcut,c.mode=input,mode
	win.keyOwners[input]=c
	win:_bind(function() paint() end)
	b.MouseEnter:Connect(function() over=true paint() end)
	b.MouseLeave:Connect(function() over=false paint() end)
	c.target,c.windowToggle=opts.Target,opts.WindowToggle==true
	c.showInHotkeys=opts.ShowInHotkeys
	function c:SetHotkeyLabel(value)
		assert(value==nil or type(value)=="string","Expected a label or nil")
		self.hotkeyLabel=value
		win:_queueHUD()
		return self
	end
	function c:SetHotkeyValue(value)
		if value==self.hotkeyValue then return self end
		if type(value)=="table" then
			assert(value.group and value.group.window==win and value.Get and
				(type(value.value)=="number" or type(value.value)=="string"),
				"Expected a number or text control from this window")
			value.hotkeyReaders=(value.hotkeyReaders or 0)+1
		end
		local old=self.hotkeyValue
		if type(old)=="table" then old.hotkeyReaders-=1 end
		self.hotkeyValue=value
		win:_queueHUD()
		return self
	end
	c:SetHotkeyLabel(opts.HotkeyLabel)
	c:SetHotkeyValue(opts.HotkeyValue)
	if c.target then c.target.hasShortcut=true end
	table.insert(win.bindings,c)
	function c:SetShowInHotkeys(show)
		self.showInHotkeys=show
		win:_queueHUD()
		return self
	end
	win:_queueHUD()
	local set=c.Set
	function c:Set(value,silent)
		if typeof(value)=="EnumItem" then
			if value.EnumType~=Enum.KeyCode then return false,"不支持此键" end
			value=value.Name
		end
		if value==nil then value="None" end
		if win.listening and win.listening.button==b then win:CancelListening() end
		if value~="None" and not allowedKeys[value] then return false,"不支持此键" end
		if value~="None" and win.usedKeys[value] and win.usedKeys[value]~=input then return false,"按键已占用" end
		self:Release()
		return set(self,value,silent)
	end
	function c:Clear() return self:Set("None") end
	function c:IsListening() return win.listening~=nil and win.listening.button==b end
	function c:Cancel()
		if self:IsListening() then win:CancelListening() end
		return self
	end
	local function available()
		return not win.dead and c.enabled and c.visible and row.Visible and win:_activePage()==owningPage
			and win.frame.Visible and not win.mini and not win.popup and #win.layers==0
	end
	function c:OpenPicker()
		if not available() then return end
		local layer=picker(self,win,target~=nil and not self.windowToggle and opts.AllowModeChange~=false)
		self.picker=layer
		layer.onClose=function() self.picker=nil end
		return layer
	end
	function c:Listen()
		if self:IsListening() then self:Cancel() return false end
		if not available() then return false end
		win:CancelListening()
		win:_releaseHolds()
		local state={button=b,signals={},paint=paint}
		win.listening=state
		paint()
		local function cancel()
			if win.listening==state then win:CancelListening() end
		end
		if timeout>0 then
			state.timeout=task.delay(timeout,function() state.timeout=nil cancel() end)
			move(timer,0,{Size=u(1,-16,0,2)})
			move(timer,timeout,{Size=px(0,2)},Enum.EasingStyle.Linear)
		end
		local function listen(signal,fn) table.insert(state.signals,signal:Connect(fn)) end
		listen(UserInputService.TextBoxFocused,cancel)
		listen(UserInputService.WindowFocusReleased,cancel)
		listen(game:GetService("GuiService").MenuOpened,cancel)
		listen(UserInputService.InputBegan,function(io,processed)
			if win.listening~=state or io.UserInputType~=Enum.UserInputType.Keyboard then return end
			local name=io.KeyCode.Name
			if name=="Escape" then cancel() return end
			if UserInputService:GetFocusedTextBox() then return end
			if name=="Backspace" or name=="Delete" then cancel() c:Clear() return end
			if processed or not allowedKeys[name] then return end
			if win.usedKeys[name] and win.usedKeys[name]~=input then
				state.problem=keyName(name).." 已用于 "..conflict(win,name)
				paint()
				return
			end
			win.capturedKey=name
			cancel()
			c:Set(name)
		end)
		return true
	end
	c.shortcutLocations={}
	function c:GetShortcut() return self.touchButton end
	function c:SetShortcut(enabled,patch)
		if win.dead then return self end
		if patch then
			if patch.Position~=nil then table.clear(self.shortcutLocations) end
			for k,v in pairs(patch) do shortcut[k]=v end
		end
		local widget=self.touchButton
		if enabled then
			self:Cancel()
			if widget then
				if patch then widget:Configure(patch) end
				return self
			end
			win:_shortcut(self,shortcut,paint)
		elseif widget then
			widget:Destroy()
		else return self end
		if opts.ShortcutChanged then opts.ShortcutChanged(enabled==true,self.touchButton) end
		return self
	end
	function c:ToggleShortcut() return self:SetShortcut(self.touchButton==nil) end
	onActivate(b,function(io)
		if c:IsListening() then c:Cancel() return end
		if c.touchButton or mobile() or (opts.TouchShortcut~=false and io and io.UserInputType==Enum.UserInputType.Touch) then
			c:ToggleShortcut()
		else c:Listen() end
	end)
	if opts.Picker~=false then
		local open=button(row,"Picker",u(1,-51,.5,-17),px(34,34),glass,10)
		icon(open,"grid",pct(.5,.5),17,muted)
		hover(open,.5)
		onActivate(open,function() c:OpenPicker() end)
	end
	function c:Release()
		if not self.down then return false end
		self.down,self.touchHeld=false,false
		win.heldKeys[self]=nil
		if target and target.heldBy==self then
			target.heldBy=nil
			if target:Get()~=self.previous then target:Set(self.previous) end
		end
		paint()
		win:_queueHUD()
		if opts.Released then opts.Released(self:Get()) end
		return true
	end
	function c:_deactivate()
		self:Cancel()
		self:Release()
		if self.picker then self.picker:Close("cancel") end
		if not self.visible and self.touchButton then self:SetShortcut(false) end
	end
	row:GetPropertyChangedSignal("Visible"):Connect(function() if not row.Visible then c:Cancel() end end)
	function c:GetMode() return mode end
	function c:SetMode(value)
		if value==mode then return self end
		if not modeLabel[value] or self.windowToggle or (target and value=="Press") or (not target and value=="Toggle") then
			return false,"该操作不支持此模式"
		end
		self:Cancel()
		self:Release()
		mode,self.mode,self.flash=value,value,nil
		paint()
		win:_queueHUD()
		if opts.ModeChanged then opts.ModeChanged(value) end
		return self
	end
	function c:Press()
		if win.dead or not c.enabled or win.listening or win.popup or #win.layers>0
			or UserInputService:GetFocusedTextBox() or game:GetService("GuiService").MenuIsOpen
			or (target and (not target.enabled or target.heldBy)) or self.down then return false end
		if mode=="Hold" then
			self.down=true
			win.heldKeys[self]=true
			if target then
				self.previous=target:Get()
				target.heldBy=self
				if not self.previous then target:Set(true) end
			end
			paint()
			win:_queueHUD()
		else
			if c.windowToggle then win:Toggle() end
			if target then target:Set(not target:Get()) end
			local token={}
			c.flash=token
			paint()
			win:_queueHUD()
			task.delay(.25,function()
				if not win.dead and c.flash==token then c.flash=nil paint() win:_queueHUD() end
			end)
		end
		if opts.Activated then opts.Activated(c:Get()) end
		return true
	end
	function c:Trigger()
		if not self:Press() then return false end
		if mode=="Hold" then self:Release() end
		return true
	end
	input.Pressed:Connect(function()
		if win.capturedKey~=c:Get() and c:Get()~="None" then c:Press() end
	end)
	input.Released:Connect(function() if c.down and not c.touchHeld then c:Release() end end)
	if shortcut.Enabled and opts.TouchShortcut~=false then c:SetShortcut(true) end
	return c
end
-- @endstudio

-- Modal layers are owned by the window. Back removes only the top layer.
local Layer={}
Layer.__index=Layer
function Layer:_layout()
	local win=self.win
	local scale=math.clamp(win.scale.Scale,.82,1.12)
	local safe=win.safe.AbsoluteSize/scale
	local w=math.min(self.width,safe.X-24)
	local h=math.min(self.height,safe.Y-20)
	self.scale.Scale=scale
	self.panel.Size=px(w,h)
	local dim=self.root.Dim
	dim.Position,dim.Size,dim.UIScale.Scale=win.frame.Position,win.frame.Size,win.scale.Scale
end

function Layer:Close(reason)
	if self.closed then return end
	local win=self.win
	local i=table.find(win.layers,self)
	if not i then return end
	local closed={}
	for j=#win.layers,i,-1 do
		local old=table.remove(win.layers)
		old.closed=true
		old.root:Destroy()
		table.insert(closed,old)
	end
	local top=win.layers[#win.layers]
	if top then
		top.panel.Position=u(.5,-22,.5,0)
		top.root.Visible=true
		move(top.panel,win.speed*1.2,{Position=pct(.5,.5)})
	else
		win.frame.Interactable=true
		move(win.scrim,win.speed,{BackgroundTransparency=1})
	end
	for _,old in ipairs(closed) do
		if old.onClose then old.onClose(reason or "cancel") end
	end
end

function Window:_sheet(title,symbol,w,h,options)
	options=options or {}
	self:_releaseHolds()
	self:_dismissPopup()
	local top=self.layers[#self.layers]
	if top then top.root.Visible=false else self.frame.Interactable=false end
	local root=box(self.safe,"Modal"..(#self.layers+1),px(0,0),full)
	root.ZIndex=32
	local shade=button(root,"Backdrop",px(-160,-160),u(1,320,1,320),ink)
	shade.BackgroundTransparency=1
	local dim=box(root,"Dim",self.frame.Position,self.frame.Size,ink,23)
	dim.AnchorPoint,dim.BackgroundTransparency=center,1
	new("UIScale",dim,{Scale=self.scale.Scale})
	move(dim,self.speed,{BackgroundTransparency=.8})
	move(self.scrim,self.speed,{BackgroundTransparency=.86})
	local panel=box(root,"Panel",pct(.5,.5),px(w,h),glass,20)
	panel.Active,panel.AnchorPoint=true,center
	local scale=new("UIScale",panel,{Scale=1})
	stroke(panel,white,0,1.5)
	local layer=setmetatable({root=root,panel=panel,win=self,scale=scale,width=w,height=h,onClose=options.Closed},Layer)
	table.insert(self.layers,layer)
	local c=options.Danger and danger or self.accent
	local badge=button(panel,"Badge",px(18,15),px(36,36),c:Lerp(white,.88),12)
	badge.Interactable=top~=nil
	icon(badge,top and "left" or symbol or "message",pct(.5,.5),21,c)
	if top then badge.Activated:Connect(function() layer:Close("back") end) end
	text(panel,"Title",title,px(65,0),u(1,-121,0,66),21,ink,bold)
	local close=button(panel,"Close",u(1,-49,0,16),px(34,34),white,18)
	icon(close,"close",pct(.5,.5),16,muted)
	close.Activated:Connect(function() layer:Close("cancel") end)
	if options.Dismissible~=false then shade.Activated:Connect(function() layer:Close("cancel") end) end
	layer.body=scroll(panel,"Content")
	layer.body.Size=u(1,-32,1,-(options.Footer and 136 or 80))
	layer.body.Position=px(16,64)
	layer.body.CanvasSize=px(0,h-(options.Footer and 136 or 80))
	layer:_layout()
	if self.speed>0 then
		panel.Position=top and u(.5,32,.5,0) or u(.5,0,.5,20)
		move(panel,self.speed*1.25,{Position=pct(.5,.5)})
		local target=scale.Scale
		scale.Scale=target*.96
		move(scale,self.speed*1.3,{Scale=target},Enum.EasingStyle.Back)
	end
	return layer
end

function Layer:Buttons(list)
	local n=#list
	assert(n>0 and n<=3,"Use 1 to 3 dialog buttons")
	self.actions={}
	local bar=box(self.panel,"Actions",u(0,18,1,-60),u(1,-36,0,42))
	for i,item in ipairs(list) do
		local function click()
			if self.closed or self.busy or self.win.layers[#self.win.layers]~=self then return false end
			self.busy=true
			local ok,keep=pcall(function() if item.Activated then return item.Activated(self) end end)
			self.busy=false
			if not ok then warn(keep) return false end
			if keep~=false and not self.closed then self:Close(item.Id or "submit") end
			return keep~=false
		end
		local id=item.Id or ("Action"..i)
		self.actions[id]=click
		local button=action(bar,id,item.Label,u((i-1)/n,8*(i-1)/n,0,0),
			u(1/n,-8*(n-1)/n,1,0),item.Variant or (i==n and "Primary" or "Secondary"),self.win.accent,click)
		if item.Disabled then button.Interactable=false button.Caption.TextTransparency=.55 end
	end
end

function Layer:Activate(id)
	if self.closed or not self.actions or not self.actions[id] or not self.panel.Actions[id].Interactable then return false end
	return self.actions[id]()
end

local function pairActions(opts,submit)
	return {
		{Id="Cancel",Label=opts.CancelText or "取消"},
		{Id="Confirm",Label=opts.ConfirmText or "确定",Variant=opts.Danger and "Danger" or "Primary",Activated=submit}
	}
end

function Window:Dialog(opts)
	local prompt=opts.Input
	local custom=opts.Render
	local contentHeight=opts.ContentHeight or (prompt and 132 or 70)
	local layer=self:_sheet(opts.Title or "提示",opts.Icon or (opts.Danger and "alert" or "message"),
		opts.Width or 410,136+contentHeight,{Danger=opts.Danger,Footer=true,Dismissible=opts.Dismissible,
		Closed=function(why)
			if (why=="cancel" or why=="back" or why=="Cancel") and opts.Cancelled then opts.Cancelled() end
			if opts.Closed then opts.Closed(why) end
		end})
	local body=layer.body
	if custom then
		custom(body,layer)
	else
		local t=wrap(body,"Message",opts.Message or "",px(6,1),u(1,-12,0,prompt and 47 or contentHeight-8),18,muted)
		t.TextYAlignment=Enum.TextYAlignment.Top
		if prompt then
			layer.field,layer.editor=field(body,"Input",px(4,50),u(1,-8,0,42),opts.Placeholder,opts.Default,self,
				{Icon=opts.InputIcon or "type",Clearable=opts.Clearable})
			layer.error=text(body,"Error","",px(5,94),u(1,-10,0,28),16,danger)
			layer.field:GetPropertyChangedSignal("Text"):Connect(function()
				layer.error.Text=""
				layer.editor:Paint(false)
			end)
		end
	end
	local function submit()
		local value=prompt and layer.field.Text or nil
		if prompt and opts.Validate then
			local valid,why=opts.Validate(value)
			if not valid then layer.editor:Paint(true) layer.error.Text=why or "请检查输入内容" return false end
		end
		if opts.Confirmed then return opts.Confirmed(value,layer) end
	end
	local buttons=opts.Buttons or pairActions(opts,submit)
	if opts.Alert then buttons={buttons[#buttons]} end
	layer:Buttons(buttons)
	if layer.field and prompt and not opts.Buttons then
		layer.field.FocusLost:Connect(function(enter)
			if enter and opts.SubmitOnEnter~=false and not opts.Danger then layer:Activate("Confirm") end
		end)
		if opts.AutoFocus then task.defer(function()
			if not layer.closed and self.layers[#self.layers]==layer then layer.field:CaptureFocus() end
		end) end
	end
	return layer
end

function Window:Confirm(opts) return self:Dialog(opts) end
function Window:Alert(opts)
	local copyOpts=table.clone(opts)
	copyOpts.Alert=true
	return self:Dialog(copyOpts)
end
function Window:Prompt(opts)
	local copyOpts=table.clone(opts)
	copyOpts.Input=true
	return self:Dialog(copyOpts)
end

function Window:Menu(opts)
	local layer=self:_sheet(opts.Title or "更多操作",opts.Icon or "stack",390,80+60*#opts.Items,opts)
	local root=self.layers[1]
	for i,item in ipairs(opts.Items) do
		local color=item.Danger and danger or self.accent
		local b=button(layer.body,item.Id or ("Item"..i),px(2,60*(i-1)+2),u(1,-5,0,54),white,12)
		b.BackgroundTransparency=.1
		hover(b,.41)
		local hasHint=item.Hint and item.Hint~=""
		icon(b,item.Icon or (item.Children and "stack" or "controls"),u(0,24,.5,0),19,color)
		text(b,"Label",item.Label,px(46,hasHint and 4 or 0),u(1,-80,0,hasHint and 23 or 54),18,item.Danger and danger or ink,medium)
		if hasHint then text(b,"Hint",item.Hint,px(46,26),u(1,-74,0,22),15,subtle,regular) end
		if item.Children then icon(b,"right",u(1,-20,.5,0),16,subtle) end
		if item.Disabled then
			b.Interactable=false
			b.Label.TextColor3=line
		end
		b.Activated:Connect(function()
			if item.Disabled or layer.closed then return end
			if item.Children then self:Menu({Title=item.Label,Items=item.Children}) return end
			if not item.KeepOpen then root:Close("select") end
			if item.Activated then item.Activated(layer) end
		end)
	end
	return layer
end

function Group:Button(opts)
	local inset=self.window.compact and 6 or 12
	local row=self:_row({Label="",Id=opts.Id,Searchable=opts.Searchable,Keywords=opts.Keywords},40+2*inset)
	row:SetAttribute("SearchLabel",opts.Label)
	local win=self.window
	local c=attach(self,row,opts,true)
	local side=opts.Secondary
	local gap=opts.Items and 51 or (side and (side.Width or 108)+8 or 0)
	local function run()
		if c.loading or not c.enabled then return end
		if opts.Activated then opts.Activated(c)
		elseif opts.Items then win:Menu({Title=opts.Label,Items=opts.Items}) end
	end
	local main=action(row,"Main",opts.Label,px(18,inset),u(1,-36-gap,0,40),opts.Variant or "Primary",win.accent,run)
	self:_badges(c,main.Caption,opts.Badge)
	if side and side.Tooltip then c.tooltipTarget=main end
	if opts.Tooltip then c:SetTooltip(opts.Tooltip) end
	local spinner=box(main,"Busy",u(0,20,.5,0),px(16,16),nil,10)
	spinner.AnchorPoint,spinner.Visible=center,false
	local ring=stroke(spinner,white,0,2)
	new("UIGradient",ring,{Transparency=NumberSequence.new(1,0)})
	local spin=TweenService:Create(spinner,TweenInfo.new(.82,Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1),{Rotation=360})
	local function refresh(color)
		paintButton(main,opts.Variant or "Primary",color)
		ring.Color=main.Caption.TextColor3
	end
	win:_bind(refresh)
	if opts.Items then
		local arrow=button(row,"More",u(1,-61,0,inset),px(43,40),white,10)
		icon(arrow,"down",pct(.5,.5),16,muted)
		stroke(arrow,line,.25)
		onActivate(arrow,function()
			if c.enabled and not c.loading then win:Menu({Title=opts.MenuTitle or opts.Label,Items=opts.Items}) end
		end)
	elseif side then
		local second=action(row,"Secondary",side.Label,u(1,-gap-10,0,inset),px(gap-8,40),
			side.Variant or "Secondary",win.accent,function()
				if c.enabled and not c.loading and side.Activated then side.Activated(c) end
			end)
		if side.Tooltip then win:SetTooltip(second,side.Tooltip) end
		win:_bind(function(color) paintButton(second,side.Variant or "Secondary",color) end)
	end
	function c:SetLabel(value)
		opts.Label=value
		row:SetAttribute("SearchLabel",value)
		if not self.loading then main.Caption.Text=value end
		return self
	end
	function c:SetLoading(value,caption)
		self.loading=value
		self.busyCaption=caption
		row.Interactable=self.enabled and not value
		main.Caption.Text=value and (caption or "处理中…") or opts.Label
		local show=value and win.speed>0 and main.AbsoluteSize.X/win.scale.Scale>118
		spinner.Visible=show
		main.Caption.Position=px(show and 27 or 4,0)
		main.Caption.Size=u(1,show and -31 or -8,1,0)
		if show then spin:Play() else spin:Cancel() end
		return self
	end
	win.gui:GetAttributeChangedSignal("ReducedMotion"):Connect(function()
		if c.loading then c:SetLoading(true,c.busyCaption) end
	end)
	main.Destroying:Connect(function() spin:Cancel() end)
	return c
end

function Group:Submenu(opts)
	local o=table.clone(opts)
	o.Variant=o.Variant or "Secondary"
	return self:Button(o)
end

function Group:Checkbox(opts)
	local row,label=self:_row(opts,self.window.compact and 44 or 52)
	local b=button(row,"Checkbox",px(0,0),full)
	label.Size=u(1,-77,1,0)
	local markBox=box(b,"Box",u(1,-29,.5,0),px(22,22),white,7)
	markBox.AnchorPoint=center
	local rim=stroke(markBox,line)
	local tick,tintTick=icon(markBox,"check",pct(.5,.5),16,white)
	opts.Default=opts.Default==true
	local function paint(on,initial)
		local win=self.window
		local t=initial and 0 or win.speed
		move(markBox,t,{BackgroundColor3=on and win.accent or white})
		move(rim,t,{Color=on and win.accent or line})
		tintTick(readable(win.accent))
		if not initial then pulse(markBox,win,true) end
		tick.Visible=on
	end
	local c=control(self,row,opts,paint)
	self.window:_bind(function() paint(c:Get(),true) end)
	onActivate(b,function() c:Set(not c:Get()) end)
	return c
end

local function finite(v)
	return type(v)=="number" and v==v and math.abs(v)<math.huge
end

local function bounds(lo,hi,step)
	assert(finite(lo) and finite(hi) and finite(step) and hi>lo and step>0,"Invalid numeric range")
	return function(n)
		assert(finite(n),"Invalid number")
		if n<=lo then return lo elseif n>=hi then return hi end
		local snapped=lo+math.round((n-lo)/step)*step
		if math.abs(hi-n)<math.abs(snapped-n) then return hi end
		return math.clamp(tonumber(string.format("%.12g",snapped)),lo,hi)
	end
end

-- Mouse placement can move the caret again after Focused. Re-select once
-- after that layout pass, unless the player has already changed the text.
local function selectText(entry)
	local initial=entry.Text
	local function selectAll()
		if entry.Parent and entry:IsFocused() and entry.Text==initial then
			entry.CursorPosition=#initial+1
			entry.SelectionStart=1
		end
	end
	selectAll()
	task.delay(.045,selectAll)
end

local function editNumber(entry,get,set,format)
	local function show() entry.Text=format(get()) end
	entry.Focused:Connect(function()
		entry.Text=tostring(get())
		selectText(entry)
	end)
	entry.FocusLost:Connect(function()
		local n=tonumber(entry.Text)
		if finite(n) then set(n) end
		show()
	end)
	return show
end

local function slider(group,opts,dual)
	opts=table.clone(opts)
	local tight=group.window.compact
	local row,caption=group:_row(opts,opts.Height or (tight and 66 or 84))
	local win=group.window
	local lo,hi,step=opts.Min or 0,opts.Max or 100,opts.Step or 1
	local snap=bounds(lo,hi,step)
	local gap=dual and (opts.MinGap or 0) or 0
	assert(gap>=0 and gap<=hi-lo,"Invalid MinGap")
	local count=dual and 2 or 1
	local function normalize(n)
		if not dual then return snap(n) end
		assert(#n==2 and finite(n[1]) and finite(n[2]),"Range needs two numbers")
		local a,b=snap(math.min(n[1],n[2])),snap(math.max(n[1],n[2]))
		if b-a<gap then b=math.min(hi,a+gap) a=math.max(lo,b-gap) end
		return {a,b}
	end
	opts.Default=opts.Default or (dual and {lo,hi} or lo)
	local width=dual and 65 or 79
	local function format(n) return string.format("%.8g",n)..(opts.Unit or "") end
	caption.Size=u(1,dual and -193 or -123,0,tight and 38 or 46)
	local entries,thumbs,halos={},{},{}
	for i=1,count do
		local x=-18-width-(count-i)*(width+19)
		local entry=field(row,i==1 and "Value" or "Upper",u(1,x,0,tight and 5 or 8),px(width,tight and 28 or 31),"",nil,win,{Compact=true})
		entry.TextXAlignment,entry.TextSize,entry.Font=Enum.TextXAlignment.Center,16,bold
		entries[i]=entry
	end
	if dual then box(row,"Separator",u(1,-width-32,0,tight and 19 or 23),px(9,2),line,2) end
	local area=button(row,"Slider",px(25,tight and 33 or 36),u(1,-50,1,tight and -34 or -40))
	if tight and not dual and not opts.Height then
		-- Keep a full-width track for fine steps, long names and narrow cards.
		local valueBox=entries[1].Parent
		group.fitters=group.fitters or {}
		group.fitters[row]=function(space)
			local minTrack=math.max(132,math.ceil((hi-lo)/step))
			local x=math.max(110,captionWidth(caption.Text,caption.TextSize)+46)
			local inline=space-x-118>=minTrack
			row.Size=u(row.Size.X.Scale,0,0,inline and win.rowHeight or 66)
			caption.Size=inline and px(x-38,win.rowHeight) or u(1,-123,0,38)
			valueBox.Position=u(1,-18-width,0,inline and (win.rowHeight-32)/2 or 5)
			valueBox.Size=px(width,inline and 32 or 28)
			area.Position=inline and px(x,0) or px(25,33)
			area.Size=inline and u(1,-x-118,1,0) or u(1,-50,1,-34)
		end
		group:_refit(row)
	end
	local track=box(area,"Track",u(0,0,.5,-3.5),u(1,0,0,7),trackColor,9)
	local fill=box(track,"Fill",px(0,0),full,white,9)
	local sheen=new("UIGradient",fill,{})
	local ticks=opts.Ticks
	if ticks then
		local n=math.clamp(math.floor(ticks==true and ((hi-lo)/step) or ticks),2,24)
		for i=1,n-1 do
			local mark=box(track,"Stop",pct(i/n,.5),px(3,3),white,3)
			mark.AnchorPoint,mark.BackgroundTransparency=center,.34
		end
	end
	for i=1,count do
		local thumb=box(track,i==1 and "Thumb" or "UpperThumb",pct(0,.5),px(21,21),white,14)
		thumb.AnchorPoint,thumb.ZIndex=center,2
		local halo=box(thumb,"Halo",pct(.5,.5),px(24,24),win.accent,24)
		halo.AnchorPoint,halo.BackgroundTransparency,halo.ZIndex=center,1,0
		local cap=box(thumb,"Cap",pct(.5,.5),full,white,14)
		cap.AnchorPoint=center
		stroke(cap,win.accent,0,2)
		local dot=box(cap,"Dot",pct(.5,.5),px(8,8),win.accent,7)
		dot.AnchorPoint=center
		thumbs[i],halos[i]=thumb,halo
	end
	local active,over
	local function paint(v,initial)
		local t=(initial or active) and 0 or win.speed
		local first=dual and (v[1]-lo)/(hi-lo) or 0
		local last=((dual and v[2] or v)-lo)/(hi-lo)
		move(fill,t,{Position=pct(first,0),Size=pct(last-first,1)})
		for i,thumb in ipairs(thumbs) do
			local n=dual and v[i] or v
			move(thumb,t,{Position=pct((n-lo)/(hi-lo),.5)})
			entries[i].Text=format(n)
		end
	end
	local c=control(group,row,opts,paint,normalize)
	local function read(i) return dual and c.value[i] or c.value end
	local function set(i,n)
		if not c.enabled then return end
		if not dual then c:Set(n) return end
		local v=c:Get()
		v[i]=i==1 and math.min(n,v[2]-gap) or math.max(n,v[1]+gap)
		c:Set(v)
	end
	for i,entry in ipairs(entries) do
		editNumber(entry,function() return read(i) end,function(v) set(i,v) end,format)
	end
	win:_bind(function(accent)
		sheen.Color=ColorSequence.new(accent:Lerp(white,.23),accent)
		for i,thumb in ipairs(thumbs) do
			local color=opts.Color or accent
			if opts.Color then sheen.Color=ColorSequence.new(color:Lerp(white,.3),color) end
			thumb.Cap.UIStroke.Color,thumb.Cap.Dot.BackgroundColor3,halos[i].BackgroundColor3=color,color,color
			entries[i].TextColor3=color:Lerp(ink,.35)
		end
	end)
	local function heat()
		for i,thumb in ipairs(thumbs) do
			local down=active==i
			local near=not active and over==i
			local size=down and 39 or (near and 33 or 24)
			move(halos[i],win.speed,{Size=px(size,size),BackgroundTransparency=down and .77 or near and .86 or 1})
			local d=down and 12 or near and 10 or 8
			move(thumb.Cap.Dot,win.speed,{Size=px(d,d)})
			thumb.ZIndex=(down or near) and 3 or 2
		end
	end
	local function mapped(x)
		return lo+(hi-lo)*math.clamp((x-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
	end
	local function nearest(n)
		if not dual then return 1 end
		return n<(read(1)+read(2))/2 and 1 or 2
	end
	area.MouseMoved:Connect(function(x)
		local nextIndex=nearest(mapped(x))
		if over~=nextIndex then over=nextIndex heat() end
	end)
	area.MouseLeave:Connect(function() over=nil heat() end)
	local detector=new("UIDragDetector",area,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset,
		DragStyle=Enum.UIDragDetectorDragStyle.TranslateLine,DragAxis=Vector2.new(1,0),Enabled=c.enabled})
	local before
	local function slide(at)
		if not active or not c.enabled then return end
		local n=mapped(at.X)
		if dual and read(1)==read(2) then
			local nextIndex=nearest(n)
			if nextIndex~=active then active=nextIndex heat() end
		end
		if snap(n)~=read(active) then set(active,n) end
	end
	detector.DragStart:Connect(function(at)
		if not c.enabled then return end
		before=c:Get()
		active=nearest(mapped(at.X))
		heat() slide(at)
	end)
	detector.DragContinue:Connect(slide)
	detector.DragEnd:Connect(function(at)
		if not active then return end
		slide(at)
		active=nil heat()
		if opts.DragEnded and c.enabled then opts.DragEnded(c:Get(),before) end
	end)
	function c:_deactivate()
		active,over=nil,nil
		heat()
		for _,entry in ipairs(entries) do if entry:IsFocused() then entry:ReleaseFocus() end end
	end
	function c:SetRange(min,max,increment)
		assert(max-min>=gap,"Range too small")
		local nextStep=increment or step
		snap=bounds(min,max,nextStep)
		lo,hi,step=min,max,nextStep
		group:_refit(row)
		self.default=normalize(self.default)
		return self:Set(self:Get())
	end
	function c:Increment(delta,index)
		local i=dual and index==2 and 2 or 1
		set(i,read(i)+(delta or step))
		return self
	end
	return c
end

function Group:Slider(opts) return slider(self,opts,false) end
function Group:RangeSlider(opts) return slider(self,opts,true) end

function Group:Stepper(opts)
	local row,label=self:_row(opts)
	local win=self.window
	local lo,hi,step=opts.Min or 0,opts.Max or 100,opts.Step or 1
	local snap=bounds(lo,hi,step)
	opts.Default=opts.Default or lo
	label.Size=u(1,-222,1,0)
	local panel=box(row,"Stepper",u(1,-190,.5,-21),px(172,42),hex("EDF2FF"),12)
	stroke(panel,line,.45)
	local value=field(panel,"Value",px(45,4),px(82,34),"",nil,win,{Compact=true})
	value.TextXAlignment,value.Font=Enum.TextXAlignment.Center,bold
	local keys={}
	local function draw(n)
		value.Text=string.format("%.8g",n)
		for i,key in ipairs(keys) do
			local enabled=i==1 and n>lo or i==2 and n<hi
			key.button.Interactable=enabled
			key.tint(enabled and win.accent:Lerp(ink,.31) or line)
			move(key.button,win.speed,{BackgroundTransparency=enabled and 0 or .72})
		end
	end
	local c=control(self,row,opts,draw,function(v) return snap(v) end)
	local ticket=0
	function c:Increment(amount)
		if self.enabled then self:Set(self:Get()+(amount or step)) end
		return self
	end
	function c:SetRange(min,max,increment)
		snap=bounds(min,max,increment or step)
		lo,hi,step=min,max,increment or step
		self.default=snap(self.default)
		return self:Set(self:Get())
	end
	function c:_deactivate()
		ticket+=1
		if value:IsFocused() then value:ReleaseFocus() end
	end
	for i,delta in ipairs({-1,1}) do
		local name=delta==-1 and "Minus" or "Plus"
		local b=button(panel,name,px(i==1 and 4 or 131,4),px(37,34),white,9)
		local symbol,tint=icon(b,delta==-1 and "minus" or "plus",pct(.5,.5),16,muted)
		feedback(b,symbol)
		keys[i]={button=b,tint=tint}
		local repeated=false
		local function stop() ticket+=1 end
		b.MouseButton1Down:Connect(function()
			stop()
			repeated=false
			local token=ticket
			if opts.Repeat==false then return end
			task.delay(.38,function()
				while ticket==token and c.enabled and row.Parent and row.Visible and b.Interactable and win:_activePage()==self.page
					and win.frame.Visible and not win.popup and #win.layers==0 do
					repeated=true
					c:Increment(delta*step)
					task.wait(.085)
				end
			end)
		end)
		b.MouseButton1Up:Connect(stop)
		b.MouseLeave:Connect(stop)
		onActivate(b,function()
			if not repeated and b.Interactable then c:Increment(delta*step) end
			repeated=false
		end)
	end
	editNumber(value,function() return c:Get() end,function(n) if c.enabled then c:Set(n) end end,tostring)
	win:_bind(function(color) value.TextColor3=color:Lerp(ink,.32) draw(c:Get()) end)
	return c
end

function Group:Progress(opts)
	local height=opts.Height or (self.window.compact and 56 or 73)
	local row,title=self:_row(opts,height)
	title.Size=u(1,-105,0,height-20)
	local value=text(row,"Value","",u(1,-92,0,0),px(72,height-20),16,ink,bold,Enum.TextXAlignment.Right)
	local track=box(row,"Track",px(20,height-19),u(1,-40,0,8),trackColor,5)
	local fill=box(track,"Fill",px(0,0),full,white,5)
	local gradient=new("UIGradient",fill,{})
	self.window:_bind(function(c)
		gradient.Color=ColorSequence.new(c:Lerp(white,.28),c)
		value.TextColor3=c:Lerp(ink,.27)
	end)
	opts.Default=opts.Default or 0
	return control(self,row,opts,function(n,initial)
		value.Text=tostring(math.round(n)).."%"
		move(fill,initial and 0 or self.window.speed*1.15,{Size=pct(n/100,1)})
	end,function(v) return math.clamp(v,0,100) end)
end

function Group:Summary(opts)
	local row,label=self:_row(opts,62)
	label.TextSize=19
	local swatch=box(row,"Swatch",px(20,11),px(40,40),opts.Color or self.window.accent,12)
	stroke(swatch,ink,.9)
	local _,tint=icon(swatch,opts.Icon or "bookmark",pct(.5,.5),20,readable(swatch.BackgroundColor3))
	label.Position,label.Size,label.Font,label.TextColor3=px(72,5),u(1,-89,0,27),bold,ink
	local detail=text(row,"Detail",opts.Text or "",px(72,31),u(1,-89,0,24),typeSize.detail,subtle,regular)
	local c=attach(self,row,opts)
	local win=self.window
	function c:Set(title,description,color)
		label.Text=title
		detail.Text=description or ""
		if color then
			tint(readable(color))
			move(swatch,win.speed,{BackgroundColor3=color})
		end
		return self
	end
	return c
end

function Group:Paragraph(opts)
	local row,label=self:_row(opts,opts.Height or 85)
	label.Size=u(1,-38,0,35)
	label.TextColor3,label.Font,label.TextSize=ink,bold,19
	local message=wrap(row,"Message",opts.Text or "",px(20,33),u(1,-40,1,-39),typeSize.detail,muted)
	message.TextYAlignment=Enum.TextYAlignment.Top
	local c=attach(self,row,opts)
	function c:Set(value) message.Text=value return self end
	function c:Get() return message.Text end
	return c
end

function Group:Divider(label)
	local row,t=self:_row({Label=label or "",Searchable=false},label and 40 or 12)
	t.Size=u(1,-40,1,0)
	t.TextSize,t.Font,t.TextColor3=15,bold,subtle
	return row
end

local function optionButtons(group,opts,radio)
	assert(#opts.Options>0,"Options required")
	local count=#opts.Options
	local row,label=group:_row(opts,radio and 42+count*38 or 84)
	label.Size=u(1,-40,0,40)
	local area=box(row,"Choices",px(17,39),u(1,-34,1,-50),radio and nil or trackColor,11)
	area.BackgroundTransparency=radio and 1 or .62
	local thumb
	if not radio then
		thumb=box(area,"Selection",px(3,3),u(1/count,-6,1,-6),white,9)
		stroke(thumb,ink,.91)
	end
	local buttons={}
	for i,name in ipairs(opts.Options) do
		local b=button(area,"Choice"..i,radio and px(0,(i-1)*38) or u((i-1)/count,3,0,3),
			radio and u(1,0,0,38) or u(1/count,-6,1,-6),white,9)
		if radio then
			local dot=box(b,"Radio",px(5,11),px(17,17),nil,10)
			stroke(dot,line,0,1.5)
			box(dot,"Selected",pct(.5,.5),px(11,11),group.window.accent,8).AnchorPoint=center
		end
		text(b,"Title",name,px(radio and 34 or 0,0),u(1,radio and -38 or 0,1,0),17,ink,medium,
			radio and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center)
		buttons[i]=b
	end
	local function paint(value,initial)
		local t=initial and 0 or group.window.speed
		for i,b in ipairs(buttons) do
			local chosen=opts.Options[i]==value
			local c=group.window.accent
			b.BackgroundTransparency=1
			move(b.Title,t,{TextColor3=chosen and c:Lerp(ink,.22) or muted})
			if chosen and thumb then move(thumb,t*1.23,{Position=u((i-1)/count,3,0,3)},Enum.EasingStyle.Quart) end
			b.Title.Font=chosen and bold or medium
			if radio then
				b.Radio.Selected.BackgroundColor3=c
				move(b.Radio.Selected,t,{Size=chosen and px(11,11) or px(0,0),BackgroundTransparency=chosen and 0 or 1})
				move(b.Radio.UIStroke,t,{Color=chosen and c or line})
			end
		end
	end
	opts.Default=opts.Default or opts.Options[1]
	local c=control(group,row,opts,paint,function(v) assert(table.find(opts.Options,v),"Unknown option") return v end)
	group.window:_bind(function() paint(c:Get(),true) end)
	for i,b in ipairs(buttons) do onActivate(b,function() c:Set(opts.Options[i]) end) end
	return c
end

function Group:Radio(opts) return optionButtons(self,opts,true) end
function Group:Segmented(opts) return optionButtons(self,opts,false) end

-- Pickers use the safe area so a clipped/scrolled page cannot crop the menu.
-- A circular pool keeps just the visible rows and a small overscan margin.
-- The logical index is independent of both the pool slot and the filtered rank.
local function listPool(list,pitch,scale,make,bind,capacity)
	local slots={}
	local state={count=0}
	local function paint(force)
		local n=state.count
		local first=math.clamp(math.floor(list.CanvasPosition.Y/(pitch*scale()))-1,1,math.max(1,n-capacity+1))
		if not force and state.first==first then return end
		state.first=first
		local last=math.min(n,first+capacity-1)
		for i,slot in pairs(slots) do
			if slot.rank and (slot.rank<first or slot.rank>last or force) then
				slot.rank=nil
				slot.node.Visible=false
			end
		end
		for rank=first,last do
			local i=(rank-1)%capacity+1
			local slot=slots[i]
			if not slot then
				slot={}
				slot.node=make(slot)
				slots[i]=slot
			end
			if slot.rank~=rank then
				slot.rank=rank
				slot.node.Position=px(2,(rank-1)*pitch+2)
				bind(slot,rank)
				slot.node.Visible=true
			end
		end
	end
	function state:Set(count,offset)
		self.count=count
		list.CanvasSize=px(0,count*pitch)
		list.CanvasPosition=Vector2.new(0,offset or 0)
		paint(true)
	end
	function state:Reveal(rank)
		local step=pitch*scale()
		local y=math.min((rank-1)*step,math.max(list.CanvasPosition.Y,rank*step-list.AbsoluteWindowSize.Y))
		list.CanvasPosition=Vector2.new(0,math.max(0,y))
		paint(false)
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(function() paint(false) end)
	return state
end

-- Search the live labels, never the contents of text boxes.
local function displayValue(v)
	if typeof(v)=="Color3" then return "#"..v:ToHex():upper() end
	if type(v)=="boolean" then return v and "开启" or "关闭" end
	if type(v)=="table" then
		if type(v[1])=="number" then return tostring(v[1]).." – "..tostring(v[2]) end
		return #v>0 and table.concat(v,"、") or "未选择"
	end
	return tostring(v)
end

function Window:Find(query,scope)
	scope=scope or "All"
	assert(scope=="All" or scope=="Pages" or scope=="Controls" or scope=="Recent","Unknown search scope")
	local terms={}
	for term in (query or ""):lower():gmatch("%S+") do table.insert(terms,term) end
	local q=table.concat(terms," ")
	local found={}
	local function add(page,group,row,label,icon,extra,context)
		if label=="" or not row.Parent or row:GetAttribute("Hidden") then return end
		local isPage=row==page.body
		local visit=table.find(self.visits,row)
		if (scope=="Pages" and not isPage) or (scope=="Controls" and isPage) or (scope=="Recent" and not visit) then return end
		local title=plain(label):lower()
		local rank=visit or (isPage and 10 or 20)
		if q~="" then
			local groupName=group and group.frame.Heading.Text or ""
			local aliases=plain(extra or ""):lower()
			local path=context.." "..plain(groupName):lower()
			local score=0
			for _,term in ipairs(terms) do
				local pos=title:find(term,1,true)
				if pos then score+=pos==1 and 0 or 1
				elseif aliases:find(term,1,true) then score+=3
				elseif path:find(term,1,true) then score+=5
				else return end
			end
			local pos=title:find(q,1,true)
			rank=title==q and 0 or (pos==1 and 1 or (pos and 2 or 3+score))
		end
		table.insert(found,{Page=page,Group=group,Frame=row,Label=label,Icon=icon,Rank=rank,Index=#found+1,
			Kind=isPage and "Page" or "Control",Visit=visit})
	end
	for _,page in ipairs(self:_contentPages()) do
		local parts={}
		local ancestor=page
		while ancestor do
			table.insert(parts,ancestor.title)
			local aliases=ancestor.options.Keywords or ""
			table.insert(parts,type(aliases)=="table" and table.concat(aliases," ") or aliases)
			if not ancestor.parentPage and self.grouped then table.insert(parts,ancestor.tabGroup.title) end
			ancestor=ancestor.parentPage
		end
		local context=plain(table.concat(parts," ")):lower()
		add(page,nil,page.body,page.title,self.navigation.Icons and page.options.Icon or "stack",string.format("%02d",page.index),context)
		for _,item in ipairs(page.items) do
			local group=item.owner
			if group and group.searchable then
				for _,row in ipairs(group.rows) do
					if row:GetAttribute("Searchable")~=false then
						local label=row:GetAttribute("SearchLabel") or row.Label.Text
						add(page,group,row,label,group.symbol,row:GetAttribute("SearchTerms"),context)
					end
				end
			elseif item.actions then
				for _,b in ipairs(item.actions) do
					if b.Visible and b:GetAttribute("Searchable")~=false then
						add(page,nil,b,b.Label.Text,"controls",b:GetAttribute("SearchTerms"),context)
					end
				end
			end
		end
	end
	table.sort(found,function(a,b)
		if a.Rank==b.Rank then
			if a.Visit~=b.Visit then return (a.Visit or 99)<(b.Visit or 99) end
			return a.Index<b.Index
		end
		return a.Rank<b.Rank
	end)
	return found
end

function Window:Reveal(result)
	if self.dead or type(result)~="table" or not result.Page or result.Page.window~=self then return false end
	local target,page=result.Frame,result.Page
	if not target.Parent or target:GetAttribute("Hidden") then return false end
	if not self.frame.Visible then self:SetVisible(true) elseif self.mini then self:SetMinimized(false) end
	if result.Group and result.Group.collapsed then result.Group:Collapse(false,true) end
	if page.subTabs and target~=page.body then page:SelectSubTab(0) else page:Select() end
	local visits=self.visits
	local old=table.find(visits,target)
	if old then table.remove(visits,old) end
	table.insert(visits,1,target)
	if #visits>5 then table.remove(visits) end
	if target==page.body then return true end
	task.defer(function()
		if self.dead or self:_activePage()~=page or not target.Parent or not target.Visible then return end
		local body=page.body
		local y=target.AbsolutePosition.Y-body.AbsolutePosition.Y+body.CanvasPosition.Y
		local h=body.AbsoluteWindowSize.Y
		local destination=math.clamp(y-(h-target.AbsoluteSize.Y)/2,0,math.max(0,body.AbsoluteCanvasSize.Y-h))
		if y<body.CanvasPosition.Y+3 or y+target.AbsoluteSize.Y>body.CanvasPosition.Y+h-3 then
			move(body,self.speed,{CanvasPosition=Vector2.new(0,destination)})
		end
		if self.spotlight then self.spotlight:Destroy() end
		local flash=box(target,"Spotlight",px(3,2),u(1,-6,1,-4),self.accent,12)
		self.spotlight=flash
		flash.BackgroundTransparency,flash.ZIndex=.90,6
		local edge=stroke(flash,self.accent,.27,1.5)
		task.delay(.72,function()
			if not flash.Parent then return end
			move(flash,self.speed*2,{BackgroundTransparency=1})
			move(edge,self.speed*2,{Transparency=1})
			task.wait(self.speed*2)
			if self.spotlight==flash then self.spotlight=nil end
			flash:Destroy()
		end)
	end)
	return true
end

function Window:OpenSearch(initial,scope)
	if self.dead or #self.pages==0 or #self.layers>0 then return end
	local scopes={"All","Pages","Controls","Recent"}
	local labels={"全部","标签","控件","最近"}
	scope=scope or "All"
	assert(table.find(scopes,scope),"Unknown search scope")
	if not self.frame.Visible then self:SetVisible(true) elseif self.mini then self:SetMinimized(false) end
	local layer=self:_sheet("快速查找","search",548,438)
	local panel,body=layer.panel,layer.body
	panel.Badge.Visible,panel.Title.Visible=false,false
	panel.Close.Position=u(1,-48,0,18)
	body.Position,body.Size=px(12,10),u(1,-24,1,-20)
	body.CanvasSize=px(0,0)
	body.ScrollingEnabled=false
	local search=field(body,"Query",px(4,4),u(1,-49,0,42),"搜索标签、控件或关键词",initial or "",self,{Icon="search",RichText=false})
	layer.field=search
	local tabs=box(body,"Scopes",px(4,55),u(1,-86,0,34),hex("E1E8F8"),11)
	local cursor=box(tabs,"Selection",px(3,3),u(.25,-6,1,-6),white,9)
	local buttons={}
	for i,key in ipairs(scopes) do
		local b=button(tabs,key,pct((i-1)/4,0),pct(.25,1))
		text(b,"Label",labels[i],px(0,0),full,15,muted,medium,Enum.TextXAlignment.Center)
		buttons[i]=b
	end
	local summary=text(body,"Summary","",u(1,-80,0,55),px(72,34),14,subtle,medium,Enum.TextXAlignment.Right)
	local results=scroll(body,"Results")
	results.Position=px(0,97)
	local hint=text(body,"Hint","上下键选择      回车定位      Esc 关闭",u(0,9,1,-28),u(1,-18,0,28),13,subtle,regular)
	local function resize()
		hint.Visible=panel.Size.Y.Offset>=370 and UserInputService.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
		results.Size=u(1,0,1,hint.Visible and -127 or -97)
	end
	resize()
	local empty=text(results,"Empty","",px(0,0),full,15,muted,medium,Enum.TextXAlignment.Center)
	empty.TextWrapped=true
	local items,nodes={},{}
	local active=1
	local function titleFor(label)
		local raw=plain(label)
		local lower=raw:lower()
		local first,last
		for term in search.Text:lower():gmatch("%S+") do
			local i,j=lower:find(term,1,true)
			if i and (not first or i<first) then first,last=i,j end
		end
		if not first or raw~=label then return label end
		local color=self.accent:Lerp(ink,.18):ToHex()
		return UI.Escape(raw:sub(1,first-1))..'<font color="#'..color..'">'..UI.Escape(raw:sub(first,last))..'</font>'..UI.Escape(raw:sub(last+1))
	end
	local function draw(slot,animated)
		local b=slot.node
		local on=slot.rank==active
		move(b,animated and self.speed*.7 or 0,{BackgroundTransparency=on and 0 or 1})
		b.IconPlate.BackgroundColor3=on and self.accent or self.accent:Lerp(white,.87)
		slot.tint(on and readable(self.accent) or self.accent:Lerp(ink,.17))
		b.Title.TextColor3=on and self.accent:Lerp(ink,.5) or ink
		b.Go.Visible=on
		b.Kind.Visible=not on and panel.Size.X.Offset>=410
	end
	local pool
	local function selectIndex(i,reveal)
		if not items[i] then return end
		active=i
		if reveal then pool:Reveal(i) end
		for _,slot in ipairs(nodes) do if slot.rank then draw(slot,true) end end
	end
	local function activate(i)
		if layer.closed or not items[i] then return end
		layer:Close("select")
		self:Reveal(items[i])
	end
	local function make(slot)
		local b=button(results,"Result",px(2,0),u(1,-7,0,48),self.accent:Lerp(white,.845),12)
		box(b,"IconPlate",px(9,7),px(34,34),white,10)
		text(b,"Title","",px(54,3),u(1,-111,0,23),17,ink,bold)
		text(b,"Path","",px(54,24),u(1,-111,0,20),14,subtle,regular)
		text(b,"Kind","",u(1,-54,0,0),u(0,40,1,0),13,subtle,medium,Enum.TextXAlignment.Right)
		icon(b,"right",u(1,-22,.5,0),15,self.accent:Lerp(ink,.16)).Name="Go"
		b.MouseMoved:Connect(function()
			if slot.rank and slot.rank~=active then selectIndex(slot.rank,false) end
		end)
		local pressed
		b.InputBegan:Connect(function(io)
			if io.UserInputType==Enum.UserInputType.Touch then
				pressed={input=io,start=io.Position,item=items[slot.rank],offset=results.CanvasPosition}
			end
		end)
		onActivate(b,function(io)
			if io and io.UserInputType==Enum.UserInputType.Touch then
				local p=pressed
				pressed=nil
				if not p or io~=p.input or p.item~=items[slot.rank] or (io.Position-p.start).Magnitude>10
					or (results.CanvasPosition-p.offset).Magnitude>8 then return end
			end
			activate(slot.rank)
		end)
		table.insert(nodes,slot)
		return b
	end
	local function bind(slot,i)
		local b,hit=slot.node,items[i]
		b.Name="Result"..i
		b.Title.Text=titleFor(hit.Label)
		b.Kind.Text=hit.Visit and "最近" or hit.Kind=="Page" and "标签" or "控件"
		local inset=panel.Size.X.Offset>=410 and 111 or 86
		b.Title.Size,b.Path.Size=u(1,-inset,0,23),u(1,-inset,0,20)
		local root=hit.Page
		local prefix=""
		while root.parentPage do
			root=root.parentPage
			prefix=root.title.."   /   "..prefix
		end
		if self.grouped then prefix=root.tabGroup.title.."   /   "..prefix end
		if hit.Frame==hit.Page.body then
			b.Path.Text=hit.Page.parentPage and (prefix..(hit.Page.parentPage.parentPage and "三级标签" or "子标签")) or prefix..string.format("标签  %02d  /  %02d",hit.Page.index,#self.pages)
		else
			b.Path.Text=prefix..hit.Page.title.."   /   "..(hit.Group and hit.Group.frame.Heading.Text or "页面操作")
		end
		local symbol=hit.Icon or (hit.Kind=="Page" and "stack" or "sliders")
		if slot.symbol~=symbol then
			if slot.icon then slot.icon:Destroy() end
			slot.symbol=symbol
			slot.icon,slot.tint=icon(b.IconPlate,symbol,pct(.5,.5),18,self.accent)
		end
		draw(slot,false)
	end
	pool=listPool(results,52,function() return layer.scale.Scale end,make,bind,10)
	local function refresh()
		if layer.closed then return end
		items=self:Find(search.Text,scope)
		active=1
		summary.Text=#items.." 项"
		empty.Text=scope=="Recent" and not search.Text:match("%S") and "从这里跳转后，最近访问的项目会出现在这里"
			or scope=="All" and "未找到匹配项，试试更短的关键词" or "当前范围无匹配项，试试「全部」"
		empty.Visible=#items==0
		pool:Set(#items,0)
	end
	function layer:SetScope(value)
		local index=table.find(scopes,value)
		if not index or self.closed then return false end
		scope=value
		move(cursor,self.win.speed,{Position=u((index-1)/4,3,0,3)})
		for i,b in ipairs(buttons) do
			b.Label.TextColor3=i==index and self.win.accent:Lerp(ink,.18) or muted
			b.Label.Font=i==index and bold or medium
		end
		refresh()
		return true
	end
	function layer:GetScope() return scope end
	for i,b in ipairs(buttons) do onActivate(b,function() layer:SetScope(scopes[i]) end) end
	panel:GetPropertyChangedSignal("Size"):Connect(function()
		resize()
		for _,slot in ipairs(nodes) do if slot.rank then bind(slot,slot.rank) end end
	end)
	search:GetPropertyChangedSignal("Text"):Connect(refresh)
	layer:SetScope(scope)
	local key=UserInputService.InputBegan:Connect(function(input)
		if layer.closed or self.layers[#self.layers]~=layer or input.UserInputType~=Enum.UserInputType.Keyboard then return end
		local k=input.KeyCode
		if k==Enum.KeyCode.Escape then layer:Close("cancel") return end
		if #items==0 then return end
		if k==Enum.KeyCode.Up or k==Enum.KeyCode.Down then
			selectIndex((active-1+(k==Enum.KeyCode.Up and -1 or 1))%#items+1,true)
		elseif k==Enum.KeyCode.Return or k==Enum.KeyCode.KeypadEnter then
			activate(active)
		end
	end)
	layer.root.Destroying:Connect(function() key:Disconnect() end)
	layer.onClose=function() key:Disconnect() end
	search.FocusLost:Connect(function(enter) if enter then activate(active) end end)
	if UserInputService.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then
		task.defer(function() if not layer.closed then search:CaptureFocus() end end)
	end
	return layer
end

-- Configuration transfer keeps draft text in the lower dialog while reviewing.
local function configText(part,value,other)
	if part.Layout=="标签布局" then
		local n=0
		for _ in pairs(value.Pages) do n+=1 end
		return string.format("%s · %d 项置顶 · %d 项自定义",value.Collapsed and "图标栏" or "展开",#value.Pins,n)
	end
	if not part.Layout then return displayValue(value) end
	local fields={}
	local function position(label,p,previous)
		if same(p,previous) then return end
		local description="自动"
		if p then
			if p[1]==0 and p[3]==0 then
				description=("%d, %d"):format(p[2],p[4])
			else
				description=("%g%% %+d, %g%% %+d"):format(p[1]*100,p[2],p[3]*100,p[4])
			end
		end
		table.insert(fields,label.." "..description)
	end
	if value.Collapsed~=other.Collapsed then table.insert(fields,value.Collapsed and "折叠" or "展开") end
	position("横屏",value.Landscape,other.Landscape)
	position("竖屏",value.Portrait,other.Portrait)
	position("位置",value.Position,other.Position)
	return table.concat(fields," / ")
end

function Window:ConfigDialog(mode,options)
	assert(mode=="Import" or mode=="Export","Use Import or Export")
	options=options or {}
	local export=mode=="Export"
	local layer=self:_sheet(export and "导出配置" or "导入配置","stack",492,385,{Footer=true})
	local body=layer.body
	local caption=export and "选中并复制下方文本，保存到本地。" or "粘贴配置文本，确认更改后才会生效。"
	text(body,"Hint",caption,px(6,0),u(1,-12,0,30),16,muted)
	local initial=export and self:ExportConfig(true) or (options.Text or "")
	local entry,editor=field(body,"JSON",px(5,38),u(1,-10,0,170),"粘贴 JSON 配置",initial,self,
		{MultiLine=true,Clearable=not export,RichText=false})
	layer.field=entry
	entry.Font,entry.TextSize=Enum.Font.Code,16
	local status=text(body,"Status","",px(7,214),u(1,-14,0,30),15,muted)
	local function resetStatus()
		editor:Paint(false)
		status.TextColor3=muted
		status.Text=export and string.format("共 %d 项设置",#self.flagOrder) or
			(entry.Text=="" and "未输入配置" or string.format("已输入 %d 个字符",utf8.len(entry.Text) or 0))
	end
	local function issue(message)
		editor:Paint(true)
		status.TextColor3=danger
		status.Text=message
		return false
	end
	entry:GetPropertyChangedSignal("Text"):Connect(function()
		if export and entry.Text~=initial then entry.Text=initial end
		resetStatus()
	end)
	resetStatus()
	function layer:SelectAll()
		if self.closed then return end
		entry:CaptureFocus()
		selectText(entry)
	end
	if export then
		layer:Buttons({
			{Id="SelectAll",Label="全选文本",Activated=function() layer:SelectAll() return false end},
			{Id="Done",Label="完成",Variant="Primary"},
		})
		return layer
	end
	local function review()
		local source=entry.Text
		local ok,changes,matched=self:PreviewConfig(source)
		if not ok then return issue(changes) end
		if #changes==0 then
			status.TextColor3=muted
			status.Text="配置与当前设置一致，无需导入"
			return false
		end
		if entry:IsFocused() then entry:ReleaseFocus() end
		local preview=self:_sheet("检查更改","stack",492,math.min(454,184+54*#changes),{Footer=true})
		local list=preview.body
		local y=41
		text(list,"Summary",string.format("将更新 %d 项，保留 %d 项相同设置",#changes,matched-#changes),px(7,0),u(1,-14,0,35),16,muted)
		for i,part in ipairs(changes) do
			local oldText=configText(part,part.Before,part.After)
			local newText=configText(part,part.After,part.Before)
			local long=math.max(utf8.len(oldText),utf8.len(newText))>9
			local strip=box(list,"Change"..i,px(4,y),u(1,-12,0,long and 78 or 49),white,10)
			y+=long and 83 or 54
			text(strip,"Label",part.Label,px(12,3),u(.45,-18,0,24),16,ink,bold)
			text(strip,"Page",part.Page,px(12,25),u(.45,-18,0,19),14,subtle,regular)
			local before=text(strip,"Before",oldText,u(.4,0,0,0),u(.27,-8,1,0),15,subtle,regular,Enum.TextXAlignment.Right)
			local arrow=icon(strip,"right",pct(.70,.5),13,subtle)
			local after=text(strip,"After",newText,u(.73,4,0,0),u(.27,-12,1,0),15,self.accent:Lerp(ink,.34),bold)
			if long then
				before.Position,before.Size=px(6,47),u(.5,-19,0,24)
				after.Position,after.Size=u(.5,13,0,47),u(.5,-19,0,24)
				arrow.Position=u(.5,0,0,59)
			end
		end
		list.CanvasSize=px(0,y+4)
		preview:Buttons({
			{Id="Back",Label="返回编辑"},
			{Id="Apply",Label="确认导入",Variant="Primary",Activated=function()
				local success,result=self:ImportConfig(source)
				if not success then preview:Close("back") return issue(result) end
				layer:Close("applied")
				if options.Applied then options.Applied(#changes) end
				self:Notify({Title="配置已导入",Message=string.format("已更新 %d 项设置。",#changes)})
			end},
		})
		return false
	end
	layer:Buttons({
		{Id="Cancel",Label="取消"},
		{Id="Review",Label="检查更改",Variant="Primary",Activated=review},
	})
	return layer
end

local function checkedOptions(list)
	assert(type(list)=="table" and #list>0,"Options required")
	local seen={}
	for _,name in ipairs(list) do
		assert(type(name)=="string" and not seen[name],"Options must be unique strings")
		seen[name]=true
	end
	return table.clone(list),seen
end

local function picker(group,opts,multi)
	opts=table.clone(opts)
	local validOptions
	opts.Options,validOptions=checkedOptions(opts.Options)
	local win=group.window
	local row,label=group:_row(opts,opts.Height or win.rowHeight)
	local limit=opts.MaxSelected or math.huge
	assert(not multi or (limit>=1 and (limit==math.huge or limit%1==0)),"Invalid MaxSelected")
	label.Size=u(.44,-26,1,0)
	local open=button(row,"Dropdown",u(.44,0,.5,0),u(.56,-18,0,40),white,11)
	open.AnchorPoint=Vector2.new(0,.5)
	if multi then
		open.Position,open.Size=u(.35,0,.5,0),u(.65,-18,0,42)
		label.Size=u(.35,-22,1,0)
	end
	local paint=surface(open,win)
	local arrow,tint=icon(open,"down",u(1,-20,.5,0),16,muted)
	local decorated=(opts.Colors or opts.Icons) and not multi
	local start=decorated and 43 or 13
	local value=text(open,"Value","",px(start,0),u(1,-start-(multi and 63 or 36),1,0),typeSize.value,ink)
	local badge,c,refreshMenu
	local chips={}
	local function glyph(parent,name,at)
		local col=opts.Colors and opts.Colors[name]
		local id=opts.Icons and opts.Icons[name]
		if not col and not id then return end
		col=col or win.accent
		local dot=box(parent,"Symbol",at,px(24,24),col:Lerp(white,.84),12)
		dot.AnchorPoint=center
		if id then icon(dot,id,pct(.5,.5),15,col)
		else
			local inner=box(dot,"Dot",pct(.5,.5),px(13,13),col,9)
			inner.AnchorPoint=center
		end
		return dot
	end
	if multi then
		badge=box(open,"Count",u(1,-48,.5,0),px(29,24),white,8)
		badge.AnchorPoint=center
		text(badge,"Number","",px(0,0),full,14,ink,bold,Enum.TextXAlignment.Center)
		for i=1,2 do
			local chip=button(open,"Tag"..i,u(0,7,.5,0),px(62,28),white,8)
			chip.AnchorPoint=Vector2.new(0,.5)
			text(chip,"NameLabel","",px(7,0),u(1,-25,1,0),15,ink,medium)
			local remove=button(chip,"Remove",u(1,-25,0,0),u(0,25,1,0))
			local cross=icon(remove,"close",pct(.5,.5),11,subtle)
			feedback(remove,cross)
			hover(chip,.25)
			onActivate(chip,function() c:Open() end)
			onActivate(remove,function()
				if not c.enabled then return end
				local list=c:Get()
				if list[i] then table.remove(list,i) c:Set(list) end
			end)
			chips[i]=chip
		end
	end
	local function showTags(v)
		local width=math.floor(open.AbsoluteSize.X/win.scale.Scale)
		local n=math.min(#v,width>=166 and 2 or 1)
		if n==2 and #v>2 and width<194 then n=1 end
		local more=#v-n
		local free=math.max(34,width-40-(more>0 and 33 or 0))
		local each=math.min(n==2 and 78 or 112,math.floor((free-5)/math.max(n,1)))
		for i,chip in ipairs(chips) do
			chip.Visible=i<=n
			if chip.Visible then
				local col=opts.Colors and opts.Colors[v[i]] or win.accent
				chip.BackgroundColor3=col:Lerp(white,.81)
				chip.NameLabel.TextColor3=col:Lerp(ink,.45)
				chip.NameLabel.Text=v[i]
				chip.Position=u(0,7+(each+5)*(i-1),.5,0)
				chip.Size=px(each,28)
			end
		end
		badge.Visible=more>0
		badge.Number.Text="+"..more
		value.Visible=n==0
	end
	local function normalize(v)
		if not multi then assert(validOptions[v],"Unknown value") return v end
		for k in pairs(v) do assert(type(k)=="number" and k>=1 and k<=#v and k%1==0,"Expected list") end
		local list,used={},{}
		for _,name in ipairs(v) do
			assert(validOptions[name],"Unknown value")
			if not used[name] then table.insert(list,name) used[name]=true end
		end
		assert(#list<=limit,"Too many selected options")
		return list
	end
	local symbol
	local function draw(v)
		if multi then
			value.Text=#v==0 and (opts.Placeholder or "未选择") or table.concat(v,"、")
			value.TextColor3=#v==0 and subtle or ink
			showTags(v)
		else
			value.Text=v
			if symbol then symbol:Destroy() end
			if decorated then symbol=glyph(open,v,u(0,22,.5,0)) end
		end
	end
	opts.Default=opts.Default or (multi and {} or opts.Options[1])
	c=control(group,row,opts,draw,normalize)
	if multi then
		open:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() showTags(c.value) end)
		function c:Clear() return self:Set({}) end
		function c:ToggleOption(name)
			local list=self:Get()
			local index=table.find(list,name)
			if index then table.remove(list,index)
			elseif #list>=limit or not table.find(opts.Options,name) then return false
			else table.insert(list,name) end
			self:Set(list)
			return true
		end
	end
	local set=c.Set
	function c:Set(nextValue,silent)
		self:Close()
		return set(self,nextValue,silent)
	end
	local function highlight(active)
		paint(active)
		tint(active and win.accent or muted)
		move(arrow,win.speed,{Rotation=active and 180 or 0})
	end
	win:_bind(function(color)
		if badge then
			showTags(c.value)
			badge.BackgroundColor3=color:Lerp(white,.81)
			badge.Number.TextColor3=color:Lerp(ink,.32)
		end
		if decorated then draw(c:Get()) end
		highlight(win.popupOwner==c)
		if refreshMenu then refreshMenu() end
	end)
	function c:IsOpen() return win.popupOwner==self end
	function c:Close()
		if self:IsOpen() then win:_dismissPopup() end
		return self
	end
	c._deactivate=c.Close
	function c:SetOptions(options)
		local list,valid=checkedOptions(options)
		self:Close()
		opts.Options,validOptions=list,valid
		local function keep(v)
			if not multi then return table.find(list,v) and v or list[1] end
			local result={}
			for _,o in ipairs(v) do if validOptions[o] then table.insert(result,o) end end
			return result
		end
		self.default=keep(self.default)
		return self:Set(keep(self:Get()))
	end

	function c:Open()
		if self:IsOpen() then return true end
		if win.dead or not self.enabled or not row.Visible or group.page~=win:_activePage() or win.mini or not win.frame.Visible
			or #win.layers>0 then return false end
		win:_dismiss()
		local draft=self:Get()
		local searchable=opts.Search==true or (opts.Search==nil and (multi or #opts.Options>=7))
		local step=win.stacked and 46 or 42
		local top=searchable and 57 or (multi and 46 or 8)
		local bottom=multi and 60 or 8
		local desired=math.min(#opts.Options,6)*step+top+bottom
		local shield=box(win.safe,"DropdownLayer",px(0,0),full)
		shield.ZIndex=18
		local outside=button(shield,"Dismiss",px(-220,-220),u(1,440,1,440),ink)
		outside.BackgroundTransparency=1
		win.popup,win.popupOwner=shield,self
		highlight(true)
		local dock=box(shield,"Dock",px(0,0),px(0,0))
		dock.ZIndex=2
		local dockScale=new("UIScale",dock,{Scale=win.scale.Scale})
		local dim,scale,rows,blurInput
		local matches=#opts.Options
		-- Reuse the same TextBox, draft and list while the keyboard changes the safe area.
		local function layout(animate)
			if win.popup~=shield then return end
			-- FocusLost precedes Activated. Keep the touched option under the finger until release.
			if blurInput and blurInput.UserInputType==Enum.UserInputType.Touch
				and (blurInput.UserInputState==Enum.UserInputState.Begin or blurInput.UserInputState==Enum.UserInputState.Change) then return end
			local bounds=win.safe.AbsoluteSize
			local height=bounds.Y
			local keyboard=searchable and UserInputService.OnScreenKeyboardVisible
			if keyboard then
				local inset=game:GetService("GuiService"):GetGuiInset()
				local edge=UserInputService.OnScreenKeyboardPosition.Y-inset.Y-win.safe.AbsolutePosition.Y
				if edge>0 then height=math.min(height,edge) end
			end
			scale=win.scale.Scale
			if keyboard then scale=math.min(scale,math.max(.55,height/(top+bottom+step+24))) end
			dockScale.Scale=scale
			local safe=Vector2.new(bounds.X,height)/scale
			local anchor=(open.AbsolutePosition-win.safe.AbsolutePosition)/scale
			local extent=open.AbsoluteSize/scale
			local gap=8
			local w=math.min(safe.X-22,math.max(extent.X,multi and 306 or (searchable and 274 or 198)))
			local below=safe.Y-anchor.Y-extent.Y-gap-10
			local above=anchor.Y-gap-10
			local up=below<desired and above>below
			local room=up and above or below
			local side=not keyboard and multi and not win.stacked and room<desired
				and math.max(safe.X-anchor.X-extent.X,anchor.X)>w+21
			local floating=not side and (keyboard or anchor.Y<0 or anchor.Y+extent.Y>safe.Y
				or room<math.min(desired,top+bottom+3*step) or (win.stacked and (searchable or multi)))
			local free=math.min(desired,(side or floating) and safe.Y-24 or room)
			rows=math.max(0,math.floor((free-top-bottom)/step))
			local h=rows>0 and rows*step+top+bottom or free
			local x=math.clamp(anchor.X+extent.X-w,11,math.max(11,safe.X-w-11))
			local y=up and anchor.Y-h-gap or anchor.Y+extent.Y+gap
			if side then
				x=safe.X-anchor.X-extent.X>w+21 and anchor.X+extent.X+gap or anchor.X-w-gap
				y=math.clamp(anchor.Y+extent.Y/2-h/2,11,math.max(11,safe.Y-h-11))
			elseif floating then
				w=math.min(safe.X-24,math.max(w,318))
				x,y=(safe.X-w)/2,(safe.Y-h)/2
				local origin=win.frame.AbsolutePosition-win.safe.AbsolutePosition
				dim=dim or box(outside,"Dim",px(0,0),full,ink,23*scale)
				dim.Position=px(220+origin.X,220+origin.Y)
				dim.Size=px(win.frame.AbsoluteSize.X,win.frame.AbsoluteSize.Y)
				dim.BackgroundTransparency=.84
			end
			if dim then dim.Visible=floating end
			local needed=math.min(h,top+bottom+math.max(1,matches)*step)
			if up and not floating and not side then y+=h-needed end
			dock.Size=px(w,needed)
			local target=px(math.round(x*scale),math.round(y*scale))
			if animate and win.speed>0 then dock.Position=target+px(0,up and 5 or -5) end
			move(dock,animate and win.speed or 0,{Position=target})
		end
		layout(true)
		for i=1,8 do
			local shadow=box(dock,"Shadow",px(-i,i*.2),u(1,i*2,1,i*1.5),hex("132C67"),16+i)
			shadow.BackgroundTransparency=1-.046*(1-i/10)
		end
		local menu=box(dock,"Menu",px(0,0),full,hex("FFFFFF"),16)
		menu.Active=true
		menu.BackgroundTransparency=.015
		stroke(menu,line,.5)
		local search,selectAll
		if multi then
			selectAll=action(menu,"SelectAll","全选",u(1,-83,0,searchable and 10 or 6),px(73,searchable and 39 or 34),"Ghost",win.accent)
			selectAll.Caption.TextSize=15
			if not searchable then text(menu,"Heading",label.Text,px(16,0),u(1,-105,0,46),17,ink,bold) end
		end
		if searchable then
			search=field(menu,"Search",px(10,10),u(1,multi and -102 or -20,0,39),opts.SearchPlaceholder or ("搜索"..opts.Label),"",win,{Icon="search"})
		end
		local list=scroll(menu,"Options")
		local signals={}
		-- Activated can fire after a swipe, even if the finger returns to its
		-- starting point. Only accept taps that began on this open popup.
		local touches={}
		local function inside(node,p)
			local a=node.AbsolutePosition
			local b=a+node.AbsoluteSize
			return p.X>=a.X and p.Y>=a.Y and p.X<b.X and p.Y<b.Y
		end
		table.insert(signals,UserInputService.InputBegan:Connect(function(io)
			if io.UserInputType~=Enum.UserInputType.Touch then return end
			touches[io]={start=io.Position,outside=not inside(menu,io.Position),scroll=list.CanvasPosition.Y,
				editing=search and (search:IsFocused() or UserInputService.OnScreenKeyboardVisible)}
		end))
		table.insert(signals,UserInputService.InputChanged:Connect(function(io)
			local press=touches[io]
			if press and (io.Position-press.start).Magnitude>10 then touches[io]=nil end
		end))
		table.insert(signals,UserInputService.InputEnded:Connect(function(io)
			if io.UserInputType~=Enum.UserInputType.Touch then return end
			-- Keep a strong reference through the button's Activated event.
			if touches[io] then task.defer(function() touches[io]=nil end) end
			if io==blurInput then task.defer(layout) end
		end))
		table.insert(signals,UserInputService.WindowFocusReleased:Connect(function() table.clear(touches) end))
		local function onTap(target,callback)
			onActivate(target,function(io)
				if win.popup~=shield or not target.Interactable then return end
				local press=touches[io]
				if io and io.UserInputType==Enum.UserInputType.Touch then
					touches[io]=nil
					if not press or io.UserInputState==Enum.UserInputState.Cancel
						or (io.Position-press.start).Magnitude>10 then return end
					if target==outside then
						if not press.outside or inside(menu,io.Position) then return end
					elseif press.outside or not inside(target,press.start) or not inside(target,io.Position) then
						return
					elseif target.Parent==list and math.abs(list.CanvasPosition.Y-press.scroll)>2 then
						return
					end
				end
				callback(io,press)
			end)
		end
		onTap(outside,function(input,press)
			-- A tap that ends touch editing must not also discard the selection.
			if search and ((press and press.editing) or (input and input==blurInput) or UserInputService.OnScreenKeyboardVisible) then
				if search:IsFocused() then search:ReleaseFocus() end
				return
			end
			c:Close()
		end)
		list.Position,list.Size=px(7,top),u(1,-14,1,-top-bottom)
		list.ScrollBarImageTransparency=.55
		local empty=text(list,"Empty","没有匹配的选项",px(0,0),full,16,subtle,medium,Enum.TextXAlignment.Center)
		local entries,filtered,positions={},{},{}
		local cursor=0
		local pool
		local virtual=#opts.Options>32
		local clear,apply
		local selected={}
		local function mark(i,refresh)
			local b=entries[i]
			if not b or not positions[i] then return end
			local name=opts.Options[i]
			local chosen=multi and selected[name] or draft==name
			local active=filtered[cursor]==i
			local mutedItem=multi and not chosen and #draft>=limit
			local state=chosen and 2 or active and 1 or 0
			local previous=b:GetAttribute("State")
			if state~=previous or refresh then
				b:SetAttribute("State",state)
				move(b,not refresh and previous and win.speed or 0,{BackgroundColor3=chosen and win.accent:Lerp(white,.84) or hex("EBF1FF"),
					BackgroundTransparency=(chosen or active) and 0 or 1})
			end
			b.Title.TextTransparency=mutedItem and .46 or 0
			b.Title.TextColor3=chosen and win.accent:Lerp(ink,.34) or ink
			b.Title.Font=chosen and bold or medium
			b.Cursor.Enabled=active
			if multi then
				b.Tick.BackgroundColor3=chosen and win.accent or white
				b.Tick.Edge.Color=chosen and win.accent or line
				if chosen and previous~=2 then pulse(b.Tick,win,previous~=nil) end
				b.Tick.Icon.Visible=chosen
				b.Tick.Edge.Transparency=mutedItem and .7 or .12
			else b.Tick.Visible=chosen end
		end
		local function selectIndex(index,scrollTo)
			local previous=filtered[cursor]
			cursor=index
			if previous then mark(previous) end
			if not filtered[index] then return end
			mark(filtered[index])
			if scrollTo and pool then pool:Reveal(index)
			elseif scrollTo then
				local low=(index-1)*step*scale
				local high=index*step*scale-list.AbsoluteWindowSize.Y
				local offset=list.CanvasPosition.Y
				list.CanvasPosition=Vector2.new(0,math.max(0,math.min(low,math.max(high,offset))))
			end
		end
		local allVisible=false
		local function update()
			if multi then
				table.clear(selected)
				for _,name in ipairs(draft) do selected[name]=true end
				allVisible=#filtered>0
				for _,i in ipairs(filtered) do if not selected[opts.Options[i]] then allVisible=false break end end
				selectAll.Caption.Text=allVisible and "取消全选" or "全选"
				selectAll.Interactable=#filtered>0 and (allVisible or #draft<limit)
				selectAll.Caption.TextTransparency=selectAll.Interactable and 0 or .45
				local amount=tostring(#draft)..(limit<math.huge and "/"..limit or "")
				apply.Caption.Text=(opts.ConfirmText or "确定").."  ("..amount..")"
				clear.Interactable=#draft>0
				clear.Caption.TextTransparency=#draft==0 and .5 or 0
			end
			for i in pairs(entries) do mark(i) end
		end
		local function choose(i)
			if win.popup~=shield or not i then return end
			local name=opts.Options[i]
			if not multi then c:Close() c:Set(name) return end
			local ix=table.find(draft,name)
			if ix then table.remove(draft,ix)
			elseif #draft<limit then table.insert(draft,name)
			else pulse(apply.Caption,win,true) return end
			update()
		end
		if multi then
			onTap(selectAll,function()
				if allVisible then
					local remove={}
					for _,i in ipairs(filtered) do remove[opts.Options[i]]=true end
					local keep={}
					for _,name in ipairs(draft) do if not remove[name] then table.insert(keep,name) end end
					draft=keep
				else
					for _,i in ipairs(filtered) do
						if #draft>=limit then break end
						if not selected[opts.Options[i]] then table.insert(draft,opts.Options[i]) end
					end
				end
				update()
			end)
			box(menu,"Rule",u(0,14,1,-56),u(1,-28,0,1),trackColor)
			clear=action(menu,"Clear","清空",u(0,10,1,-47),px(65,37),"Ghost",win.accent)
			onTap(clear,function()
				table.clear(draft) update()
			end)
			local cancel=action(menu,"Cancel",opts.CancelText or "取消",u(1,-191,1,-47),px(72,37),"Secondary",win.accent)
			onTap(cancel,function() c:Close() end)
			apply=action(menu,"Apply","",u(1,-111,1,-47),px(101,37),"Primary",win.accent)
			onTap(apply,function()
				c:Close() c:Set(draft)
			end)
		end
		local function makeOption(slot)
			local b=button(list,"Option",px(2,0),u(1,-6,0,step-4),white,10)
			stroke(b,win.accent,.52).Name="Cursor"
			text(b,"Title","",px(13,0),u(1,-55,1,0),17,ink)
			if multi then
				local tick=box(b,"Tick",u(1,-23,.5,0),px(19,19),white,6)
				tick.AnchorPoint=center
				stroke(tick,line,.12).Name="Edge"
				icon(tick,"check",pct(.5,.5),14,readable(win.accent))
			else
				local tick=box(b,"Tick",u(1,-22,.5,0),px(16,16),nil,10)
				tick.AnchorPoint=center
				local accent=win.accent:Lerp(ink,.16)
				stroke(tick,accent,0,1.5)
				local dot=box(tick,"Fill",pct(.5,.5),px(9,9),accent,10)
				dot.AnchorPoint=center
			end
			b.MouseMoved:Connect(function()
				local index=positions[slot.id]
				if index and cursor~=index then selectIndex(index,false) end
			end)
			b.MouseLeave:Connect(function()
				if filtered[cursor]==slot.id then selectIndex(0,false) end
			end)
			onTap(b,function()
				if b.Visible and positions[slot.id] then choose(slot.id) end
			end)
			return b
		end
		local function assignOption(slot,i)
			local b=slot.node
			if slot.id and entries[slot.id]==b then entries[slot.id]=nil end
			entries[i],slot.id=b,i
			b.Name="Option"..i
			b:SetAttribute("State",nil)
			if b:FindFirstChild("Symbol") then b.Symbol:Destroy() end
			local name=opts.Options[i]
			local at=glyph(b,name,u(0,22,.5,0)) and 43 or 13
			b.Title.Text,b.Title.Position,b.Title.Size=name,px(at,0),u(1,-at-42,1,0)
			mark(i)
		end
		if virtual then
			pool=listPool(list,step,function() return scale end,makeOption,function(slot,rank)
				assignOption(slot,filtered[rank])
			end,11)
		else
			for i=1,#opts.Options do
				local slot={}
				slot.node=makeOption(slot)
				assignOption(slot,i)
			end
		end
		local function filter()
			if win.popup~=shield then return end
			local query=search and search.Text:lower():match("^%s*(.-)%s*$") or ""
			table.clear(filtered)
			table.clear(positions)
			cursor=0
			for i,name in ipairs(opts.Options) do
				local matches=query=="" or plain(name):lower():find(query,1,true)~=nil
				if matches then
					table.insert(filtered,i)
					positions[i]=#filtered
				end
				if not virtual then
					local b=entries[i]
					b.Visible=matches
					if matches then b.Position=px(2,(#filtered-1)*step+2) end
				end
			end
			empty.Visible=#filtered==0
			if searchable and matches~=#filtered then
				matches=#filtered
				layout(false)
			end
			local current=not multi and query=="" and table.find(opts.Options,draft) or 1
			local first=math.clamp(current-2,0,math.max(0,#filtered-rows))
			if pool then
				pool:Set(#filtered,first*step*scale)
			else
				list.CanvasSize=px(0,step*#filtered)
				list.CanvasPosition=Vector2.new(0,first*step*scale)
			end
			update()
		end
		-- Safe-area changes also affect lists without a search box. Reflow
		-- the existing popup without discarding the draft or its scroll offset.
		win.popupLayout=layout
		if search then
			search:GetPropertyChangedSignal("Text"):Connect(filter)
			search.FocusLost:Connect(function(_,input)
				if input and (input.UserInputType==Enum.UserInputType.Touch or UserInputService.OnScreenKeyboardVisible) then
					blurInput=input
				end
			end)
			for _,property in ipairs({"OnScreenKeyboardVisible","OnScreenKeyboardPosition","OnScreenKeyboardSize"}) do
				table.insert(signals,UserInputService:GetPropertyChangedSignal(property):Connect(layout))
			end
		end
		filter()
		local keys=UserInputService.InputBegan:Connect(function(io)
			if win.popup~=shield or io.UserInputType~=Enum.UserInputType.Keyboard then return end
			-- Mobile Done/Back can arrive after FocusLost and keyboard dismissal.
			if search and (io==blurInput or UserInputService.OnScreenKeyboardVisible
				or UserInputService.PreferredInput==Enum.PreferredInput.Touch) then return end
			local key=io.KeyCode
			if key==Enum.KeyCode.Escape then c:Close() return end
			if #filtered==0 then return end
			if key==Enum.KeyCode.PageDown or key==Enum.KeyCode.PageUp then
				local delta=math.max(1,rows)*(key==Enum.KeyCode.PageDown and 1 or -1)
				selectIndex(math.clamp(math.max(1,cursor)+delta,1,#filtered),true)
			elseif key==Enum.KeyCode.Down or key==Enum.KeyCode.Up then
				local nextIndex=cursor+(key==Enum.KeyCode.Down and 1 or -1)
				if nextIndex<1 then nextIndex=#filtered elseif nextIndex>#filtered then nextIndex=1 end
				selectIndex(nextIndex,true)
			elseif key==Enum.KeyCode.Return or key==Enum.KeyCode.KeypadEnter then
				choose(filtered[cursor] or filtered[1])
			end
		end)
		refreshMenu=function()
			for i,b in pairs(entries) do
				b.Cursor.Color=win.accent
				mark(i,true)
			end
			if multi then
				paintButton(selectAll,"Ghost",win.accent)
				selectAll.Caption.TextSize=15
				paintButton(clear,"Ghost",win.accent)
				paintButton(apply,"Primary",win.accent)
			end
		end
		win.popupCleanup=function()
			refreshMenu=nil
			keys:Disconnect()
			for _,signal in ipairs(signals) do signal:Disconnect() end
			if search and search:IsFocused() then search:ReleaseFocus() end
			if not win.dead then highlight(false) end
		end
		if search and UserInputService.PreferredInput==Enum.PreferredInput.KeyboardAndMouse then task.defer(function()
			if win.popup==shield then search:CaptureFocus() end
		end) end
		return true
	end
	onActivate(open,function() if c:IsOpen() then c:Close() else c:Open() end end)
	return c
end
function Group:MultiSelect(opts) return picker(self,opts,true) end
function Group:Dropdown(opts) return picker(self,opts,opts.Multi==true or opts.MultiSelect==true) end

-- @studio ColorPicker Group,control,button,box,px,u,pct,full,center,white,black,ink,muted,subtle,danger,surface,stroke,text,icon,move,field,new,selectText,finite,hex,rgb,bold,medium,regular,readable,feedback,onActivate,pairActions,corner
function Group:ColorPicker(opts)
	local owner=self.page
	local row,label=self:_row(opts)
	local win=self.window
	local open=button(row,"ColorPicker",u(.44,0,.5,0),u(.56,-18,0,40),white,11)
	open.AnchorPoint=Vector2.new(0,.5)
	label.Size=u(.44,-26,1,0)
	local outline=surface(open,win)
	local swatch=box(open,"Swatch",px(7,6),px(30,28),white,9)
	stroke(swatch,ink,.86)
	local code=text(open,"Hex","",px(45,0),u(1,-70,1,0),15,ink,bold)
	icon(open,"drop",u(1,-18,.5,0),17,muted)
	code.TextScaled=true
	new("UITextSizeConstraint",code,{MinTextSize=10,MaxTextSize=15})
	opts.Default=opts.Default or win.accent
	local c=control(self,row,opts,function(v,initial)
		move(swatch,initial and 0 or win.speed,{BackgroundColor3=v})
		code.Text="#"..v:ToHex():upper()
	end)
	local layer
	local recent=win.recentColors
	local function remember(col)
		for i,v in ipairs(recent) do
			if v:ToHex()==col:ToHex() then table.remove(recent,i) break end
		end
		table.insert(recent,1,col)
		if #recent>6 then table.remove(recent) end
	end
	function c:IsOpen() return layer~=nil and not layer.closed end
	function c:Close()
		if self:IsOpen() then layer:Close("cancel") end
		return self
	end
	c._deactivate=c.Close
	local set=c.Set
	function c:Set(nextValue,silent)
		self:Close()
		return set(self,nextValue,silent)
	end
	function c:Open()
		if self:IsOpen() then return layer end
		if win.dead or not self.enabled or not row.Visible or win:_activePage()~=owner
			or win.mini or not win.frame.Visible or #win.layers>0 then return end
		local original=self:Get()
		local picked=original
		local hue,sat,val=original:ToHSV()
		local selectors={}
		local panel=win:_sheet(label.Text,"palette",594,396,{Footer=true,Closed=function(reason)
			layer,win.colorOwner=nil,nil
			outline(false)
			if reason~="Confirm" and opts.Cancelled then opts.Cancelled(original) end
		end})
		layer,win.colorOwner=panel,self
		outline(true)
		local body=panel.body
		local plane=button(body,"Saturation",px(8,6),u(1,-16,0,113),white,12)
		local gradient=new("UIGradient",plane,{})
		local shade=box(plane,"Value",px(0,0),full,black,12)
		new("UIGradient",shade,{Transparency=NumberSequence.new(1,0),Rotation=90})
		stroke(plane,ink,.88)
		local cursor=box(plane,"Pointer",pct(0,0),px(17,17),white,15)
		cursor.AnchorPoint=center
		stroke(cursor,white,0,2.5)
		stroke(box(cursor,"Outline",px(-3,-3),u(1,6,1,6),nil,18),ink,.63,1)
		local rail=button(body,"Hue",px(8,0),u(1,-16,0,35))
		local spectrum=box(rail,"Spectrum",u(0,0,.5,-6),u(1,0,0,12),white,9)
		local seq={}
		for i=0,6 do table.insert(seq,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1))) end
		new("UIGradient",spectrum,{Color=ColorSequence.new(seq)})
		local thumb=box(spectrum,"Thumb",pct(0,.5),px(16,16),white,10)
		thumb.AnchorPoint=center
		stroke(thumb,white,0,3)
		stroke(box(thumb,"Edge",px(-3,-3),u(1,6,1,6),nil,14),ink,.7)
		local compare=box(body,"Compare",px(6,0),u(1,-12,0,40))
		local before=button(compare,"Original",px(0,0),px(43,40),original,10)
		icon(before,"reset",pct(.5,.5),19,readable(original))
		stroke(before,ink,.83)
		local preview=box(compare,"Preview",px(47,0),px(43,40),original,10)
		stroke(preview,ink,.83)
		local entry,editor=field(compare,"Hex",px(100,0),u(1,-100,0,40),"#RRGGBB","",win,{Clearable=false})
		entry.TextXAlignment,entry.Font=Enum.TextXAlignment.Center,bold
		entry.Focused:Connect(function() selectText(entry) end)
		local mode=opts.Format=="HSV" and "HSV" or "RGB"
		local format=box(body,"Format",px(0,0),px(0,31),hex("DFE8FA"),10)
		local pointer=box(format,"Highlight",px(3,3),u(.5,-6,1,-6),white,8)
		local buttons={}
		for i,name in ipairs({"RGB","HSV"}) do
			local tab=button(format,name,pct((i-1)*.5,0),pct(.5,1))
			buttons[i]=text(tab,"Label",name,px(0,0),full,14,muted,bold,Enum.TextXAlignment.Center)
		end
		local channels=box(body,"Channels",px(6,0),u(1,-12,0,37))
		local fields,views,headers={},{},{}
		for i,id in ipairs({"R","G","B"}) do
			local group=box(channels,id,u((i-1)/3,(i-1)*3,0,0),u(1/3,-6,1,0))
			local f,v=field(group,"Value",px(0,0),full,"0","",win,{Compact=true})
			f.Position,f.Size,f.TextXAlignment=px(24,0),u(1,-29,1,0),Enum.TextXAlignment.Center
			local col=({hex("A75D58"),hex("33745F"),hex("4E7098")})[i]
			headers[i]=text(v.root,"Channel",id,px(7,0),px(16,37),14,col,bold)
			fields[i],views[i]=f,v
			f.Focused:Connect(function() selectText(f) end)
		end
		local sampleTitle=text(body,"SampleTitle",#recent>0 and "最近使用" or "常用颜色",px(0,0),px(120,23),14,muted,medium)
		local restore=button(body,"Restore",px(0,0),px(74,26))
		text(restore,"Caption","还原",px(0,0),full,14,win.accent,bold,Enum.TextXAlignment.Right)
		local strip=box(body,"Palette",px(7,0),u(1,-14,0,38))
		local samples=box(strip,"Samples",px(0,0),full)
		local function layout()
			local w=panel.panel.Size.X.Offset-32
			local available=panel.panel.Size.Y.Offset-136
			local wanted=w>=506 and 396 or 582
			if panel.height~=wanted then
				panel.height=wanted
				panel:_layout()
				available=panel.panel.Size.Y.Offset-136
			end
			local wide=w>=506
			local split=wide and math.floor(w*.51) or 0
			local right=wide and split+14 or 7
			local span=w-right-8
			local h=wide and math.clamp(available-54,112,206) or math.clamp(available-263,96,188)
			local top=wide and 6 or h+51
			local pw=wide and split-12 or w-16
			plane.Size=px(pw,h)
			rail.Position,rail.Size=px(8,h+14),px(pw,35)
			compare.Position,compare.Size=px(right,top),px(span,40)
			format.Position,format.Size=px(right,top+51),px(span,34)
			channels.Position,channels.Size=px(right,top+95),px(span,37)
			sampleTitle.Position=px(right,top+143)
			restore.Position=px(right+span-74,top+141)
			strip.Position,strip.Size=px(right,top+170),px(span,38)
			body.CanvasSize=px(0,math.max(top+214,h+51))
		end
		panel.panel:GetPropertyChangedSignal("Size"):Connect(layout)
		layout()
		local function numbers()
			if mode=="HSV" then return {math.round(hue*360),math.round(sat*100),math.round(val*100)} end
			return {math.round(picked.R*255),math.round(picked.G*255),math.round(picked.B*255)}
		end
		local function paint(notify,animate)
			local t=animate and win.speed or 0
			move(preview,t,{BackgroundColor3=picked})
			cursor.BackgroundColor3=picked
			local tint=Color3.fromHSV(hue,1,1)
			gradient.Color=ColorSequence.new(white,tint)
			move(cursor,t,{Position=pct(sat,1-val)})
			move(thumb,t,{Position=pct(hue,.5),BackgroundColor3=tint})
			move(pointer,t,{Position=u(mode=="RGB" and 0 or .5,3,0,3)})
			buttons[1].TextColor3=mode=="RGB" and win.accent or subtle
			buttons[2].TextColor3=mode=="HSV" and win.accent or subtle
			entry.Text="#"..picked:ToHex():upper()
			entry.TextColor3=ink
			editor:Paint(false)
			for i,v in ipairs(numbers()) do
				headers[i].Text=mode:sub(i,i)
				fields[i].Text=tostring(v)
				views[i]:Paint(false)
			end
			for _,item in ipairs(selectors) do item.tick.Visible=item.color:ToHex()==picked:ToHex() end
			if notify and opts.Preview then opts.Preview(picked) end
		end
		local function selectColor(col)
			picked=col
			local nextHue,s,v=col:ToHSV()
			if s>0 then hue=nextHue end
			sat,val=s,v
			paint(true,true)
		end
		local function parse(input)
			local digits=entry.Text:match("^%s*#?(%x+)%s*$")
			if not digits or (#digits~=3 and #digits~=6) then
				entry.TextColor3=danger editor:Paint(true)
				return false
			end
			if #digits==3 then digits=digits:gsub("%x","%0%0") end
			local nums={}
			local valid=true
			for i,box in ipairs(fields) do
				local n=tonumber(box.Text)
				local bad=not finite(n) or n%1~=0 or n<0 or n>(mode=="HSV" and (i==1 and 360 or 100) or 255)
				views[i]:Paint(bad)
				if bad then valid=false else nums[i]=n end
			end
			if not valid then return false end
			local prev=numbers()
			if digits:lower()~=picked:ToHex():lower() then
				selectColor(hex(digits))
			elseif nums[1]~=prev[1] or nums[2]~=prev[2] or nums[3]~=prev[3] then
				if mode=="HSV" then
					hue,sat,val=nums[1]/360,nums[2]/100,nums[3]/100
					picked=Color3.fromHSV(hue,sat,val)
					paint(true,true)
				else selectColor(rgb(nums[1],nums[2],nums[3])) end
			elseif input then paint(false) end
			return true
		end
		entry.FocusLost:Connect(function() if not panel.closed then parse(entry) end end)
		for _,box in ipairs(fields) do box.FocusLost:Connect(function() if not panel.closed then parse(box) end end) end
		function panel:SetFormat(value)
			if self.closed or (value~="RGB" and value~="HSV") or not parse() then return false end
			mode=value
			paint(false,true)
			return true
		end
		function panel:GetFormat() return mode end
		function panel:SetDraft(col)
			if self.closed or typeof(col)~="Color3" then return false end
			selectColor(col)
			return true
		end
		for _,name in ipairs({"RGB","HSV"}) do onActivate(format[name],function() panel:SetFormat(name) end) end
		onActivate(before,function() selectColor(original) end)
		onActivate(restore,function() selectColor(original) end)
		local colors=table.clone(recent)
		for _,col in ipairs(opts.Presets or {win.accent,hex("8251F5"),hex("F45185"),hex("FF994D"),hex("16BA8F"),hex("17233D")}) do
			if #colors>=6 then break end
			local duplicate=false
			for _,old in ipairs(colors) do if col:ToHex()==old:ToHex() then duplicate=true end end
			if not duplicate then table.insert(colors,col) end
		end
		for i,col in ipairs(colors) do
			local button=button(samples,"Color"..i,pct((i-1)/#colors,0),pct(1/#colors,1))
			local tile=box(button,"Tile",pct(.5,.5),px(29,29),col,10)
			tile.AnchorPoint=center
			stroke(tile,ink,.87)
			feedback(button,tile)
			local tick=icon(tile,"check",pct(.5,.5),15,readable(col))
			table.insert(selectors,{tick=tick,color=col})
			onActivate(button,function() selectColor(col) end)
		end
		local function drag(b,handle,fn)
			local d=new("UIDragDetector",b,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset})
			local scale=new("UIScale",handle,{Scale=1})
			local function change(at)
				if panel.closed then return end
				local f=(at-b.AbsolutePosition)/b.AbsoluteSize
				fn(math.clamp(f.X,0,1),math.clamp(f.Y,0,1))
				picked=Color3.fromHSV(hue,sat,val)
				paint(true)
			end
			d.DragStart:Connect(function(at) move(scale,.11,{Scale=1.18}) change(at) end)
			d.DragContinue:Connect(change)
			d.DragEnd:Connect(function(at) move(scale,.15,{Scale=1}) change(at) end)
		end
		drag(plane,cursor,function(x,y) sat,val=x,1-y end)
		drag(rail,thumb,function(x) hue=x end)
		function panel:GetDraft() return picked end
		function panel:TryApply()
			if self.closed or not parse() then return false end
			remember(picked)
			self:Close("Confirm")
			set(c,picked)
			return true
		end
		paint(false)
		panel:Buttons(pairActions(opts,function() return panel:TryApply() end))
		return panel
	end
	onActivate(open,function() c:Open() end)
	return c
end

-- @endstudio

function Group:Toggle(opts)
	local r,label=self:_row(opts,self.window.compact and 44 or 62)
	local win=self.window
	if win.compact and win.balance and self.item.balance and not self.item.full and not opts.Settings and not opts.Keybind then
		self.switchWidths=self.switchWidths or {}
		self.switchWidths[r]=captionWidth(label.Text,typeSize.label)
		if win.stacked then self.page:_arrange() end
	end
	local hit=button(r,"Toggle",px(0,0),full,nil,12)
	label.Size=u(1,opts.Settings and -150 or -92,1,0)
	local track=box(hit,"Switch",u(1,opts.Settings and -64 or -18,.5,0),px(49,27),line,16)
	track.AnchorPoint=Vector2.new(1,.5)
	local rim=stroke(track,line,.44)
	local glow=box(track,"Halo",pct(.5,.5),u(1,8,1,8),win.accent,24)
	glow.AnchorPoint,glow.BackgroundTransparency=center,1
	glow.ZIndex=0
	local knob=box(track,"Knob",pct(0,.5),px(21,21),white,18)
	knob.AnchorPoint=center
	stroke(knob,ink,.88)
	local yes,tint=icon(knob,"check",pct(.5,.5),14,win.accent)
	local no=box(knob,"Dash",pct(.5,.5),px(8,2),subtle,2)
	no.AnchorPoint=center
	local dragging,hovered=false,false
	local function paint(on,init)
		local t=init and 0 or win.speed
		local bg=on and win.accent or hex("A6B5D1")
		move(track,t,{BackgroundColor3=bg})
		move(rim,t,{Color=bg:Lerp(ink,.14)})
		move(knob,t*1.22,{Position=u(on and 1 or 0,on and -13.5 or 13.5,.5,0)},Enum.EasingStyle.Quart)
		yes.Visible,no.Visible=on,not on
		tint(win.accent:Lerp(ink,.23))
		if not init then pulse(on and yes or no,win,true) end
	end
	opts.Default=opts.Default==true
	local c=control(self,r,opts,paint)
	local function light()
		move(glow,win.speed,{BackgroundTransparency=dragging and .76 or (hovered and .87 or 1)})
		move(knob,win.speed*.7,{Size=px(dragging and 24 or 21,21)})
	end
	hit.MouseEnter:Connect(function() hovered=true light() end)
	hit.MouseLeave:Connect(function() hovered=false light() end)
	win:_bind(function(col) glow.BackgroundColor3=col paint(c:Get(),true) end)
	function c:Toggle() return self:Set(not self:Get()) end
	if opts.Settings then
		local more=button(r,"Settings",u(1,-49,.5,-17),px(34,34),white,9)
		local symbol=icon(more,"sliders",pct(.5,.5),17,muted)
		feedback(more,symbol)
		stroke(more,line,.32)
		onActivate(more,function() win:Menu({Title=opts.Label,Items=opts.Settings}) end)
	end
	if opts.Keybind then
		local bind=table.clone(opts.Keybind)
		bind.Label=bind.Label or opts.Label.."快捷键"
		bind.Target=c
		c.Keybind=self:Keybind(bind)
	end
	local detector=new("UIDragDetector",track,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset,
		DragStyle=Enum.UIDragDetectorDragStyle.TranslateLine,DragAxis=Vector2.new(1,0),Enabled=c.enabled})
	local start,ignore
	local function ratio(at)
		return math.clamp((at.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
	end
	detector.DragStart:Connect(function(at)
		if not c.enabled then return end
		start,dragging,ignore=at.X,true,true
		light()
	end)
	detector.DragContinue:Connect(function(at)
		if not dragging then return end
		local f=math.clamp((ratio(at)*49-13.5)/22,0,1)
		move(knob,0,{Position=u(0,13.5+22*f,.5,0)})
		move(track,0,{BackgroundColor3=hex("A6B5D1"):Lerp(win.accent,f)})
	end)
	function c:_deactivate()
		dragging,hovered,ignore=false,false,false
		light() paint(self:Get(),true)
	end
	detector.DragEnd:Connect(function(at)
		if not dragging then return end
		dragging=false
		light()
		task.defer(function() ignore=false end)
		if not c.enabled or not r.Visible or self.window:_activePage()~=self.page then paint(c:Get(),true) return end
		if math.abs(at.X-start)<4 then c:Toggle() else c:Set(ratio(at)>=.5) end
	end)
	onActivate(hit,function() if not ignore and c.enabled then c:Toggle() end end)
	return c
end

function Group:Input(opts)
	local win,page=self.window,self.page
	local stacked=opts.Style=="Stacked" or opts.MultiLine==true
	local limit=opts.MaxLength or 24
	local truncate=opts.RichText==false and limitText or richLimit
	assert(type(limit)=="number" and limit>=0 and limit%1==0,"Expected a whole MaxLength")
	local height=opts.MultiLine and math.max(66,opts.Height or 72) or 40
	local base=stacked and height+42 or win.rowHeight
	local row,label=self:_row(opts,base)
	local pos=stacked and px(20,33) or u(.44,0,0,(base-height)/2)
	local size=stacked and u(1,-40,0,height) or u(.56,-18,0,height)
	local count
	if stacked then
		row.Divider.Visible=false
		label.Position,label.Size=px(21,0),u(1,-112,0,31)
		if opts.Counter~=false then
			count=text(row,"Count","",u(1,-100,0,0),px(79,31),15,subtle,medium,Enum.TextXAlignment.Right)
		end
	else
		label.Size=u(.44,-26,0,base)
	end
	local input,view=field(row,"Input",pos,size,opts.Placeholder,"",win,opts)
	local errorLine=text(row,"Error","",px(21,base-6),u(1,-42,0,24),15,danger)
	if stacked then
		errorLine.Position,errorLine.Size=u(.4,0,0,0),u(.6,-21,0,31)
		errorLine.TextXAlignment=Enum.TextXAlignment.Right
	end
	errorLine.Visible=false
	local function status(msg)
		local show=msg~=nil and msg~=""
		errorLine.Text=msg or ""
		if show~=errorLine.Visible then
			errorLine.Visible=show
			if stacked then
				label.Size=show and u(.4,-26,0,31) or u(1,-112,0,31)
				if count then count.Visible=not show end
			else
				row.Size=u(1,0,0,base+(show and 23 or 0))
				self:_flow()
			end
		end
		view:Paint(show)
	end
	local function countText()
		if not count then return end
		local _,n,over=truncate(input.Text,limit)
		count.Text=(over and tostring(n).."+" or tostring(n)).." / "..limit
		count.TextColor3=over and danger or (input:IsFocused() and win.accent:Lerp(ink,.25) or subtle)
	end
	opts.Default=opts.Default or ""
	local function normalize(s)
		if not opts.MultiLine then s=s:gsub("[\r\n]+"," ") end
		return (truncate(s,limit))
	end
	local last
	local function draw(v)
		last=v
		if input.Text~=v then input.Text=v end
		status(nil)
		countText()
	end
	local c=control(self,row,opts,draw,normalize)
	c.TextBox=input
	c.validate=opts.Validate
	function c:SetPlaceholder(s) input.PlaceholderText=s return self end
	function c:SetError(msg) status(msg) return self end
	function c:Focus()
		if not win.dead and self.enabled and row.Visible and win:_activePage()==page and win.frame.Visible and not win.mini
			and not win.popup and #win.layers==0 then view.focus() end
		return self
	end
	function c:Commit()
		local nextText=normalize(input.Text)
		if opts.Validate then
			local ok,why=opts.Validate(nextText)
			if not ok then status(why or "请检查输入内容") return false,errorLine.Text end
		end
		self:Set(nextText)
		return true
	end
	function c:Cancel()
		draw(self:Get())
		if input:IsFocused() then input:ReleaseFocus() end
		return self
	end
	input:GetPropertyChangedSignal("Text"):Connect(function()
		if input.Text==last then return end
		last=input.Text
		status(nil)
		countText()
		if opts.OnInput then opts.OnInput(last) end
	end)
	input.Focused:Connect(countText)
	input.FocusLost:Connect(function()
		countText()
		if input.Text~=c:Get() then c:Commit() end
	end)
	win:_bind(function() view:Paint() countText() end)
	function c:_deactivate() if input:IsFocused() then self:Cancel() end end
	return c
end

function Group:Colors(opts)
	assert(type(opts.Options)=="table" and #opts.Options>0,"Colors requires swatches")
	local r,label=self:_row(opts)
	local chips={}
	local win=self.window
	opts.Default=opts.Default or opts.Options[1]
	local function draw(color,initial)
		for _,item in ipairs(chips) do
			local chosen=item.color:ToHex()==color:ToHex()
			local changed=item.mark.Visible~=chosen
			item.mark.Visible=chosen
			if chosen and changed then pulse(item.swatch,win,not initial) end
			move(item.edge,initial and 0 or win.speed,{Transparency=chosen and 0 or 1})
		end
	end
	local c=control(self,r,opts,draw)
	for i,color in ipairs(opts.Options) do
		local hit=button(r,"Color"..i,px(0,0),px(36,40))
		hit.AnchorPoint=center
		local ring=box(hit,"Ring",pct(.5,.5),px(31,31),nil,20)
		ring.AnchorPoint=center
		local swatch=box(hit,"Swatch",pct(.5,.5),px(24,24),color,20)
		swatch.AnchorPoint=center
		local mark=icon(swatch,"check",pct(.5,.5),16,readable(color))
		stroke(swatch,ink,.83)
		chips[i]={color=color,mark=mark,swatch=swatch,hit=hit,edge=stroke(ring,color:Lerp(ink,.16),1,1.5)}
		local scale=new("UIScale",swatch,{Name="Pop"})
		hit.MouseEnter:Connect(function() move(scale,win.speed,{Scale=1.09}) end)
		hit.MouseLeave:Connect(function() move(scale,win.speed,{Scale=1}) end)
		onActivate(hit,function() c:Set(color) end)
	end
	local function arrange()
		local width=r.AbsoluteSize.X/win.scale.Scale
		if width<1 then return end
		local inline=width-#chips*36>=123
		local columns=inline and #chips or math.max(1,math.floor((width-36)/36))
		local h=inline and win.rowHeight or 45+40*math.ceil(#chips/columns)
		label.Size=inline and u(1,-#chips*36-42,1,0) or u(1,-40,0,36)
		for i,item in ipairs(chips) do
			local x=inline and width-36-(#chips-i)*36 or 36+((i-1)%columns)*36
			local y=inline and h/2 or 56+math.floor((i-1)/columns)*40
			item.hit.Position=px(x,y)
		end
		if r.Size.Y.Offset~=h then r.Size=u(1,0,0,h) self:_flow() end
	end
	r:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	arrange()
	draw(c:Get(),true)
	return c
end

-- Compound controls use the same value, flag, search and lifecycle paths as sliders.
local function active(c)
	local group=c.group
	local win=group.window
	return c.enabled and c.visible and not group.collapsed and not win.dead and not win.mini
		and win.frame.Visible and group.page==win:_activePage() and not win.slide and not win.popup and #win.layers==0
end

-- @studio ViewportFrame Group,finite,attach,box,px,u,white,bold,ink,new,stroke,line,full,rgb,corner,text,subtle,medium,active,move,button,icon,pct,muted,feedback,onActivate
-- Bounds ignore invisible rig roots and include rotated parts, even in tools or folders.
local function previewBounds(root)
	local lo,hi
	local function include(part)
		if not part:IsA("BasePart") or part.Transparency>=1 then return end
		local cf,s=part.CFrame,part.Size*.5
		local span=cf.XVector:Abs()*s.X+cf.YVector:Abs()*s.Y+cf.ZVector:Abs()*s.Z
		local a,b=cf.Position-span,cf.Position+span
		lo,hi=lo and lo:Min(a) or a,hi and hi:Max(b) or b
	end
	include(root)
	for _,part in ipairs(root:GetDescendants()) do include(part) end
	if lo then return (lo+hi)*.5,(hi-lo)*.5 end
end

local function previewCopy(source)
	assert(typeof(source)=="Instance" and (source:IsA("BasePart") or source:IsA("Model")
		or source:IsA("Tool") or source:IsA("Folder")),"ViewportFrame expects a Model, BasePart, Tool or Folder")
	-- Characters often opt out of cloning. Restore the root before doing any UI work.
	local archived=source.Archivable
	if not archived then source.Archivable=true end
	local ok,model=pcall(function() return source:Clone() end)
	if not archived then source.Archivable=false end
	assert(ok and model,"Could not clone preview model")
	for _,v in ipairs(model:GetDescendants()) do
		if v:IsA("LuaSourceContainer") or v:IsA("Sound") then v:Destroy() end
	end
	local target,half=previewBounds(model)
	if not target then
		model:Destroy()
		error("ViewportFrame needs at least one visible part",3)
	end
	return model,target,half
end

function Group:ViewportFrame(opts)
	opts=table.clone(opts or {})
	opts.Label=opts.Label or "模型预览"
	local win=self.window
	local height=opts.Height or (win.compact and 242 or 278)
	local yaw,pitch,zoom=opts.Yaw or -26,opts.Pitch or 16,opts.Zoom or 1
	local fov,speed=opts.FieldOfView or 35,opts.RotationSpeed or 24
	assert(finite(height) and height>=140,"ViewportFrame Height must be at least 140")
	assert(finite(fov) and fov>=10 and fov<=100,"FieldOfView must be 10..100")
	assert(finite(speed),"Invalid RotationSpeed")
	local function pose(y,p,z)
		assert(finite(y) and finite(p) and finite(z),"Invalid preview angle or zoom")
		return Vector3.new(y,math.clamp(p,-85,85),math.clamp(z,.5,3))
	end
	local home=pose(yaw,pitch,zoom)
	local model,target,half
	if opts.Model then model,target,half=previewCopy(opts.Model) end
	local row,label=self:_row(opts,height)
	local c=attach(self,row,opts)
	local interactive=opts.Interactive~=false
	label.Size,label.TextSize,label.Font,label.TextColor3=u(1,interactive and -204 or -40,0,48),19,bold,ink
	local stage=box(row,"Stage",px(16,48),u(1,-32,1,-62),white,14)
	local gradient=new("UIGradient",stage,{Rotation=65})
	local rim=stroke(stage,line,.43)
	local viewport=new("ViewportFrame",stage,{Name="ViewportFrame",Size=full,BackgroundTransparency=1,
		BorderSizePixel=0,Ambient=opts.Ambient or rgb(172,176,184),LightColor=opts.LightColor or rgb(255,246,231),
		LightDirection=opts.LightDirection or Vector3.new(-.6,-1,.75)})
	corner(viewport,14)
	local world=new("WorldModel",viewport,{Name="World"})
	local camera=new("Camera",viewport,{Name="Camera",CameraType=Enum.CameraType.Scriptable,FieldOfView=fov})
	viewport.CurrentCamera=camera
	c.ViewportFrame,c.Camera,c.WorldModel=viewport,camera,world
	local empty=text(stage,"Empty",opts.EmptyText or "暂无模型",px(12,0),u(1,-24,1,0),16,subtle,medium,Enum.TextXAlignment.Center)
	local view=new("Vector3Value",row,{Name="View",Value=home})
	local tools=box(row,"Tools",u(1,-180,0,5),px(164,38))
	local percent=text(tools,"Percent","",px(34,0),px(52,38),16,ink,bold,Enum.TextXAlignment.Center)
	local dragging,origin,spin
	local targetZoom=home.Z
	local auto=opts.AutoRotate==true
	local resume=0
	local function render()
		if not model then return end
		local size=viewport.AbsoluteSize
		if size.X<1 or size.Y<1 then return end
		local v=view.Value
		local a,b=math.rad(v.X),math.rad(v.Y)
		local dir=Vector3.new(math.sin(a)*math.cos(b),math.sin(b),-math.cos(a)*math.cos(b))
		local basis=CFrame.lookAt(Vector3.zero,-dir)
		-- Fit the eight corners to both axes of the perspective frustum.
		local ty=math.tan(math.rad(camera.FieldOfView)*.5)*.86
		local tx=ty*size.X/size.Y
		local distance,near=0,0
		if auto and speed~=0 then
			-- Bound all headings by a cylinder so a turntable never pumps the zoom.
			local radius=math.sqrt(half.X^2+half.Z^2)
			local h,s,t=half.Y,math.abs(math.sin(b)),math.cos(b)
			near=radius*t+h*s
			distance=math.max(radius*math.sqrt(t*t+1/(tx*tx))+h*s,
				radius*math.abs(t-s/ty)+h*(s+t/ty),radius*(t+s/ty)+h*math.abs(s-t/ty))
		else
			for x=-1,1,2 do
				for y=-1,1,2 do
					for z=-1,1,2 do
						local p=basis:VectorToObjectSpace(half*Vector3.new(x,y,z))
						distance=math.max(distance,p.Z+math.max(math.abs(p.X)/tx,math.abs(p.Y)/ty))
						near=math.max(near,p.Z)
					end
				end
			end
		end
		camera.CFrame=basis+target+dir*math.max(near+.55,distance/v.Z)
		camera.Focus=CFrame.new(target)
		percent.Text=tostring(math.round(v.Z*100)).."%"
	end
	view.Changed:Connect(render)
	viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)
	camera:GetPropertyChangedSignal("FieldOfView"):Connect(render)
	local function updateSpin()
		if spin then spin:Disconnect() spin=nil end
		if not (auto and model and speed~=0) then return end
		spin=game:GetService("RunService").PreRender:Connect(function(dt)
			if dragging or win.speed==0 or not active(c) or not win.gui.Enabled or os.clock()<resume then return end
			local body=self.page.body
			local y=stage.AbsolutePosition.Y-body.AbsolutePosition.Y
			if y>=body.AbsoluteSize.Y or y+stage.AbsoluteSize.Y<=0 then return end
			local v=view.Value
			view.Value=Vector3.new((v.X+speed*dt+180)%360-180,v.Y,v.Z)
		end)
	end
	row.Destroying:Connect(function()
		if spin then spin:Disconnect() spin=nil end
		model=nil
	end)
	local function aim(v,animate)
		targetZoom=v.Z
		resume=os.clock()+(animate and .9 or 0)
		move(view,animate and win.speed or 0,{Value=v})
	end
	local function display()
		if model then model.Parent=world end
		empty.Visible=model==nil
		tools.Visible=interactive and model~=nil
		viewport.Visible=model~=nil
		render()
		updateSpin()
	end
	function c:SetModel(source)
		local nextModel,centerPoint,extent
		if source~=nil then nextModel,centerPoint,extent=previewCopy(source) end
		if dragging then self:_deactivate() end
		if model then model:Destroy() end
		model,target,half=nextModel,centerPoint,extent
		aim(home,false)
		display()
		if model then
			viewport.ImageTransparency=.65
			move(viewport,win.speed,{ImageTransparency=0})
		end
		return self
	end
	function c:Clear() return self:SetModel(nil) end
	function c:GetModel() return model end
	function c:Refresh()
		if model then
			local point,extent=previewBounds(model)
			if point then target,half=point,extent render() end
		end
		return self
	end
	function c:GetView()
		local v=view.Value
		return v.X,v.Y,v.Z
	end
	function c:SetView(y,p,z)
		aim(pose(y,p,z or view.Value.Z),false)
		return self
	end
	function c:SetZoom(z)
		return self:SetView(view.Value.X,view.Value.Y,z)
	end
	function c:ResetView()
		aim(home,false)
		return self
	end
	function c:SetAutoRotate(enabled,rate)
		if rate~=nil then assert(finite(rate),"Invalid RotationSpeed") speed=rate end
		auto=enabled==true
		render()
		updateSpin()
		return self
	end
	local function theme(color)
		local tint=opts.BackgroundColor3 or color:Lerp(white,.83)
		gradient.Color=ColorSequence.new(tint:Lerp(white,.62),tint)
		percent.TextColor3=color:Lerp(ink,.42)
	end
	win:_bind(theme)
	function c:SetBackground(color)
		opts.BackgroundColor3=color
		theme(win.accent)
		return self
	end
	if interactive then
		local function tool(name,x,symbol,delta)
			local b=button(tools,name,px(x,1),px(36,36),white,11)
			stroke(b,line,.42)
			local glyph=icon(b,symbol,pct(.5,.5),18,muted)
			feedback(b,glyph)
			onActivate(b,function()
				if not active(c) or not model then return end
				local v=view.Value
				aim(delta and pose(v.X,v.Y,targetZoom+delta) or home,true)
			end)
		end
		tool("ZoomOut",0,"minus",-.25)
		tool("ZoomIn",84,"plus",.25)
		tool("Reset",128,"focus")
		local drag=new("UIDragDetector",viewport,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset,
			DragStyle=Enum.UIDragDetectorDragStyle.TranslatePlane,Enabled=c.enabled})
		local function release()
			if not dragging then return end
			dragging=nil
			resume=os.clock()+1.2
			move(rim,win.speed,{Color=line,Transparency=.43})
		end
		drag.DragStart:Connect(function(at)
			if not active(c) or not model then return end
			dragging,origin=at,view.Value
			aim(origin,false)
			move(rim,win.speed,{Color=win.accent,Transparency=.04})
		end)
		drag.DragContinue:Connect(function(at)
			if not dragging or not active(c) then return end
			local delta=at-dragging
			local size=viewport.AbsoluteSize
			view.Value=pose(origin.X+delta.X*220/math.max(1,size.X),origin.Y+delta.Y*130/math.max(1,size.Y),origin.Z)
		end)
		drag.DragEnd:Connect(release)
		c._deactivate=release
	end
	display()
	return c
end
Group.Viewport=Group.ViewportFrame
-- @endstudio

function Group:Rating(opts)
	opts=table.clone(opts)
	opts.Default=opts.Default or 0
	assert(finite(opts.Default),"Rating needs a number")
	local win=self.window
	local row,label=self:_row(opts,win.compact and 82 or 90)
	label.Size=u(1,-110,0,38)
	local count=text(row,"Score","",u(1,-90,0,0),px(70,38),16,muted,bold,Enum.TextXAlignment.Right)
	local strip=box(row,"Stars",px(18,36),u(1,-36,0,40))
	local stars={}
	local c,preview
	local function paint(n,initial)
		local t=initial and 0 or win.speed*.8
		count.Text=n.." / 5"
		for i,star in ipairs(stars) do
			local selected=i<=n
			local col=win.accent
			star.tint(selected and col:Lerp(ink,.15) or subtle)
			move(star.btn,t,{BackgroundColor3=selected and col:Lerp(white,.79) or glass})
		end
	end
	for i=1,5 do
		local b=button(strip,"Star"..i,u((i-1)/5,2,0,0),u(.2,-4,1,0),glass,11)
		local symbol,tint=icon(b,"star",pct(.5,.5),22,muted)
		feedback(b,symbol)
		stars[i]={btn=b,tint=tint}
		b.MouseEnter:Connect(function()
			if active(c) then preview=i paint(i) end
		end)
		b.MouseLeave:Connect(function()
			if preview==i then preview=nil paint(c:Get()) end
		end)
		onActivate(b,function()
			if active(c) then c:Set(c:Get()==i and 0 or i) end
		end)
	end
	c=control(self,row,opts,paint,function(n) return math.clamp(math.round(n),0,5) end)
	c._deactivate=function() preview=nil paint(c:Get(),true) end
	win:_bind(function() paint(c:Get(),true) end)
	return c
end

-- Holding changes only the progress bar. Release, loss of focus, or navigation
-- disarms the pending action. Reduced motion never shortens the required hold.
function Group:HoldButton(opts)
	local win=self.window
	local duration=opts.Duration or 1
	assert(type(duration)=="number" and duration>=.25 and duration<=30,"Duration must be 0.25..30")
	local row,label=self:_row(opts,win.compact and 56 or 70)
	label.Visible=false
	local c=attach(self,row,opts,true)
	local btn=button(row,"Hold",px(18,win.compact and 6 or 12),u(1,-36,1,win.compact and -12 or -24),white,12)
	-- Keep long-press confirmation exclusive to the main button.
	local help
	function c:_updateHelp()
		local spec=self:GetTooltip()
		local show=spec and spec.Enabled~=false and win.tipDefaults.Enabled or false
		if spec and not help then
			help=button(row,"Help",u(1,-54,.5,-18),px(36,36),glass,11)
			icon(help,"info",pct(.5,.5),19,muted)
			stroke(help,line,.4)
			onActivate(help,function() self:ShowTooltip() end)
			local conn=win.gui:GetAttributeChangedSignal("TooltipsEnabled"):Connect(function() self:_updateHelp() end)
			help.Destroying:Connect(function() conn:Disconnect() end)
		end
		if help then help.Visible=show end
		btn.Size=u(1,show and -80 or -36,1,win.compact and -12 or -24)
	end
	if opts.Tooltip then c:_updateHelp() end
	local fill=box(btn,"Fill",px(0,0),pct(0,1),white,12)
	local title=text(btn,"Caption",opts.Label,px(5,0),u(1,-10,1,0),17,ink,bold,Enum.TextXAlignment.Center)
	self:_badges(c,title,opts.Badge)
	local edge=stroke(btn,line,.34)
	local watch,focus,track
	local function colors()
		local color=opts.Danger and danger or win.accent
		btn.BackgroundColor3=color:Lerp(white,.91)
		fill.BackgroundColor3=color:Lerp(white,.63)
		edge.Color=color:Lerp(white,.52)
		title.TextColor3=color:Lerp(ink,.36)
	end
	win:_bind(colors)
	function c:Cancel()
		if win.holding==self then win.holding=nil end
		self.pending=nil
		if watch then watch:Disconnect() watch=nil end
		if focus then focus:Disconnect() focus=nil end
		if track then track:Cancel() track=nil end
		title.Text=label.Text
		move(fill,win.speed*.8,{Size=pct(0,1)})
	end
	function c:SetLabel(v)
		label.Text=v
		if not self.pending then title.Text=v end
		return self
	end
	c._deactivate=c.Cancel
	local function begin(io)
		if not active(c) or c.pending then return end
		if win.holding then win.holding:Cancel() end
		win.holding=c
		c.pending=io
		title.Text=opts.HoldingText or "按住以确认"
		move(fill,0,{Size=pct(0,1)})
		if win.speed>0 then track=move(fill,duration,{Size=full},Enum.EasingStyle.Linear) end
		focus=UserInputService.WindowFocusReleased:Connect(function() c:Cancel() end)
		watch=io.Changed:Connect(function()
			local state=io.UserInputState
			local p,o,s=io.Position,btn.AbsolutePosition,btn.AbsoluteSize
			if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel
				or (io.UserInputType==Enum.UserInputType.Touch and
					(p.X<o.X or p.Y<o.Y or p.X>o.X+s.X or p.Y>o.Y+s.Y)) then c:Cancel() end
		end)
		task.delay(duration,function()
			if c.pending~=io then return end
			local commit=active(c) and io.UserInputState~=Enum.UserInputState.End
				and io.UserInputState~=Enum.UserInputState.Cancel
			c:Cancel()
			if commit and opts.Activated then opts.Activated(c) end
		end)
	end
	btn.InputBegan:Connect(function(io)
		if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch
			or io.KeyCode==Enum.KeyCode.ButtonA or io.KeyCode==Enum.KeyCode.Return then begin(io) end
	end)
	btn.MouseLeave:Connect(function() if c.pending then c:Cancel() end end)
	btn.SelectionLost:Connect(function() if c.pending then c:Cancel() end end)
	btn.Destroying:Connect(function() if c.pending then c:Cancel() end end)
	return c
end

function Group:Banner(opts)
	local row,label=self:_row(opts,opts.Height or (self.window.compact and 86 or 98))
	local c=attach(self,row,opts,true)
	local panel=box(row,"Banner",px(16,10),u(1,-32,1,-20),white,13)
	local title=text(panel,"Heading","",px(44,7),u(1,-86,0,24),19,ink,bold)
	self:_badges(c,title,opts.Badge)
	local body=wrap(panel,"Body","",px(44,31),u(1,-53,1,-37),15,muted)
	body.TextYAlignment=Enum.TextYAlignment.Top
	label.Visible=false
	if opts.Dismissible~=false then
		local close=button(panel,"Close",u(1,-36,0,0),px(36,36))
		icon(close,"close",pct(.5,.5),15,muted)
		onActivate(close,function()
			if active(c) then
				c:SetVisible(false)
				if opts.Dismissed then opts.Dismissed(c) end
			end
		end)
	end
	function c:SetLabel(v) label.Text=v title.Text=v return self end
	function c:Set(heading,message,kind)
		local style=kinds[kind or opts.Type or opts.Kind] or kinds.info
		self:SetLabel(heading)
		panel.BackgroundColor3=style[1]:Lerp(white,.89)
		body.Text=message or ""
		if self.symbol then self.symbol:Destroy() end
		self.symbol=icon(panel,style[2],px(23,20),21,style[1])
		title.TextColor3=style[1]:Lerp(ink,.3)
		return self
	end
	return c:Set(opts.Label,opts.Text,opts.Kind)
end

local function checkList(values,limit)
	assert(type(values)=="table" and #values<=limit,"Selection limit exceeded")
	local n=0
	for i in pairs(values) do
		assert(type(i)=="number" and i%1==0 and i>=1 and i<=#values,"Array expected")
		n+=1
	end
	assert(n==#values,"Sparse array")
end

function Group:Tags(opts)
	opts=table.clone(opts)
	opts.Default=opts.Default or {}
	local limit,length=opts.MaxTags or 8,opts.MaxLength or 20
	assert(finite(limit) and limit%1==0 and limit>=1 and limit<=100 and finite(length) and length%1==0 and length>0,"Invalid tag limit")
	local win=self.window
	local row,label=self:_row(opts,84)
	label.Size=u(1,-94,0,34)
	local count=text(row,"Count","",u(1,-81,0,0),px(61,34),15,subtle,medium,Enum.TextXAlignment.Right)
	local entry,view=field(row,"Tag",px(18,34),u(1,-82,0,37),opts.Placeholder or "输入标签","",win)
	local add=button(row,"Add",u(1,-56,0,34),px(38,37),white,11)
	local plus,tint=icon(add,"plus",pct(.5,.5),19,white)
	feedback(add,plus)
	local errorLine=text(row,"Error","",px(19,73),u(1,-38,0,22),14,danger)
	errorLine.Visible=false
	local chips,c={},nil
	local function layout()
		local y=errorLine.Visible and 99 or 78
		local width=row.AbsoluteSize.X/win.scale.Scale
		local n=math.max(2,math.floor((width-28)/125))
		for i,chip in ipairs(chips) do
			chip.Position=u(((i-1)%n)/n,18-30*((i-1)%n)/n,0,y+math.floor((i-1)/n)*36)
			chip.Size=u(1/n,-30/n-6,0,31)
		end
		local h=y+math.ceil(#chips/n)*36+5
		if row.Size.Y.Offset~=h then
			row.Size=u(row.Size.X.Scale,0,0,h)
			self:_flow()
		end
	end
	local function message(s)
		errorLine.Text,errorLine.Visible=s or "",s~=nil
		view:Paint(s~=nil)
		layout()
	end
	local function paint(values)
		count.Text=#values.." / "..limit
		for i=#chips,#values+1,-1 do table.remove(chips):Destroy() end
		for i,v in ipairs(values) do
			local chip=chips[i]
			if not chip then
				chip=button(row,"Chip"..i,px(0,0),px(1,31),white,10)
				local root=icon(chip,"close",u(1,-16,.5,0),13,muted)
				root.Name="Remove"
				text(chip,"Title","",px(10,0),u(1,-38,1,0),15,ink,medium)
				onActivate(chip,function() if active(c) then c:Remove(chip:GetAttribute("TagValue")) end end)
				chips[i]=chip
			end
			chip:SetAttribute("TagValue",v)
			chip.Title.Text=v
			chip.BackgroundColor3=win.accent:Lerp(white,.84)
			chip.Title.TextColor3=win.accent:Lerp(ink,.55)
		end
		message(nil)
	end
	local function validate(v)
		if type(v)~="string" or not utf8.len(v) then return nil,"标签格式无效" end
		local s=v:match("^%s*(.-)%s*$")
		if s=="" then return nil,"请填写标签" end
		if s:find("%c") or select(3,richLimit(s,length)) then return nil,"请使用 "..length.." 字以内的单行文字" end
		return s
	end
	c=control(self,row,opts,paint,function(values)
		checkList(values,limit)
		local result={}
		for _,v in ipairs(values) do
			local s=assert(validate(v))
			assert(not table.find(result,s),"Duplicate tag")
			table.insert(result,s)
		end
		return result
	end)
	c.TextBox=entry
	function c:Add(v)
		local s,err=validate(v)
		if not s then return false,err end
		local values=self:Get()
		if table.find(values,s) then return false,"标签已存在" end
		if #values>=limit then return false,"最多添加 "..limit.." 个标签" end
		table.insert(values,s)
		self:Set(values)
		return true
	end
	function c:Remove(s)
		local values=self:Get()
		local i=table.find(values,s)
		if not i then return false end
		table.remove(values,i)
		self:Set(values)
		return true
	end
	local function submit()
		if not active(c) then return end
		local ok,err=c:Add(entry.Text)
		if ok then entry.Text="" else message(err) end
	end
	onActivate(add,submit)
	entry.FocusLost:Connect(function(enter) if enter then submit() end end)
	entry:GetPropertyChangedSignal("Text"):Connect(function() if errorLine.Visible then message(nil) end end)
	row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	win:_bind(function(col)
		add.BackgroundColor3=col
		tint(readable(col))
		paint(c:Get())
	end)
	function c:_deactivate()
		if entry:IsFocused() then entry:ReleaseFocus() end
	end
	return c
end

function Group:ListBox(opts)
	opts=table.clone(opts)
	local win=self.window
	local entries,valid=checkedOptions(opts.Options)
	local multi=opts.Multi==true
	local limit=opts.MaxSelected or math.huge
	local capacity=opts.Rows or 4
	assert(finite(capacity) and capacity%1==0 and capacity>=2 and capacity<=12,"Rows must be 2..12")
	assert(limit==math.huge or (finite(limit) and limit>=1 and limit%1==0),"Invalid MaxSelected")
	opts.Default=opts.Default or (multi and {} or entries[1])
	assert((multi and type(opts.Default)=="table") or (not multi and type(opts.Default)=="string"),"Invalid default selection")
	local top=opts.Search==false and 37 or 80
	local pitch=win.compact and 36 or 43
	local row,label=self:_row(opts,top+pitch*capacity+12)
	label.Size=u(1,-121,0,36)
	local count=text(row,"Count","",u(1,-110,0,0),px(90,36),15,subtle,medium,Enum.TextXAlignment.Right)
	local search
	if opts.Search~=false then search=field(row,"Query",px(17,36),u(1,-34,0,36),"筛选选项","",win,{Icon="search"}) end
	local list=scroll(row,"List")
	list.Position,list.Size=px(14,top),u(1,-28,0,pitch*capacity)
	local empty=text(row,"Empty","没有匹配项",px(18,top),u(1,-36,0,pitch*capacity),16,subtle,medium,Enum.TextXAlignment.Center)
	local filtered,pool,c={},nil,nil
	local function create(slot)
		local b=button(list,"Choice",px(0,0),u(1,-9,0,pitch-3),glass,10)
		local tick=box(b,"Tick",u(1,-21,.5,0),px(18,18),white,multi and 6 or 10)
		tick.AnchorPoint=center
		stroke(tick,line,.18)
		local check,tint=icon(tick,"check",pct(.5,.5),14,white)
		slot.tint=tint
		text(b,"Title","",px(12,0),u(1,-52,1,0),16,ink)
		onActivate(b,function()
			if slot.rank and active(c) then c:Choose(filtered[slot.rank]) end
		end)
		feedback(b,tick)
		hover(b,.24)
		return b
	end
	local function bind(slot,rank)
		local b=slot.node
		local name=filtered[rank]
		local value=c.value
		local chosen=multi and table.find(value,name)~=nil or value==name
		local color=win.accent
		b.Name="Choice"..rank
		b.Title.Text=name
		b.Title.TextColor3=chosen and color:Lerp(ink,.42) or muted
		b.Title.Font=chosen and bold or medium
		b.BackgroundColor3=chosen and color:Lerp(white,.84) or glass
		b.Tick.BackgroundColor3=chosen and color or white
		b.Tick.UIStroke.Enabled=not chosen
		b.Tick.Icon.Visible=chosen
		slot.tint(readable(color))
		b.Interactable=chosen or not multi or #value<limit
		b.Title.TextTransparency=b.Interactable and 0 or .52
	end
	pool=listPool(list,pitch,function() return win.scale.Scale end,create,bind,capacity+4)
	local function refresh(reset)
		if not c then return end
		if reset then
			local query=search and search.Text:lower() or ""
			table.clear(filtered)
			for _,name in ipairs(entries) do
				if plain(name):lower():find(query,1,true) then table.insert(filtered,name) end
			end
		end
		count.Text=multi and (#c.value.." / "..math.min(limit,#entries)) or (#filtered.." 项")
		empty.Visible=#filtered==0
		pool:Set(#filtered,reset and 0 or list.CanvasPosition.Y)
	end
	c=control(self,row,opts,function() refresh(false) end,function(values)
		if not multi then assert(valid[values],"Unknown choice") return values end
		checkList(values,limit)
		local seen={}
		for _,name in ipairs(values) do
			assert(valid[name] and not seen[name],"Unknown or duplicate choice")
			seen[name]=true
		end
		return values
	end)
	function c:Choose(name)
		if not valid[name] then return false end
		if not multi then self:Set(name) return true end
		local values=self:Get()
		local index=table.find(values,name)
		if index then table.remove(values,index)
		elseif #values>=limit then return false
		else table.insert(values,name) end
		self:Set(values)
		return true
	end
	function c:SetOptions(options)
		entries,valid=checkedOptions(options)
		local function keep(v)
			if not multi then return valid[v] and v or entries[1] end
			local values={}
			for _,key in ipairs(v) do if valid[key] then table.insert(values,key) end end
			return values
		end
		self.default=keep(self.default)
		self:Set(keep(self:Get()))
		refresh(true)
		return self
	end
	function c:Search(query)
		if not search then return false end
		search.Text=query
		refresh(true)
		return true
	end
	function c:_deactivate()
		if search and search:IsFocused() then search:ReleaseFocus() end
	end
	if search then search:GetPropertyChangedSignal("Text"):Connect(function() refresh(true) end) end
	win.scale:GetPropertyChangedSignal("Scale"):Connect(function() refresh(false) end)
	win:_bind(function() refresh(false) end)
	refresh(true)
	if not multi then pool:Reveal(table.find(entries,c.value)) end
	return c
end

-- Paginated data stays outside the settings snapshot. Sorting permutes
-- original indices only, so callbacks can identify the same row after sorting.
function Group:Table(opts)
	local cols=opts.Columns
	local n=#cols
	local size=opts.PageSize or 5
	assert(n>=2 and n<=4 and finite(size) and size%1==0 and size>=1 and size<=12,"Expected 2..4 columns, 1..12 rows")
	local win=self.window
	local pitch=win.compact and 35 or 42
	local row,label=self:_row(opts,122+size*pitch)
	local c=attach(self,row,opts)
	label.Size=u(1,-110,0,37)
	local count=text(row,"Count","",u(1,-94,0,0),px(75,37),15,subtle,medium,Enum.TextXAlignment.Right)
	local head=box(row,"Head",px(15,37),u(1,-30,0,36),glass,10)
	local area=box(row,"Data",px(15,75),u(1,-30,0,pitch*size))
	local empty=text(area,"Empty",opts.EmptyText or "暂无数据",px(0,0),full,16,subtle,medium,Enum.TextXAlignment.Center)
	local footer=box(row,"Pages",u(0,16,1,-44),u(1,-32,0,36))
	local page=text(footer,"Number","",px(5,0),u(1,-96,1,0),15,muted,bold)
	local buttons,headers={},{}
	local data,order={},{}
	local current,total=1,1
	local key,desc=nil,false
	for j,name in ipairs(cols) do
		local b=button(head,"Column"..j,pct((j-1)/n,0),pct(1/n,1))
		local arrow,tint=icon(b,"down",u(1,-12,.5,0),13,muted)
		local cap=text(b,"Title",name,px(9,0),u(1,-12,1,0),15,muted,bold)
		onActivate(b,function() if active(c) then c:Sort(j,key==j and not desc) end end)
		headers[j]={arrow=arrow,tint=tint,cap=cap}
	end
	for i=1,size do
		local b=button(area,"Row"..i,px(0,(i-1)*pitch),u(1,0,0,pitch-1),glass,8)
		b.BackgroundTransparency=i%2==0 and .38 or 1
		for j=1,n do
			text(b,"Cell"..j,"",u((j-1)/n,9,0,0),u(1/n,-14,1,0),15,j==1 and ink or muted,j==1 and medium or regular)
		end
		if opts.Activated then
			hover(b,.1)
			onActivate(b,function()
				local index=order[(current-1)*size+i]
				if index and active(c) then opts.Activated(table.clone(data[index]),index) end
			end)
		else b.Selectable=false end
		buttons[i]=b
	end
	local function nav(d,id,symbol)
		local b=button(footer,id,u(1,d<0 and -82 or -38,0,0),px(38,36),white,10)
		local glyph,tint=icon(b,symbol,pct(.5,.5),16,muted)
		feedback(b,glyph)
		onActivate(b,function() if active(c) then c:SetPage(current+d) end end)
		return function(enabled)
			b.Interactable=enabled
			tint(enabled and win.accent:Lerp(ink,.25) or line)
		end
	end
	local prev,nextPage=nav(-1,"Previous","left"),nav(1,"Next","right")
	local function draw()
		total=math.max(1,math.ceil(#data/size))
		current=math.clamp(current,1,total)
		empty.Visible=#data==0
		count.Text=#data.." 条"
		page.Text=current.." / "..total
		prev(current>1)
		nextPage(current<total)
		for j,h in ipairs(headers) do
			h.arrow.Visible=j==key
			h.tint(win.accent)
			h.cap.Size=u(1,j==key and -27 or -12,1,0)
			h.cap.TextColor3=j==key and win.accent:Lerp(ink,.4) or muted
			move(h.arrow,win.speed,{Rotation=desc and 0 or 180})
		end
		for i,b in ipairs(buttons) do
			local index=order[(current-1)*size+i]
			b.Visible=index~=nil
			if index then
				for j=1,n do b["Cell"..j].Text=tostring(data[index][j]) end
			end
		end
	end
	function c:GetPage() return current,total end
	function c:SetPage(p)
		assert(finite(p),"Page number required")
		current=math.floor(p)
		draw()
		return self
	end
	function c:Sort(j,descending)
		assert(j==nil or headers[j],"Invalid column")
		key,desc=j,descending==true
		table.sort(order,function(a,b)
			if not j then return a<b end
			local x,y=data[a][j],data[b][j]
			if type(x)~=type(y) then return type(x)<type(y) end
			if x==y then return a<b end
			if desc then return x>y end
			return x<y
		end)
		return self:SetPage(1)
	end
	function c:SetRows(rows)
		local values,ids={},{}
		checkList(rows,math.huge)
		for i,record in ipairs(rows) do
			assert(type(record)=="table" and #record==n,"Table row size mismatch")
			local cells={}
			for j=1,n do
				local v=record[j]
				assert(type(v)=="string" or finite(v),"Expected text or numeric cell")
				cells[j]=v
			end
			values[i],ids[i]=cells,i
		end
		data,order=values,ids
		return self:Sort(key,desc)
	end
	win:_bind(draw)
	return c:SetRows(opts.Rows or {})
end

function Page:Actions(list)
	local parent,item=self:Custom(44)
	local result={}
	item.actions=result
	for i,opts in ipairs(list) do
		local primary=opts.Primary
		local width=opts.Width or (primary and 136 or 122)
		local b=button(parent,opts.Id or "Action"..i,primary and pct(1,0) or px(0,0),px(width,44),white,13)
		if primary then b.AnchorPoint=Vector2.new(1,0) end
		local inset=opts.Icon and (primary and 19 or 8) or 0
		local label=text(b,"Label",opts.Label,px(inset,0),u(1,-inset,1,0),18,primary and white or muted,bold,Enum.TextXAlignment.Center)
		local tint
		if opts.Icon then tint=select(2,icon(b,opts.Icon,px(primary and 25 or 15,22),18,label.TextColor3)) end
		if primary then
			self.window:_bind(function(c) b.BackgroundColor3=c label.TextColor3=readable(c) if tint then tint(label.TextColor3) end end)
			hover(b,.1)
		else
			b.BackgroundTransparency=1
			hover(b,.45)
		end
		onActivate(b,opts.Activated)
		if opts.Tooltip then self.window:SetTooltip(b,opts.Tooltip) end
		if opts.Searchable==false then b:SetAttribute("Searchable",false) end
		b:SetAttribute("SearchTerms",type(opts.Keywords)=="table" and table.concat(opts.Keywords," ") or opts.Keywords or "")
		table.insert(result,b)
	end
	return result
end

-- Screen-space widgets never inherit the window's scale or backdrop.
local Float={}
Float.__index=Float

local function orientation(space)
	return space.X<space.Y and "portrait" or "landscape"
end

-- Position and the two dragged orientations are separate so returning
-- to a phone never overwrites a user's desktop placement.
local function layoutPosition(p)
	if not p then return false end
	return {p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset}
end

local function decodePosition(v,dragged)
	if v==false then return nil end
	assert(type(v)=="table" and #v==4)
	for i,x in pairs(v) do
		assert(type(i)=="number" and i>=1 and i<=4 and type(x)=="number")
		if i==1 or i==3 then
			assert(math.abs(x)<=100 and (not dragged or x==0 or x==1))
		else
			assert(math.abs(x)<=1000000 and x%1==0)
		end
	end
	return u(v[1],v[2],v[3],v[4])
end

local function checkLayoutFlag(win,flag,previous)
	if flag==nil then return end
	assert(type(flag)=="string" and #flag>0 and
		(not win.flags[flag] or (previous and win.flags[flag]==previous.layout)),
		"Duplicate or invalid layout flag")
end

local function bindLayout(widget,flag,label)
	if flag==nil then return end
	local win=widget.window
	local setting={layoutLabel=label,flag=flag}
	function setting:Get()
		return {
			Position=layoutPosition(widget.position),
			Portrait=layoutPosition(widget.locations.portrait),
			Landscape=layoutPosition(widget.locations.landscape),
			Collapsed=widget.collapsed,
		}
	end
	function setting:_normalize(v)
		assert(type(v)=="table" and type(v.Collapsed)==type(widget.collapsed))
		for key in pairs(v) do
			assert(key=="Position" or key=="Portrait" or key=="Landscape" or key=="Collapsed")
		end
		return {
			Position=layoutPosition(decodePosition(v.Position,false)),
			Portrait=layoutPosition(decodePosition(v.Portrait,true)),
			Landscape=layoutPosition(decodePosition(v.Landscape,true)),
			Collapsed=v.Collapsed,
		}
	end
	function setting:Set(value)
		assert(not widget.dead,"Widget has been destroyed")
		local layout=self:_normalize(value)
		widget.position=decodePosition(layout.Position,false)
		widget.locations.portrait=decodePosition(layout.Portrait,true)
		widget.locations.landscape=decodePosition(layout.Landscape,true)
		if layout.Collapsed~=nil then widget:SetCollapsed(layout.Collapsed)
		else win:_refreshHUD() end
		return self
	end
	setting.default=setting:Get()
	function setting:Reset() return self:Set(self.default) end
	widget.layout=setting
	win.flags[flag]=setting
	table.insert(win.flagOrder,flag)
end

local function floatAt(owner,node,options,position)
	local widget=setmetatable({window=owner,Frame=node,opts=options,visible=options.Visible~=false,
		home=position,position=options.Position,locations={},auto=options.AutoHide~=false},Float)
	table.insert(owner.floats,widget)
	return widget
end

-- Dragged, right-aligned Hotkeys store a margin internally. Public positions
-- still address the top left, even while the header is changing width.
function Float:_location(space)
	local p=self.locations[orientation(space)]
	if self.keepRight and p and p.X.Scale==1 then
		return p-px(self.Frame.Size.X.Offset,0)
	end
	return p or self.position
end

function Float:_place()
	local win,node=self.window,self.Frame
	local space=win.safe.AbsoluteSize
	if self.dead or space.X<1 or space.Y<1 then return end
	local size=Vector2.new(node.Size.X.Offset,node.Size.Y.Offset)
	local p=self:_location(space) or self.home(self,space,size)
	local x=math.clamp(math.round(space.X*p.X.Scale+p.X.Offset),4,math.max(4,space.X-size.X-4))
	local y=math.clamp(math.round(space.Y*p.Y.Scale+p.Y.Offset),4,math.max(4,space.Y-size.Y-4))
	node.Position=px(x,y)
	if node==win.launcher then return end
	local show=self.visible and not self.empty
	if show and self.auto and win.frame.Visible and not win.mini and not self.dragging then
		local origin=win.frame.AbsolutePosition-win.safe.AbsolutePosition
		local dim=win.frame.AbsoluteSize
		show=x+size.X<=origin.X or y+size.Y<=origin.Y or x>=origin.X+dim.X or y>=origin.Y+dim.Y
	end
	if self.renderVisibility then self.renderVisibility(show) return end
	node.Visible=show
	if self.onDisplay then self.onDisplay(show) end
end

function Float:SetPosition(pos)
	assert(pos==nil or typeof(pos)=="UDim2","Position must be a UDim2")
	self.position=pos
	table.clear(self.locations)
	self:_place()
	if self==self.window.watermark then self.window:_placeNotices() end
	return self
end
function Float:GetPosition()
	return self:_location(self.window.safe.AbsoluteSize) or self.Frame.Position
end
function Float:ResetPosition() return self:SetPosition(nil) end
function Float:SetVisible(v)
	self.visible=v==true
	self.window:_refreshHUD()
	return self
end
function Float:SetTitle(title)
	self.caption.Text=title
	self.window:_refreshHUD()
	return self
end
function Float:Destroy()
	if self.dead then return end
	self.dead=true
	local win=self.window
	if self.cleanup then self.cleanup() end
	if self.tick then self.tick:Disconnect() self.tick=nil end
	local i=table.find(win.floats,self)
	if i then table.remove(win.floats,i) end
	if self.layout then
		local flag=self.layout.flag
		win.flags[flag]=nil
		table.remove(win.flagOrder,table.find(win.flagOrder,flag))
	end
	if win.hotkeys==self then win.hotkeys=nil end
	if win.watermark==self then win.watermark=nil end
	self.Frame:Destroy()
	win:_refreshHUD()
end

-- A release after motion must never open the window or run a quick action.
function Float:_drag(handle,clicked)
	local detector=new("UIDragDetector",handle,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset})
	local start,origin,lastEnd
	local function drag(at)
		if not start or self.dead then return end
		local delta=at-start
		if not self.dragging and delta.Magnitude<6 then return end
		self.dragging=true
		self.locations[orientation(self.window.safe.AbsoluteSize)]=px(origin.X.Offset+delta.X,origin.Y.Offset+delta.Y)
		self:_place()
	end
	detector.DragStart:Connect(function(at)
		start,origin,self.dragging=at,self.Frame.Position,false
	end)
	detector.DragContinue:Connect(drag)
	detector.DragEnd:Connect(function(at)
		if self.dead or not start then return end
		drag(at)
		local moved=self.dragging
		start,self.dragging,lastEnd=nil,false,os.clock()
		if moved then
			-- Preserve the nearest edge on rotation and resolution changes.
			local p,space=self.Frame.Position,self.window.safe.AbsoluteSize
			local x,y=p.X.Offset,p.Y.Offset
			local dx=x+self.Frame.Size.X.Offset/2>space.X/2 and 1 or 0
			local dy=y+self.Frame.Size.Y.Offset/2>space.Y/2 and 1 or 0
			if self.keepRight and dx==1 then x+=self.Frame.Size.X.Offset end
			self.locations[orientation(space)]=u(dx,x-space.X*dx,dy,y-space.Y*dy)
			self:_place()
			if self==self.window.watermark then self.window:_placeNotices() end
		elseif clicked and self.Frame.Visible then clicked() end
	end)
	if clicked then
		handle.Activated:Connect(function()
			if not self.dead and not start and (not lastEnd or os.clock()-lastEnd>.25) and self.Frame.Visible then clicked() end
		end)
	end
	return detector
end

function Window:_attachLauncher(position,layoutFlag)
	checkLayoutFlag(self,layoutFlag)
	local f=floatAt(self,self.launcher,{Position=position},function(_,space,size)
		if self.watermark and self.watermark.visible then
			if space.X<460 then return u(0,12,1,-size.Y-148) end
			return px(12,12)
		end
		return u(.5,-size.X/2,0,12)
	end)
	self.launcherWidget=f
	bindLayout(f,layoutFlag,"浮标位置")
	f:_drag(self.launcher,function() self:SetVisible(true) end)
	local function avoidWindow()
		if self.dead then return end
		for _,widget in ipairs(self.floats) do widget:_place() end
	end
	self.frame:GetPropertyChangedSignal("Position"):Connect(avoidWindow)
	self.frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(avoidWindow)
end

function Window:SetLauncherPosition(p) self.launcherWidget:SetPosition(p) return self end
function Window:GetLauncherPosition() return self.launcherWidget:GetPosition() end
function Window:ResetHUD()
	for _,widget in ipairs(self.floats) do
		widget.position=nil
		table.clear(widget.locations)
	end
	self:_refreshHUD()
end

function Window:_refreshHUD()
	if self.dead then return end
	for _,widget in ipairs(self.floats) do
		if widget.draw then widget.draw() end
		widget:_place()
	end
	if self.tray then self:_placeNotices() end
end

function Window:_queueHUD()
	if self.dead or self.hudQueued or #self.floats<=1 then return end
	self.hudQueued=true
	task.defer(function()
		self.hudQueued=false
		self:_refreshHUD()
	end)
end

local function hudCard(win,name,opts,position,isButton)
	local dark=opts.Theme=="Dark"
	local bg=dark and hex("19262E") or hex("F6F8FF")
	local node=box(win.safe,name,px(0,0),px(100,40),bg,13,isButton and "TextButton" or "Frame")
	if isButton then node.Text="" node.AutoButtonColor=false end
	node.BackgroundTransparency=dark and .055 or .035
	node.ZIndex=4
	stroke(node,dark and hex("617581") or white,.29,1.2)
	new("UIGradient",node,{Color=ColorSequence.new(white,hex("E7EEFF")),Rotation=72})
	local surface=floatAt(win,node,opts,position)
	surface.ink=dark and hex("F2FAFC") or ink
	surface.muted=dark and hex("B9CDD2") or muted
	surface.base=dark and hex("344751") or hex("E0E9FF")
	surface.dark=dark
	return surface
end

function Float:_color()
	local c=self.window.accent
	if self.dark then return c:Lerp(hex("A1F3EE"),.55) end
	return c:Lerp(ink,.18)
end

function Window:QuickButton(opts)
	opts=opts or {}
	checkLayoutFlag(self,opts.LayoutFlag)
	local target=opts.Target
	if target then
		assert(target.group.window==self and type(target:Get())=="boolean","Expected a toggle from this window")
		target.hasShortcut=true
	end
	local widget=hudCard(self,opts.Id or "QuickButton",opts,function(button,space,size)
		local i=0
		for _,other in ipairs(self.floats) do
			if other==button then break end
			if other.quick and other.visible then i+=1 end
		end
		-- Leave space for the mobile thumbstick and jump button.
		local touch=UserInputService.TouchEnabled or space.X<460
		local bottom=touch and 148 or 12
		local rows=math.max(1,math.floor((space.Y-bottom-56)/(size.Y+8)))
		local col=math.floor(i/rows)
		return u(1,-size.X-12-col*(size.X+8),1,-size.Y-bottom-(i%rows)*(size.Y+8))
	end,true)
	widget.quick=true
	bindLayout(widget,opts.LayoutFlag,opts.Label and (opts.Label.."位置") or "快捷按钮位置")
	local b=widget.Frame
	local _,tint=icon(b,opts.Icon or "controls",px(23,22),20,ink)
	local label=text(b,"Caption",opts.Label or "",px(41,0),u(1,-54,1,0),16,widget.ink,bold)
	widget.caption=label
	local dot=box(b,"Status",u(1,-14,.5,0),px(7,7),line,8)
	dot.AnchorPoint=center
	dot.Visible=target~=nil
	widget.draw=function()
		local on=target and target:Get()
		local color=widget:_color()
		local width=math.clamp(opts.Width or (label.Text=="" and 46 or 136),46,math.max(46,self.safe.AbsoluteSize.X-12))
		b.Size=px(width,44)
		label.Size=u(1,target and -65 or -54,1,0)
		dot.Position=width==46 and px(37,8) or u(1,-14,.5,0)
		dot.BackgroundColor3=on and color or line
		tint(on and color or widget.muted)
		label.TextColor3=on and color or widget.ink
		b.Interactable=not target or target.enabled
	end
	widget:_drag(b,function()
		if not b.Interactable or self.listening or self.popup or #self.layers>0 then return end
		if target then target:Set(not target:Get()) end
		if opts.Activated then opts.Activated(widget) end
	end)
	self:_refreshHUD()
	return widget
end

-- @studio TouchShortcuts Window,UserInputService,floatAt,orientation,box,button,text,new,stroke,move,icon,px,pct,u,full,center,white,ink,hex,bold,readable,plain,keyName
-- A tap dispatches once on release. A long press owns the pointer until release.
local function home(widget,space,size)
	local side=size.X+8
	local top=math.max(52,math.floor(space.Y*.25))
	local bottom=math.min(148,math.floor(space.Y*.28))
	local rows=math.max(1,math.floor((space.Y-top-bottom)/side))
	local cols=math.max(1,math.floor((space.X-24)/side))
	local function free(at)
		local x,y=space.X+at.X.Offset,at.Y.Offset
		for _,v in ipairs(widget.window.floats) do
			if v==widget then break end
			if v.visible and v.quick and not v.dead then
				local pos,dim=v.Frame.Position,v.Frame.Size
				if x<pos.X.Offset+dim.X.Offset+4 and x+size.X+4>pos.X.Offset and y<pos.Y.Offset+dim.Y.Offset+4 and y+size.Y+4>pos.Y.Offset then return false end
			end
		end
		return true
	end
	for col=0,cols-1 do
		for row=0,rows-1 do
			local at=u(1,-size.X-8-col*side,0,top+row*side)
			if free(at) then return at end
		end
	end
	return u(1,-size.X-8,.5,-size.Y/2)
end

function Window:_shortcut(bind,config,paint)
	local win=self
	local b=button(win.safe,"TouchShortcut",px(0,0),px(46,46))
	b.ZIndex=10
	local widget=floatAt(win,b,{Position=config.Position or nil,AutoHide=config.AutoHide~=false},home)
	widget.quick=true
	widget.locations=bind.shortcutLocations
	widget.renderVisibility=function(show)
		if show==b.Visible then return end
		b.Visible=show
		if show and config.Animate~=false and win.speed>0 then
			local scale=b.Face.UIScale
			scale.Scale=.5
			move(scale,win.speed,{Scale=1},Enum.EasingStyle.Back)
		end
	end
	local face=box(b,"Face",pct(.5,.5),full,white,23)
	face.AnchorPoint=center
	local zoom=new("UIScale",face,{Scale=.35})
	local edge=stroke(face,white,.56,1.2)
	local halo=box(face,"Grip",pct(.5,.5),u(1,8,1,8),nil,27)
	halo.AnchorPoint=center
	local ring=stroke(halo,white,1,2)
	local caption=text(face,"Label","",px(5,0),u(1,-10,1,0),16,white,bold,Enum.TextXAlignment.Center)
	caption.TextScaled=true
	new("UITextSizeConstraint",caption,{MinTextSize=10,MaxTextSize=17})
	local glyph,tint
	local drag,hot=false,false
	local speed=0
	local function animate(size)
		move(zoom,speed,{Scale=size},Enum.EasingStyle.Back)
	end
	function widget:Configure(patch)
		for k,v in pairs(patch) do config[k]=v end
		if patch.Position~=nil then self:SetPosition(patch.Position or nil) end
		self.auto=config.AutoHide~=false
		local size=math.clamp(config.Size or 46,36,84)
		local radius=math.clamp(config.Radius or size/2,0,size/2)
		b.Size=px(size,size)
		face.UICorner.CornerRadius=UDim.new(0,radius)
		halo.UICorner.CornerRadius=UDim.new(0,radius+4)
		if glyph then glyph:Destroy() glyph,tint=nil,nil end
		if config.Icon then glyph,tint=icon(face,config.Icon,pct(.5,.5),math.floor(size*.48),white) end
		caption.Visible=not glyph
		if self.draw then self.draw(true) self:_place() end
		return self
	end
	widget:Configure({})
	local last={}
	widget.draw=function(force)
		if force then table.clear(last) end
		speed=config.Animate==false and 0 or win.speed
		local active=bind.mode=="Hold" and bind.down or (bind.mode~="Hold" and bind.target and bind.target:Get())
			or (bind.windowToggle and win.frame.Visible and not win.mini) or bind.flash~=nil
		local enabled=bind.enabled and (not bind.target or bind.target.enabled)
		local accent=config.Color or win.accent
		local base=config.Background or (config.Theme=="Light" and white or hex("17223B"))
		local bg=(active or drag) and accent or base
		local fg=config.TextColor or readable(bg)
		local opacity=math.clamp(config.Opacity or .78,.15,1)
		local alpha=not enabled and .68 or (active or hot or drag) and .04 or 1-opacity
		local key=bind:Get()
		caption.Text=config.Label or (key~="None" and keyName(key) or bind.hotkeyLabel or plain(bind.Frame.Label.Text))
		b.Interactable=enabled
		if last[1]~=bg or last[2]~=alpha or last[3]~=fg then
			last={bg,alpha,fg}
			move(face,speed,{BackgroundColor3=bg,BackgroundTransparency=alpha})
			move(caption,speed,{TextColor3=fg})
			move(edge,speed,{Transparency=active and .18 or .6,Color=fg})
			if tint then tint(fg) end
		end
	end
	local touch,origin,start,armed,wandered,started
	local signals={}
	local function listen(signal,fn)
		table.insert(signals,signal:Connect(fn))
	end
	local function finish(cancel)
		if not touch then return end
		local tap=not cancel and not drag and not wandered and (config.Draggable==false or os.clock()-started<math.clamp(config.DragDelay or .5,.15,2))
		if armed then task.cancel(armed) armed=nil end
		for _,sig in ipairs(signals) do sig:Disconnect() end
		table.clear(signals)
		touch=nil
		if drag then
			local p,space=b.Position,win.safe.AbsoluteSize
			local right=p.X.Offset+b.Size.X.Offset/2>space.X/2 and 1 or 0
			local bottom=p.Y.Offset+b.Size.Y.Offset/2>space.Y/2 and 1 or 0
			widget.locations[orientation(space)]=u(right,p.X.Offset-right*space.X,bottom,p.Y.Offset-bottom*space.Y)
		end
		drag,hot,widget.dragging=false,false,false
		if win.dead or widget.dead then return end
		move(ring,speed,{Transparency=1})
		animate(1)
		if tap and b.Visible and b.Interactable then
			if bind.mode=="Hold" then
				if bind.touchHeld then bind:Release() else
					if bind:Press() and bind.down then bind.touchHeld=true end
				end
			else bind:Trigger() end
		end
		widget.draw()
	end
	b.InputBegan:Connect(function(io)
		local mouse=io.UserInputType==Enum.UserInputType.MouseButton1
		if not mouse and io.UserInputType~=Enum.UserInputType.Touch then return end
		if touch or not b.Interactable or win.listening or win.popup or #win.layers>0 then return end
		touch,origin,start,started=io,b.Position,Vector2.new(io.Position.X,io.Position.Y),os.clock()
		hot,wandered=true,false
		widget.draw()
		animate(.9)
		if config.Draggable~=false then
			local delayTime=math.clamp(config.DragDelay or .5,.15,2)
			if speed>0 then move(ring,delayTime,{Transparency=.15},Enum.EasingStyle.Linear) end
			armed=task.delay(delayTime,function()
				armed=nil
				if touch~=io or widget.dead or win.dead or wandered then return end
				drag,widget.dragging=true,true
				widget.draw()
				animate(1.1)
				move(ring,speed,{Transparency=.08})
			end)
		end
		listen(UserInputService.InputChanged,function(changed)
			if mouse and changed.UserInputType~=Enum.UserInputType.MouseMovement then return end
			if not mouse and changed~=io then return end
			local delta=Vector2.new(changed.Position.X,changed.Position.Y)-start
			if not drag then
				if delta.Magnitude>10 then wandered=true end
				return
			end
			widget.locations[orientation(win.safe.AbsoluteSize)]=px(origin.X.Offset+delta.X,origin.Y.Offset+delta.Y)
			widget:_place()
		end)
		listen(UserInputService.InputEnded,function(ended)
			if ended==io or (mouse and ended.UserInputType==Enum.UserInputType.MouseButton1) then
				finish(ended.UserInputState==Enum.UserInputState.Cancel)
			end
		end)
		listen(UserInputService.WindowFocusReleased,function() finish(true) end)
		listen(b:GetPropertyChangedSignal("Visible"),function() if not b.Visible then finish(true) end end)
	end)
	widget.cleanup=function()
		if b.Visible and not win.dead and speed>0 then
			local ghost=b:Clone()
			ghost.Name,ghost.Interactable,ghost.Parent="ShortcutExit",false,win.safe
			move(ghost.Face.UIScale,speed,{Scale=.05})
			task.delay(speed,function() ghost:Destroy() end)
		end
		finish(true)
		if bind.touchHeld then bind:Release() end
		bind.touchButton=nil
		if not win.dead then paint() end
	end
	bind.touchButton=widget
	widget.draw()
	widget:_place()
	paint()
	animate(1)
	return widget
end
-- @endstudio


-- @studio Watermark Window,checkLayoutFlag,floatAt,bindLayout,finite,captionWidth,rich,readable,move,box,px,u,pct,full,text,icon,mark,new,stroke,ink,muted,white,hex,bold,Players
-- A field's display order and its narrow-screen priority are independent.
local presets={
	User={Icon="person",Priority=60},
	FPS={Icon="pulse",Priority=100,Suffix=" FPS",Chip=true},
	Ping={Icon="ping",Priority=80,Suffix=" ms",Chip=true},
	Time={Icon="clock",Priority=40},
}
local defaults={"User","FPS","Ping","Time"}
local clocks={Short="%H:%M",Seconds="%H:%M:%S",Twelve="%I:%M %p"}
local corners={TopLeft={0,0},TopRight={1,0},BottomLeft={0,1},BottomRight={1,1}}
local bounds={
	MaxWidth={80,4096},Height={30,72},Radius={0,36},Gap={0,20},Opacity={0,1},
	TitleSize={12,28},TextSize={11,22},IconSize={10,26},TitleWidth={32,420},
	Duration={0,1},Interval={.25,15},Margin={4,80},
}
local function checkColor(c,name)
	assert(c==nil or c==false or typeof(c)=="Color3",name.." must be a Color3 or false")
end
local function checkIcon(v)
	return v==false or type(v)=="string" or (finite(v) and v>0)
end
local function cloneOptions(options)
	local t=table.clone(options)
	t.Order=options.Order and table.clone(options.Order)
	t.Fields={}
	for id,field in pairs(options.Fields or {}) do t.Fields[id]=table.clone(field) end
	return t
end
local function merged(options,patch)
	local nextOpts=cloneOptions(options)
	for k,v in pairs(patch) do
		if k=="Fields" then
			assert(type(v)=="table","Fields must be a table")
			for id,field in pairs(v) do
				assert(type(id)=="string" and #id>0 and not table.find({"Brand","Emblem","Plate","Divider","Shadow"},id),"Invalid watermark field name")
				local spec=nextOpts.Fields[id] or {}
				if type(field)=="table" then
					for key,value in pairs(field) do spec[key]=value end
				elseif type(field)=="boolean" then
					spec.Visible=field
				else
					spec.Text=field
				end
				if spec.Text==false then spec.Text=nil end
				if spec.Text~=nil then assert(type(spec.Text)=="string" or finite(spec.Text),"Expected watermark field text") end
				if spec.Visible~=nil then assert(type(spec.Visible)=="boolean","Expected boolean Visible") end
				if spec.Icon~=nil then assert(checkIcon(spec.Icon),"Invalid field icon") end
				if spec.Width~=nil then assert(finite(spec.Width) and spec.Width>=32 and spec.Width<=640,"Field Width must be 32..640") end
				if spec.Priority~=nil then assert(finite(spec.Priority),"Expected numeric Priority") end
				if spec.Suffix~=nil then assert(type(spec.Suffix)=="string","Expected string Suffix") end
				if spec.Prefix~=nil then assert(type(spec.Prefix)=="string","Expected string Prefix") end
				for _,key in {"Color","Background","IconColor"} do checkColor(spec[key],key) end
				nextOpts.Fields[id]=spec
			end
		elseif k=="Order" then
			assert(type(v)=="table","Order must be an array")
			for i in pairs(v) do
				assert(type(i)=="number" and i%1==0 and i>=1 and i<=#v,"Order must be an array")
			end
			nextOpts.Order=table.clone(v)
		elseif k=="MaxWidth" and v==false then
			nextOpts.MaxWidth=nil
		else
			nextOpts[k]=v
		end
	end
	local seen={}
	-- Top-level toggles and field-only patches address the same visibility state.
	for id in pairs(presets) do
		local spec=nextOpts.Fields[id]
		local field=patch.Fields and patch.Fields[id]
		if patch[id]~=nil then
			if spec then spec.Visible=nil end
		elseif spec and (type(field)=="boolean" or (type(field)=="table" and field.Visible~=nil)) then
			if spec.Visible and nextOpts[id]==false then nextOpts[id]=true end
		end
	end
	for i=1,#(nextOpts.Order or {}) do
		local id=nextOpts.Order[i]
		assert((presets[id] or nextOpts.Fields[id]) and not seen[id],"Unknown or duplicate watermark field at "..i)
		seen[id]=true
	end
	for k,r in pairs(bounds) do
		local v=nextOpts[k]
		if v~=nil then assert(finite(v) and v>=r[1] and v<=r[2],k.." must be "..r[1]..".."..r[2]) end
	end
	for _,k in {"Accent","TextColor","MutedColor","Background","ChipColor","BorderColor"} do checkColor(nextOpts[k],k) end
	assert(nextOpts.Title==nil or type(nextOpts.Title)=="string","Title must be a string")
	assert(nextOpts.Logo==nil or nextOpts.Logo==true or checkIcon(nextOpts.Logo),"Invalid Logo")
	assert(nextOpts.Position==nil or typeof(nextOpts.Position)=="UDim2","Expected a UDim2")
	assert(nextOpts.Theme==nil or nextOpts.Theme=="Light" or nextOpts.Theme=="Dark","Theme must be Light or Dark")
	assert(nextOpts.Style==nil or table.find({"Glass","Solid","Minimal"},nextOpts.Style),"Unknown watermark Style")
	assert(corners[nextOpts.Anchor or "TopRight"],"Unknown watermark Anchor")
	assert(clocks[nextOpts.TimeFormat or "Short"],"Unknown TimeFormat")
	return nextOpts
end

function Window:Watermark(opts)
	local config=merged({Title=self.brand.Text},opts or {})
	checkLayoutFlag(self,config.LayoutFlag,self.watermark)
	if self.watermark then self.watermark:Destroy() end
	local bar=box(self.safe,"Watermark",px(0,0),px(1,1),nil,nil,"CanvasGroup")
	bar.ZIndex=4
	bar.Visible=false
	local widget=floatAt(self,bar,config,function(_,_,size)
		local at=corners[config.Anchor or "TopRight"]
		local m=config.Margin or 12
		return u(at[1],at[1]==1 and -size.X-m or m,at[2],at[2]==1 and -size.Y-m or m)
	end)
	self.watermark=widget
	widget.keepRight=true
	bindLayout(widget,config.LayoutFlag,"水印位置")
	local plate=box(bar,"Plate",px(1,1),u(1,-2,1,-2),white,13)
	local edge=stroke(plate,white,.28,1)
	local shade=new("UIGradient",plate,{Color=ColorSequence.new(white,hex("E5ECFF")),Rotation=70})
	local tile=box(bar,"Emblem",px(0,0),px(32,32),self.accent,9)
	new("UIGradient",tile,{Color=ColorSequence.new(white,hex("B8CEFF")),Rotation=65})
	local title=text(bar,"Brand",config.Title,px(0,0),px(74,44),18,ink,bold)
	widget.caption=title
	local divider=box(bar,"Divider",px(0,0),px(1,18),muted)
	divider.BackgroundTransparency=.72

	local player=Players.LocalPlayer
	local slots={}
	local metrics={FPS="–",Ping="–"}
	local shown,dirty=false,true
	local lastSize,lastAccent,lastMotion
	local logo,paint,logoKey,logoSize
	local function duration()
		if self.speed<=0 or config.Motion==false then return 0 end
		return config.Duration or .26
	end
	local function fieldValue(s)
		local spec=s.spec
		local val=spec.Text
		if val==nil then
			if s.id=="User" then
				val=type(config.User)=="string" and config.User or (player and player.DisplayName or "Player")
			elseif s.id=="Time" then
				val=os.date(clocks[config.TimeFormat or "Short"])
			else
				val=metrics[s.id] or s.id
			end
		end
		return (spec.Prefix or "")..tostring(val)..(spec.Suffix or "")
	end
	local function updateText(s,value,seconds)
		local label=s.label
		value=rich(value)
		if label.Text==value and seconds>0 then return end
		local roll=seconds>0 and config.AnimateValues~=false and s.visible and label.Text~=""
		local ghost=s.ghost
		if roll then
			ghost.Text,ghost.TextSize,ghost.TextColor3=label.Text,label.TextSize,label.TextColor3
			ghost.Position,ghost.TextTransparency=label.Position,label.TextTransparency
			move(ghost,seconds,{Position=u(0,0,-.42,0),TextTransparency=1})
			label.Position,label.TextTransparency=u(0,0,.4,0),.8
		else
			move(ghost,0,{Position=px(0,0),TextTransparency=1})
		end
		label.Text=value
		move(label,roll and seconds or 0,{Position=px(0,0),TextTransparency=0})
	end
	local function makeCell(id)
		local node=box(bar,id,px(0,0),px(1,1),nil,nil,"CanvasGroup")
		local bg=box(node,"Chip",px(0,0),full,white,9)
		local clip=box(node,"Text",px(0,0),full)
		clip.ClipsDescendants=true
		local label=text(clip,"Value","",px(0,0),full,15,ink,bold)
		local ghost=label:Clone()
		ghost.Name,ghost.TextTransparency,ghost.Parent="Previous",1,clip
		local slot={id=id,node=node,chip=bg,clip=clip,label=label,ghost=ghost}
		slots[id]=slot
		return slot
	end
	local function styleGlyph(s,glyph,size,tint)
		if glyph~=s.symbol or size~=s.size then
			if s.image then s.image:Destroy() end
			s.image,s.tint=nil,nil
			s.symbol,s.size=glyph,size
			if glyph then s.image,s.tint=icon(s.node,glyph,u(0,8+size/2,.5,0),size,tint) end
		end
		if s.tint then s.tint(tint) end
	end
	local function collect()
		local order=table.clone(config.Order or {})
		if #order==0 then
			order=table.clone(defaults)
			local custom={}
			for key in pairs(config.Fields) do if not presets[key] then table.insert(custom,key) end end
			table.sort(custom)
			for _,id in ipairs(custom) do table.insert(order,id) end
		end
		local list={}
		for _,id in ipairs(order) do
			local spec=table.clone(presets[id] or {})
			for k,v in pairs(config.Fields[id] or {}) do spec[k]=v end
			if spec.Visible~=false and (not presets[id] or config[id]~=false) then
				local slot=slots[id] or makeCell(id)
				slot.spec,slot.order=spec,#list+1
				table.insert(list,slot)
			end
		end
		return list
	end
	local function draw()
		local space=self.safe.AbsoluteSize
		local speed=duration()
		if not dirty and lastSize==space and lastAccent==self.accent and lastMotion==speed then return end
		local t=shown and lastSize==space and speed or 0
		dirty,lastSize,lastAccent,lastMotion=false,space,self.accent,speed
		local small=config.Compact~=false
		local narrow=space.X<600 or space.Y<420
		local dark=config.Theme=="Dark"
		local minimal=config.Style=="Minimal"
		local accent=config.Accent or self.accent
		local fg=config.TextColor or (dark and hex("F4F7FF") or ink)
		local dim=config.MutedColor or (dark and hex("C4D4EB") or muted)
		local base=config.Background or (dark and hex("152039") or hex("F6F9FF"))
		local chip=config.ChipColor or base:Lerp(accent,dark and .24 or .11)
		local color=dark and accent:Lerp(white,.48) or accent:Lerp(ink,.15)
		local h=math.round(config.Height or (small and 32 or 44))
		local pad=small and 4 or 6
		local cellH=h-2*pad
		local radius=math.min(config.Radius or 13,h/2)
		local gap=config.Gap or pad
		local fs=math.min(config.TextSize or (small and 13 or 15),cellH-3)
		local is=math.min(config.IconSize or (small and 14 or 16),cellH-2)
		local max=math.max(1,math.floor(math.min(config.MaxWidth or (small and (narrow and 192 or 264) or math.huge),space.X-2*(config.Margin or 12))))
		local opacity=config.Opacity or (config.Style=="Solid" and 1 or (small and .85 or .96))
		shade.Enabled=config.Style==nil or config.Style=="Glass"
		move(plate,t,{BackgroundTransparency=1-opacity,BackgroundColor3=base})
		move(plate.UICorner,t,{CornerRadius=UDim.new(0,math.max(0,radius-1))})
		edge.Enabled=config.Border~=false
		move(edge,t,{Color=config.BorderColor or (dark and hex("667895") or white)})
		local x=pad
		tile.Visible=config.Logo~=false and max>=cellH+pad*2
		if tile.Visible then
			local n=math.round(cellH*.66)
			if logoKey~=config.Logo or logoSize~=n then
				if logo then logo:Destroy() end
				logoKey,logoSize=config.Logo,n
				if logoKey==nil or logoKey==true then
					logo,paint=mark(tile,pct(.5,.5),n)
				else
					logo,paint=icon(tile,logoKey,pct(.5,.5),n,white)
				end
			end
			paint(readable(accent))
			move(tile,t,{BackgroundColor3=accent,Size=px(cellH,cellH),Position=px(pad,pad)})
			move(tile.UICorner,t,{CornerRadius=UDim.new(0,math.min(radius,cellH*.32))})
			x+=cellH
		end
		title.Text=rich(config.Title)
		title.Visible=config.ShowTitle~=false and title.Text~=""
		if title.Visible then
			x+=tile.Visible and 8 or 6
			title.TextSize=math.min(config.TitleSize or (small and 15 or 18),h-6)
			local tw=math.max(0,math.min(config.TitleWidth or 162,captionWidth(title.Text,title.TextSize)+3,max-x-pad))
			move(title,t,{Position=px(x,0),Size=px(tw,h),TextColor3=fg})
			x+=tw+4
		end
		local brand=x>pad
		x=math.min(max-pad,x)
		local list=collect()
		local ranked=table.clone(list)
		table.sort(ranked,function(a,b)
			local av,bv=a.spec.Priority or 70,b.spec.Priority or 70
			if av==bv then return a.order<b.order end
			return av>bv
		end)
		local used=x+pad
		local active={}
		local count=0
		for _,s in ipairs(ranked) do
			local spec=s.spec
			local symbol=config.Icons~=false and spec.Icon
			local value=fieldValue(s)
			local sample=value
			if (s.id=="FPS" or s.id=="Ping") and spec.Text==nil then
				sample=(spec.Prefix or "")..(s.id=="FPS" and "888" or "8888")..(spec.Suffix or "")
			elseif s.id=="Time" and spec.Text==nil then
				sample=({Short="88:88",Seconds="88:88:88",Twelve="88:88 PM"})[config.TimeFormat or "Short"]
			end
			local lead=symbol and 12+is or 8
			local span=spec.Width or math.min(208,captionWidth(sample,fs)+lead+10-(small and 2 or 0))
			span=math.max(span,lead+8)
			local inset=(brand or count>0) and gap or 0
			if used+inset+span<=max then
				used+=inset+span
				active[s]=true
				s.width,s.lead,s.value,s.glyph=span,lead,value,symbol
				count+=1
			end
		end
		divider.Visible=brand and count>0 and config.Divider~=false and gap>=3
		move(divider,t,{Position=px(x+gap/2,(h-cellH*.58)/2),Size=px(1,cellH*.58),BackgroundColor3=dim})
		local first=true
		for _,s in ipairs(list) do
			if not active[s] then continue end
			local spec=s.spec
			if brand or not first then x+=gap end
			first=false
			local useChip=spec.Chip
			if useChip==nil then useChip=not minimal and not presets[s.id] end
			if minimal and (not config.Fields[s.id] or config.Fields[s.id].Chip==nil) then useChip=false end
			styleGlyph(s,s.glyph,is,spec.IconColor or (useChip and color or dim))
			move(s.chip,t,{BackgroundColor3=spec.Background or chip,BackgroundTransparency=useChip and 0 or 1})
			move(s.chip.UICorner,t,{CornerRadius=UDim.new(0,math.min(radius,cellH*.31))})
			s.label.TextSize=fs
			s.label.TextColor3=spec.Color or fg
			s.clip.Position=px(s.lead,0)
			s.clip.Size=u(1,-s.lead-4,1,0)
			updateText(s,s.value,math.min(.18,t))
			if not s.visible then
				s.node.Position=px(x,pad+6)
				s.node.Size=px(s.width,cellH)
				s.node.GroupTransparency=1
			end
			s.node.Visible,s.visible=true,true
			move(s.node,t,{Position=px(x,pad),Size=px(s.width,cellH),GroupTransparency=0})
			x+=s.width
		end
		for _,s in pairs(slots) do
			if not active[s] and s.node.Visible then
				s.visible=false
				local fade=move(s.node,t*.5,{GroupTransparency=1,Position=px(s.node.Position.X.Offset,pad-5)})
				local function finish()
					if not widget.dead and not s.visible then s.node.Visible=false end
				end
				if fade then fade.Completed:Once(finish) else finish() end
			end
		end
		widget.empty=not brand and count==0
		move(bar,t,{Size=px(math.min(used,max),h)})
	end

	local function live(id)
		local slot=slots[id]
		return slot and slot.visible and slot.spec.Text==nil
	end
	local elapsed,frames=0,0
	local function sample()
		if live("Ping") and player then
			local ok,seconds=pcall(player.GetNetworkPing,player)
			metrics.Ping=ok and seconds>=0 and tostring(math.round(seconds*1000)) or "–"
		end
		for _,id in ipairs({"FPS","Ping","Time"}) do
			if live(id) then
				local slot=slots[id]
				updateText(slot,fieldValue(slot),math.min(.16,duration()))
			end
		end
	end
	local function sync(visible)
		if visible and (live("FPS") or live("Ping") or live("Time")) then
			if widget.tick then return end
			elapsed,frames=0,0
			sample()
			widget.tick=game:GetService("RunService").PreRender:Connect(function(dt)
				elapsed+=dt
				frames+=1
				if elapsed<(config.Interval or .75) then return end
				metrics.FPS=tostring(math.round(frames/elapsed))
				elapsed,frames=0,0
				sample()
			end)
		elseif widget.tick then
			widget.tick:Disconnect()
			widget.tick=nil
		end
	end
	widget.draw=draw
	local visibilityTween
	widget.renderVisibility=function(visible)
		sync(visible)
		local t=duration()
		if shown==visible and (t>0 or not visibilityTween) then return end
		shown=visible
		if visible and not bar.Visible then
			bar.AnchorPoint=Vector2.new(0,.23)
			bar.GroupTransparency=1
		end
		if visible then bar.Visible=true end
		bar.Interactable=visible
		local target=visible and 0 or 1
		local tween=move(bar,visible and t or t*.7,{GroupTransparency=target,AnchorPoint=Vector2.new(0,.23*target)})
		visibilityTween=tween
		if not visible then
			local function finish()
				if widget.dead or shown or visibilityTween~=tween then return end
				bar.Visible=false
				self:_placeNotices()
			end
			if tween then tween.Completed:Once(finish) else finish() end
		end
	end
	bar:GetPropertyChangedSignal("Size"):Connect(function()
		if widget.dead or self.dead then return end
		widget:_place()
	end)
	local detector=widget:_drag(bar)
	local function apply(options)
		config=options
		widget.opts=config
		widget.auto=config.AutoHide~=false
		detector.Enabled=config.Draggable~=false
		dirty=true
		self:_refreshHUD()
		return widget
	end
	function widget:Configure(patch)
		assert(not self.dead,"Watermark was destroyed")
		assert(patch.LayoutFlag==nil,"LayoutFlag is fixed at creation")
		local nextOpts=merged(config,patch)
		if patch.Position~=nil then
			self.position=patch.Position
			table.clear(self.locations)
		end
		if patch.Visible~=nil then self.visible=patch.Visible==true end
		return apply(nextOpts)
	end
	function widget:SetFields(changes)
		local patch={Fields={}}
		for id,v in pairs(changes) do
			if presets[id] and (type(v)=="boolean" or (id=="User" and type(v)=="string")) then
				patch[id]=v
			else
				patch.Fields[id]=v
			end
		end
		return self:Configure(patch)
	end
	function widget:SetField(id,value)
		return self:Configure({Fields={[id]={Text=value,Visible=true}}})
	end
	function widget:SetOrder(order) return self:Configure({Order=order}) end
	function widget:SetTitle(value) return self:Configure({Title=value}) end
	function widget:SetCompact(v) return self:Configure({Compact=v==true}) end
	function widget:SetMaxWidth(v) return self:Configure({MaxWidth=v or false}) end
	function widget:SetTheme(v) return self:Configure({Theme=v}) end
	function widget:SetMotion(v) return self:Configure({Motion=v==true}) end
	function widget:GetOptions()
		local copy=cloneOptions(config)
		copy.Visible,copy.Position=self.visible,self.position
		return copy
	end
	return apply(config)
end
Window.Watermarker=Window.Watermark
-- @endstudio

-- Bind identity stays stable across sorting, re-entry and delayed removal.
local function hotkeyState(win,bind,opts,activeOnly)
	local key=bind:Get()
	if bind.showInHotkeys==false or not bind.visible or not bind.Frame.Parent or (key=="None" and not opts.ShowUnbound) then return end
	local enabled=bind.enabled and (not bind.target or bind.target.enabled)
	local on=bind.down or (bind.mode~="Hold" and bind.target and bind.target:Get()) or (bind.windowToggle and win.frame.Visible and not win.mini)
		or (not bind.target and not bind.windowToggle and bind.flash~=nil)
	local active=enabled and on and key~="None"
	if activeOnly and not active then return end
	return key,enabled,active
end

local function hotkeyHome(_,space,size)
	return px(12,math.max(12,math.min(72,space.Y-size.Y-12)))
end

-- Draw the two silhouettes without requiring an uploaded icon sheet.
local function sunset(parent,offset,color,alpha)
	local sun=box(parent,offset==0 and "Sunset" or "SunShadow",px(0,0),px(36,36))
	sun.AnchorPoint=center
	local function part(root,name,x,y,w,h,r)
		local node=box(root,name,px(x+offset,y+offset),px(w,h),color,r)
		node.BackgroundTransparency=alpha
		return node
	end
	local horizon=box(sun,"Horizon",px(8+offset,14+offset),px(20,10))
	horizon.ClipsDescendants=true
	part(horizon,"Sun",-offset,-offset,20,20,10)
	part(sun,"Base",3,27,30,3)
	for i=-1,1 do
		local ray=part(sun,"Ray",18+i*11,8+math.abs(i)*4,3,5)
		ray.AnchorPoint,ray.Rotation=center,i*45
	end
	return sun
end

local function switchGlyph(parent)
	local pill=box(parent,"Switch",px(0,0),full)
	for _,offset in ipairs({2,0}) do
		local color=offset==0 and white or black
		local alpha=offset==0 and 0 or .35
		local rim=box(pill,"Rim",px(15+offset,18+offset),px(26,12),nil,6)
		stroke(rim,color,alpha,3)
		box(pill,"Thumb",px(31+offset,20+offset),px(9,9),color,5).BackgroundTransparency=alpha
	end
	return pill
end

-- A CanvasGroup rasterizes text before desktop DPI scaling. Fade the original
-- primitives instead, preserving native Poppins glyphs and soft text shadows.
local function fadeParts(root)
	local parts={}
	local function add(node)
		local field
		if node:IsA("TextLabel") then field="TextTransparency"
		elseif node:IsA("UIStroke") then field="Transparency"
		elseif node:IsA("Frame") then field="BackgroundTransparency" end
		if field and node[field]~=1 then
			table.insert(parts,{node=node,field=field,opacity=1-node[field]})
		end
	end
	add(root)
	for _,node in ipairs(root:GetDescendants()) do add(node) end
	local previous
	return function(alpha)
		if alpha==previous then return end
		previous=alpha
		for _,part in ipairs(parts) do part.node[part.field]=1-part.opacity*alpha end
	end
end

-- A hold shortcut follows the actual pointer lifetime, including releases outside the row.
local function bindHotkeyRow(b,resolve)
	local held,watch
	local function release()
		if watch then watch:Disconnect() watch=nil end
		local bind=held
		held=nil
		if bind then bind:Release() end
	end
	b.InputBegan:Connect(function(io)
		if io.UserInputType~=Enum.UserInputType.MouseButton1 and io.UserInputType~=Enum.UserInputType.Touch then return end
		local bind=resolve()
		if not bind or not b.Interactable or bind.mode~="Hold" or bind:Get()=="None" then return end
		release()
		if not bind:Press() or not bind.down then return end
		held=bind
		local function check()
			if io.UserInputState==Enum.UserInputState.End or io.UserInputState==Enum.UserInputState.Cancel then release() end
		end
		watch=io:GetPropertyChangedSignal("UserInputState"):Connect(check)
		check()
	end)
	b.Destroying:Connect(release)
	onActivate(b,function()
		local bind=resolve()
		if b.Interactable and bind and bind.mode~="Hold" and bind:Get()~="None" then bind:Trigger() end
	end)
end

local function zenBinds(win,opts)
	local panel=box(win.safe,"Hotkeys",px(0,0),px(100,56))
	panel.ZIndex=4
	local widget=floatAt(win,panel,opts,hotkeyHome)
	widget.keepRight=true
	-- Work in reference pixels to keep spacing and corner radii independent
	-- of Roblox's text line height. Only the inner content is scaled.
	local surface=box(panel,"Surface",px(0,0),px(1,1))
	local zoom=new("UIScale",surface,{Scale=1})
	local h,gap,radius,pad=56,12,18,20
	local iconWidth,textSize,indent=36,45,48
	local scale=1
	local face=Font.fromId(11702779409,Enum.FontWeight.Regular)
	local titleFace=Font.fromId(11702779409,Enum.FontWeight.Medium)
	local function lettering(parent,name,font,align)
		local shade=text(parent,"Shadow","",px(2,2),full,textSize,black,regular,align)
		shade.TextTransparency=.35
		local label=text(parent,name,"",px(0,0),full,textSize,white,regular,align)
		shade.FontFace,label.FontFace=font,font
		return label,shade
	end
	-- Measure outside UIScale. TextBounds changes again when a streamed font
	-- replaces its fallback, even when the name itself has stayed the same.
	local function measureLabel(font)
		local probe=text(panel,"Measure","",px(0,0),px(1,h),textSize,white)
		-- Invisible instances can retain fallback metrics on a cold start.
		probe.TextTransparency=1
		probe.MaxVisibleGraphemes=0
		probe.TextTruncate=Enum.TextTruncate.None
		probe.FontFace=font
		probe:GetPropertyChangedSignal("TextBounds"):Connect(function()
			if not widget.dead then win:_queueHUD() end
		end)
		return probe
	end
	local function widthOf(probe,value)
		if probe.Text~=value then probe.Text=value end
		-- Small tracking correction for the Roblox Poppins face.
		return math.ceil(probe.TextBounds.X*.9927)
	end
	local handle=button(surface,"Handle",px(0,0),u(1,0,0,h))
	local head=box(handle,"Header",px(0,0),full,black,radius)
	head.BackgroundTransparency=1-190/255
	local sunShadow=sunset(head,2,black,.35)
	local sun=sunset(head,0,white,0)
	local caption=box(head,"Caption",px(0,0),u(1,-2*pad-indent,1,0))
	local title,shadow=lettering(caption,"Title",titleFace)
	title.Text=opts.Title or "Hotkeys"
	widget.caption=title
	local titleMeasure=measureLabel(titleFace)
	local fadeHead=fadeParts(head)
	local list=scroll(surface,"Bindings")
	list.ScrollBarThickness=2
	list.ScrollBarImageColor3=white
	local function rowLimit(value)
		if value==nil then return math.huge end
		assert(type(value)=="number" and value>=1,"Expected a positive row count")
		return math.floor(value)
	end
	local maxRows=rowLimit(opts.MaxRows)
	local activeOnly=opts.OnlyActive
	if activeOnly==nil then activeOnly=not opts.ShowUnbound end
	local requestedScale,showKeys=opts.Scale,opts.ShowKeys==true
	local rows,ordered={},{}
	local right
	local function makeRow(bind,index)
		local b=button(list,"Key"..index,px(0,0),px(1,h))
		local group=box(b,"Content",px(0,0),full)
		local tile=box(group,"Keycap",px(0,0),px(h,h),black,radius)
		local pill=switchGlyph(tile)
		local slot=box(tile,"Key",px(9,0),u(1,-20,1,0))
		local key,shade=lettering(slot,"Value",face,Enum.TextXAlignment.Center)
		for _,v in ipairs({key,shade}) do
			v.TextScaled=true
			new("UITextSizeConstraint",v,{MinTextSize=3,MaxTextSize=textSize})
		end
		local name=box(group,"NameBox",px(0,0),full,black,radius)
		tile.BackgroundTransparency,name.BackgroundTransparency=1-90/255,1-90/255
		local inset=box(name,"Inset",px(pad,-3),u(1,-pad-gap,1,0))
		local label,labelShadow=lettering(inset,"Title",face)
		local row={index=index,node=b,measure=measureLabel(face),fade=fadeParts(group),name=name,tile=tile,pill=pill,slot=slot,
			label=label,labelShadow=labelShadow,key=key,shade=shade,alpha=0,dx=80}
		bindHotkeyRow(b,function() return bind end)
		rows[bind]=row
		return row
	end
	-- Keep short values square. Long key names get a single line and only
	-- expand their own tile, leaving space for the action name.
	local function fitKey(row,value,cap)
		if row.value~=value then
			row.value=value
			row.key.Text,row.shade.Text=value,UI.Escape(plain(value))
		end
		local width=h
		local readable=plain(value)
		local compact=(utf8.len(readable) or #readable)<=1 or readable:match("^%d%d?%d?$")~=nil
		local size=textSize
		if not compact then
			if not row.keyMeasure then row.keyMeasure=measureLabel(face) end
			local natural=math.max(1,widthOf(row.keyMeasure,value))
			width=math.clamp(math.ceil(natural*.72)+24,h,math.max(h,math.min(152,cap-108)))
			size=math.clamp(math.floor((width-22)*textSize/natural),18,32)
		end
		row.short,row.fontSize=compact,size
		return width
	end
	local function alignKey(row)
		if not row.slot.Visible or not row.tile.Visible then return end
		local compact=row.short and row.tileWidth==h
		local size=compact and textSize or math.min(row.fontSize,32)
		if row.compact==compact and row.keySize==size then return end
		row.compact,row.keySize=compact,size
		for _,v in ipairs({row.key,row.shade}) do
			v.TextScaled=compact
			v.TextWrapped=compact
			v.TextSize=size
		end
	end
	local function align(row)
		local tile=row.tile
		local offset=tile.Visible and row.tileWidth+gap or 0
		local edge=right and 1 or 0
		tile.Size=px(row.tileWidth,h)
		tile.Position=u(edge,-edge*row.tileWidth,0,0)
		row.name.Position=u(edge,right and (-row.width) or offset,0,0)
		row.name.Size=px(row.width-offset,h)
		row.node.AnchorPoint=Vector2.new(edge,0)
		row.node.Position=u(edge,right and row.dx or -row.dx,0,row.y)
	end
	widget.onDisplay=function()
		local space=win.safe.AbsoluteSize
		local drag=widget.locations[orientation(space)]
		local side=panel.Position.X.Offset+panel.Size.X.Offset/2>space.X/2
		if drag and not widget.dragging then side=drag.X.Scale==1 end
		if right==side then return end
		right=side
		list.VerticalScrollBarPosition=right and Enum.VerticalScrollBarPosition.Left or Enum.VerticalScrollBarPosition.Right
		local centerX=pad+iconWidth/2
		sun.Position=u(right and 1 or 0,right and -centerX or centerX,.5,-4)
		sunShadow.Position=sun.Position
		caption.Position=px(right and pad+1 or pad+indent-1,0)
		local a=right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
		title.TextXAlignment,shadow.TextXAlignment=a,a
		for _,row in pairs(rows) do align(row) end
	end
	-- Animate only while the set of bindings or their measured sizes are changing.
	local width,targetWidth,startWidth,startTime=0,0,0,0
	local opacity,fadeFrom,fadeAt,fadeTo=0,0,0,0
	local body,scrollable=0,false
	local expanded=opts.Collapsed and 0 or 1
	local foldFrom,foldTo,foldAt=expanded,expanded,0
	local function progress(now,start,duration)
		return win.speed==0 and 1 or math.clamp((now-start)/duration,0,1)
	end
	local function step()
		local now=os.clock()
		local w=progress(now,startTime,.2)
		width=startWidth+(targetWidth-startWidth)*math.sin(w*math.pi/2)
		local moving=w<1
		for bind,row in pairs(rows) do
			local t=progress(now,row.start,.2)
			local y=progress(now,row.shift,.15)
			local ease=1-(1-t)^3
			row.y=row.fromY+(row.toY-row.fromY)*math.sin(y*math.pi/2)
			if row.removing then
				row.alpha=row.fromAlpha*(1-ease)
				row.dx=row.fromX+(160-row.fromX)*t^3
			else
				row.alpha=row.fromAlpha+(1-row.fromAlpha)*ease
				row.dx=row.fromX*(1-ease)
			end
			if row.removing and t==1 then
				rows[bind]=nil
				row.measure:Destroy()
				if row.keyMeasure then row.keyMeasure:Destroy() end
				row.node:Destroy()
			else
				row.node.Position=u(right and 1 or 0,right and row.dx or -row.dx,0,row.y)
				row.fade(row.alpha)
				moving=moving or t<1 or y<1
			end
		end
		local visible=next(rows) and 1 or 0
		if fadeTo~=visible then fadeFrom,fadeAt,fadeTo=opacity,now,visible end
		local f=progress(now,fadeAt,.2)
		opacity=fadeFrom+(visible-fadeFrom)*(visible==1 and 1-(1-f)^3 or f^3)
		fadeHead(opacity)
		widget.empty=visible==0 and f==1
		local slide=progress(now,foldAt,.18)
		expanded=foldFrom+(foldTo-foldFrom)*(1-(1-slide)^3)
		moving=moving or slide<1
		local shown=math.round(body*expanded)
		list.Visible=expanded>0 and visible==1
		list.ClipsDescendants=scrollable or slide<1
		list.Size=u(1,0,0,math.max(0,shown-gap))
		local height=h+shown
		surface.Size=px(math.round(width),height)
		panel.Size=px(math.round(width*scale),math.round(height*scale))
		widget:_place()
		if not moving and f==1 then
			if widget.tick then widget.tick:Disconnect() widget.tick=nil end
		elseif not widget.tick then
			widget.tick=game:GetService("RunService").PreRender:Connect(step)
		end
	end
	local function transition(row,now,removing)
		row.removing,row.start=removing,now
		row.fromAlpha,row.fromX=row.alpha,row.dx
	end
	widget.draw=function()
		local now=os.clock()
		local space=win.safe.AbsoluteSize
		-- CanvasPosition is in screen pixels. Keep the first visible binding
		-- at its existing offset when a row above it enters or leaves.
		local pitch=h+gap
		local top=list.CanvasPosition.Y/scale
		local anchor=top>0 and ordered[math.floor(top/pitch)+1] or nil
		local available=math.max(1,math.min(space.X-16,opts.Width or math.huge))
		-- Fit a title, one full row and enough space for a readable label.
		local compact=UserInputService.TouchEnabled or space.X<600 or space.Y<420
		local baseline=opts.Compact==false and 1 or (compact and .44 or .56)
		scale=math.min(math.clamp(requestedScale or baseline,.3,3),math.max(.3,(space.X-16)/384),
			math.max(.3,(space.Y-8)/(2*h+gap)),math.max(.3,available/200))
		zoom.Scale=scale
		local cap=math.max(120,math.floor(available/scale))
		if titleMeasure.Text~=title.Text then shadow.Text=UI.Escape(plain(title.Text)) end
		local widest=math.min(cap,2*pad+indent+widthOf(titleMeasure,title.Text))
		local keyColumn=h
		table.clear(ordered)
		for index,bind in ipairs(win.bindings) do
			local key,enabled,active=hotkeyState(win,bind,opts,activeOnly)
			local row=rows[bind]
			if not key or (activeOnly and bind.windowToggle and not bind.showInHotkeys) then
				if row and not row.removing then
					row.node.Interactable=false
					transition(row,now,true)
				end
				continue
			end
			row=row or makeRow(bind,index)
			if row.removing or not row.start then transition(row,now,false) end
			local name=bind.hotkeyLabel or bind.Frame.Label.Text
			if row.text~=name then
				row.text=name
				row.label.Text,row.labelShadow.Text=name,UI.Escape(plain(name))
			end
			row.nameWidth=widthOf(row.measure,name)
			local toggle=bind.target~=nil or bind.windowToggle
			local showKey=bind.hotkeyValue~=nil or showKeys or not toggle
			row.node.Interactable=enabled and key~="None"
			row.tile.Visible=row.node.Interactable and (active or showKey)
			row.pill.Visible,row.slot.Visible=not showKey,showKey
			row.tileWidth=h
			row.keyName=showKey and bind.hotkeyValue==nil
			if showKey and row.tile.Visible then
				local value=bind.hotkeyValue
				if type(value)=="table" then value=value:Get() end
				value=value~=nil and tostring(value):gsub("[\r\n]+"," ") or keyName(key)
				row.tileWidth=fitKey(row,value,cap)
				if row.keyName then keyColumn=math.max(keyColumn,row.tileWidth) end
			end
			table.insert(ordered,row)
		end
		table.sort(ordered,function(a,b)
			if a.nameWidth==b.nameWidth then return a.index<b.index end
			return a.nameWidth>b.nameWidth
		end)
		local reserve=UserInputService.TouchEnabled and 148 or 8
		local limit=math.min(maxRows,opts.MaxRows==nil and not widget.rowsSet and (compact and 3 or 5) or math.huge,math.max(1,math.floor(((space.Y-reserve)/scale-h)/(h+gap))))
		local count=#ordered
		local index=anchor and table.find(ordered,anchor)
		local delta=index and (index-1)*pitch-anchor.toY or 0
		local nextTop=math.clamp(top+delta,0,math.max(0,count-limit)*pitch)
		local gutter=count>limit and 8 or 0
		for i,row in ipairs(ordered) do
			-- Align key names without stretching numeric badges or switches.
			if row.keyName then row.tileWidth=keyColumn end
			alignKey(row)
			local extra=row.tile.Visible and row.tileWidth+gap or 0
			row.width=math.min(cap-gutter,row.nameWidth+2*pad+extra)
			row.node.Size=px(row.width,h)
			widest=math.max(widest,row.width+gutter)
			local y=(i-1)*pitch
			if row.y and nextTop~=top then
				row.y+=nextTop-top
				row.fromY,row.shift=row.y,now
			end
			if row.toY~=y then
				row.y=row.y or y
				row.fromY,row.toY,row.shift=row.y,y,now
			end
			align(row)
		end
		list.Position=px(0,h+gap)
		scrollable=count>limit
		list.ScrollingEnabled=scrollable
		list.Interactable=not widget.collapsed
		body=math.min(count,limit)*(h+gap)
		list.CanvasSize=px(0,math.max(0,count*(h+gap)-gap))
		if widest~=targetWidth then
			startWidth,targetWidth,startTime=width==0 and widest or width,widest,now
		end
		step()
		local offset=math.round(nextTop*scale)
		if list.CanvasPosition.Y~=offset then list.CanvasPosition=Vector2.new(0,offset) end
	end
	function widget:SetMaxRows(value)
		maxRows=rowLimit(value)
		widget.rowsSet=true
		win:_refreshHUD()
		return self
	end
	function widget:SetScale(value)
		requestedScale=math.clamp(value,.3,3)
		win:_refreshHUD()
		return self
	end
	function widget:SetOnlyActive(value)
		activeOnly=value==true
		win:_refreshHUD()
		return self
	end
	function widget:SetShowKeys(value)
		showKeys=value==true
		win:_refreshHUD()
		return self
	end
	function widget:SetCollapsed(value)
		self.collapsed=value==true
		local target=self.collapsed and 0 or 1
		if target~=foldTo then foldFrom,foldTo,foldAt=expanded,target,os.clock() end
		win:_refreshHUD()
		return self
	end
	widget.collapsed=opts.Collapsed==true
	widget:_drag(handle,function() widget:SetCollapsed(not widget.collapsed) end)
	return widget
end

local function glassBinds(self,opts)
	opts=table.clone(opts)
	local widget=hudCard(self,"Hotkeys",opts,hotkeyHome)
	local panel=widget.Frame
	local handle=box(panel,"Handle",px(0,0),u(1,-39,0,42))
	local _,tint=icon(handle,"key",px(22,21),18,widget.muted)
	widget.caption=text(handle,"Title",opts.Title or "快捷键",px(41,0),u(1,-81,1,0),16,widget.ink,bold)
	local count=text(handle,"Count","",u(1,-34,.5,-11),px(30,22),14,widget.ink,bold,Enum.TextXAlignment.Center)
	count.BackgroundTransparency=0
	corner(count,8)
	local fold=button(panel,"Fold",u(1,-39,0,0),px(39,42))
	local arrow=icon(fold,"down",pct(.5,.5),15,widget.muted)
	local list=scroll(panel,"Bindings")
	list.Position=px(7,42)
	list.ScrollBarThickness=2
	local empty=text(list,"Empty","暂未绑定快捷键",px(7,0),u(1,-14,0,35),14,widget.muted)
	local rows={}
	local maxRows=math.clamp(math.floor(opts.MaxRows or (opts.Compact==false and 6 or 4)),1,20)
	if opts.ShowMode==nil then opts.ShowMode=opts.Compact==false end
	local pitch=opts.ShowMode==false and 34 or 48
	local divider=box(panel,"Divider",px(13,41),u(1,-26,0,1),widget.muted)
	divider.BackgroundTransparency=.82
	local function makeRow(index)
		local b=button(list,"Key"..index,px(0,(index-1)*pitch),u(1,-4,0,pitch-2),widget.base,9)
		local dot=box(b,"Status",px(13,(pitch-2)/2),px(7,7),line,7)
		dot.AnchorPoint=center
		local label=text(b,"Title","",px(25,opts.ShowMode==false and 0 or 3),u(1,-96,0,opts.ShowMode==false and 34 or 22),15,widget.ink,bold)
		local detail=text(b,"Mode","",px(25,24),u(1,-96,0,18),13,widget.muted,medium)
		detail.Visible=opts.ShowMode~=false
		local cap=text(b,"Keycap","",u(1,-7,.5,0),px(42,23),13,widget.ink,bold,Enum.TextXAlignment.Center)
		cap.AnchorPoint=Vector2.new(1,.5)
		cap.BackgroundTransparency=0
		corner(cap,7)
		local rim=stroke(cap,widget.muted,.82)
		local item={node=b,dot=dot,cap=cap,label=label,detail=detail,rim=rim}
		local function paint()
			local alpha=item.active and .43 or 1
			if item.hover and b.Interactable then alpha=.14 end
			move(b,self.speed,{BackgroundTransparency=alpha})
		end
		item.paint=paint
		b.MouseEnter:Connect(function() item.hover=true paint() end)
		b.MouseLeave:Connect(function() item.hover=false paint() end)
		bindHotkeyRow(b,function() return item.bind end)
		return item
	end
	widget.collapsed=opts.Collapsed==true
	widget.draw=function()
		local color=widget:_color()
		tint(color)
		count.BackgroundColor3=widget.base
		local n=0
		for _,bind in ipairs(self.bindings) do
			local key,enabled,active=hotkeyState(self,bind,opts,opts.OnlyActive)
			if not key then continue end
			n+=1
			local item=rows[n] or makeRow(n)
			rows[n]=item
			item.bind,item.active=bind,active
			local b=item.node
			b.Visible,b.Interactable=true,enabled and key~="None"
			local value=bind.hotkeyValue
			if type(value)=="table" then value=value:Get() end
			local short=keyName(key)
			local caption=value~=nil and tostring(value) or short
			local width=math.clamp(captionWidth(caption,13)+16,32,math.min(98,math.max(40,(opts.Width or (opts.Compact==false and 236 or 196))*.4)))
			item.cap.Size=px(width,25)
			item.cap.Text=caption
			item.rim.Enabled=not item.active
			item.label.Size=u(1,-width-40,0,opts.ShowMode==false and 34 or 22)
			item.detail.Size=u(1,-width-40,0,18)
			local mode=bind.mode=="Hold" and "按住" or (bind.mode=="Toggle" and "切换" or "单次")
			item.detail.Text=not enabled and "已禁用" or key=="None" and "未绑定" or (mode..(value~=nil and "  ·  "..short or ""))
			item.detail.TextColor3=active and color or widget.muted
			item.label.Text=bind.hotkeyLabel or bind.Frame.Label.Text
			item.label.TextTransparency=b.Interactable and 0 or .38
			move(item.cap,self.speed,{TextColor3=item.active and readable(color) or widget.ink,
				BackgroundColor3=item.active and color or widget.base})
			move(item.dot,self.speed,{BackgroundColor3=item.active and color or widget.muted,BackgroundTransparency=item.active and 0 or .64})
			item.paint()
		end
		for i=n+1,#rows do rows[i].node.Visible=false rows[i].bind=nil end
		empty.Visible=n==0
		count.Text=tostring(n)
		divider.Visible=not widget.collapsed
		local space=self.safe.AbsoluteSize
		local reserve=UserInputService.TouchEnabled and 216 or 70
		local h=math.min(math.max(1,n),maxRows,math.max(1,math.floor((space.Y-reserve)/pitch)))*pitch
		local width=math.clamp(opts.Width or (opts.Compact==false and 236 or 196),174,math.max(174,space.X-16))
		list.Visible=not widget.collapsed
		list.Size=u(1,-14,0,h)
		list.CanvasSize=px(0,math.max(1,n)*pitch)
		panel.Size=px(math.min(width,math.max(80,space.X-16)),widget.collapsed and 42 or h+49)
		move(arrow,self.speed,{Rotation=widget.collapsed and -90 or 0})
	end
	function widget:SetOnlyActive(value)
		opts.OnlyActive=value==true
		self.window:_refreshHUD()
		return self
	end
	function widget:SetShowUnbound(value)
		opts.ShowUnbound=value==true
		self.window:_refreshHUD()
		return self
	end
	function widget:SetMaxRows(value)
		maxRows=math.clamp(math.floor(value),1,20)
		self.window:_refreshHUD()
		return self
	end
	function widget:SetCollapsed(value)
		self.collapsed=value==true
		self.window:_refreshHUD()
		return self
	end
	fold.Activated:Connect(function() widget:SetCollapsed(not widget.collapsed) end)
	widget:_drag(handle)
	return widget
end

function Window:Hotkeys(opts)
	opts=opts or {}
	checkLayoutFlag(self,opts.LayoutFlag,self.hotkeys)
	if self.hotkeys then self.hotkeys:Destroy() end
	local glassStyle=opts.Style=="Glass" or (opts.Style==nil and opts.Theme=="Light")
	local widget=glassStyle and glassBinds(self,opts) or zenBinds(self,opts)
	self.hotkeys=widget
	bindLayout(widget,opts.LayoutFlag,"快捷键布局")
	self:_refreshHUD()
	return widget
end
Window.HotKeys=Window.Hotkeys

UI.Version="1.17.1"
UI.Icon=icon
return UI
