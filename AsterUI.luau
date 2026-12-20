-- Aster UI · v1.1 · Client ModuleScript
-- Place AsterUI in ReplicatedStorage. The demo is a separate LocalScript.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UI, Window, Page, Group = {}, {}, {}, {}
Window.__index, Page.__index, Group.__index = Window, Page, Group

local rgb, hex = Color3.fromRGB, Color3.fromHex
local u, px, pct = UDim2.new, UDim2.fromOffset, UDim2.fromScale
local center = Vector2.new(.5, .5)
local full = pct(1,1)
local ink, muted, subtle = hex("222C2F"),hex("4B585C"),hex("5F6D73")
local glass,line,trackColor = hex("F1F8F8"),hex("B2C0C2"),hex("D1DDDD")
local defaultAccent=hex("467B76")
local white, black = rgb(255,255,255), rgb(0,0,0)
local regular, medium, bold = Enum.Font.BuilderSans, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold

local function new(class, parent, props)
	local o = Instance.new(class)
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

local function move(o,t,props)
	if t <= 0 then t=.001 end
	TweenService:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end

local function hover(b,alpha)
	local base = b.BackgroundTransparency
	b.MouseEnter:Connect(function() move(b,.12,{BackgroundTransparency=alpha}) end)
	b.MouseLeave:Connect(function() move(b,.12,{BackgroundTransparency=base}) end)
end

-- Small line icons in local 24 by 24 coordinates. No image IDs or HTTP calls.
local paths = {
	search={{10,10,6.5},{15,15,21,21}},
	type={{4,8,4,5,20,5,20,8},{12,5,12,20},{9,20,15,20}},
	paragraph={{4,5,20,5},{4,10,15,10},{4,15,20,15},{4,20,11,20}},
	top={{3,4,21,4},{6,11,12,5,18,11},{12,6,12,20}},
	bottom={{3,20,21,20},{6,13,12,19,18,13},{12,18,12,4}},
	plus={{4,12,20,12},{12,4,12,20}},
	key={{3,5,21,5,21,19,3,19,3,5},{6,9,8,9},{11,9,13,9},{16,9,18,9},{7,14,17,14}},
	left={{15,5,8,12,15,19}}, right={{9,5,16,12,9,19}},
	info={{12,10,12,18},{12,5,1}},
	alert={{12,5,12,13},{12,18,1}},
	message={{3,4,21,4,21,17,10,17,5,21,5,17,3,17,3,4},{7,9,17,9},{7,13,14,13}},
	minus={{4,12,20,12}},
	window={{3,4,21,4,21,20,3,20,3,4},{3,9,21,9},{8,9,8,20}},
	controls={{4,4,10,20,13,14,20,12,4,4},{14,14,20,20}},
	focus={{3,8,3,3,8,3},{16,3,21,3,21,8},{21,16,21,21,16,21},{8,21,3,21,3,16},{12,12,3}},

	stack={{2,8,12,3,22,8,12,13,2,8},{2,12,12,17,22,12},{2,16,12,21,22,16}},

	sliders={{3,6,6,6},{10,6,21,6},{8,6,2.2},{3,17,14,17},{18,17,21,17},{16,17,2.2}},

	reset={{9,3,3,9,9,15},{3,9,15,9,19,11,21,15,21,19}},
	down={{5,9,12,16,19,9}},
	bookmark={{5,21,5,4,6,3,18,3,19,4,19,21,12,16,5,21}},
	check={{4,12,9.5,17,20,6}},
	close={{5,5,19,19},{5,19,19,5}},

	dots={{5,12,1},{12,12,1},{19,12,1}},

}
local function segment(p,x,y,x2,y2,weight,c)
	local d = Vector2.new(x2-x,y2-y)
	local s = box(p,"Line",px((x+x2)/2,(y+y2)/2),px(d.Magnitude+weight*.92,math.max(2,weight)),c,1)
	s.AnchorPoint,s.Rotation = center,math.deg(math.atan2(d.Y,d.X))
	return s
end

local function icon(p,id,pos,sz,c)
	local root = box(p,"Icon",pos,px(sz,sz))
	root.AnchorPoint = center
	local k = sz/24
	local parts = {}
	for _,path in ipairs(paths[id] or paths.dots) do
		if #path==3 then
			local ring = box(root,"Ring",px(k*path[1],k*path[2]),px(k*path[3]*2,k*path[3]*2),nil,50)
			ring.AnchorPoint=center
			table.insert(parts,stroke(ring,c,0,1.75*k))
		else
			for i=3,#path,2 do
				table.insert(parts,segment(root,path[i-2]*k,path[i-1]*k,path[i]*k,path[i+1]*k,2.1*k,c))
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
	if self.popupOwner then self:_dismissPopup() end
	self.accent=c
	for _,fn in ipairs(self.paints) do fn(c) end
end

function Window:SetMotion(enabled)
	self.speed=enabled and .16 or 0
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
	self:CancelListening()
	local close=self.popupCleanup
	self.popupCleanup,self.popupOwner=nil,nil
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
	for _,o in ipairs(self.shadows) do o.Visible=enabled end
end

function Window:SetMinimized(mini)
	self:_dismiss()
	self.mini=mini
	self:_layout()
end

function Window:SetVisible(visible)
	self:_dismiss()
	self.frame.Visible=visible
	self.launcher.Visible=not visible
	self.backGui.Enabled=visible
	if visible then self:SetMinimized(false) end
end

function Window:Destroy()
	self.gui:Destroy()
end

-- The queue belongs to the window, but lives outside the draggable frame.
-- Only visible entries spend their timeout. Each handle can also be closed manually.
local kinds={
	success={hex("367A65"),"check","成功"},
	info={hex("4C709B"),"info","提示"},
	warning={hex("9C6C2C"),"alert","提醒"},
	error={hex("A85756"),"close","错误"},
}

local function unmount(item)
	if item.timer then task.cancel(item.timer) item.timer=nil end
	if item.card then
		item.remaining=math.max(.1,item.remaining-(os.clock()-item.started))
		item.card:Destroy()
		item.card=nil
	end
end

function Window:ClearNotifications()
	for _,item in ipairs(self.queue) do
		item.closed=true
		unmount(item)
	end
	table.clear(self.queue)
end

-- A two-part stroke drains clockwise, leaving the text area free.
local function countdown(face,c,time)
	local outer=box(face,"Timer",pct(.5,.5),px(36,36))
	outer.AnchorPoint=center
	stroke(box(outer,"Orbit",px(1,1),px(34,34),nil,30),c,.8,1.7)
	for i=0,1 do
		local half=box(outer,"Half",px(i==0 and 18 or 0,0),px(18,36))
		half.ClipsDescendants=true
		local ring=box(half,"Ring",px(i==0 and -17 or 1,1),px(34,34),nil,30)
		local rim=stroke(ring,c,0,1.8)
		local mask=new("UIGradient",rim,{Rotation=i*180,Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.498,1),
			NumberSequenceKeypoint.new(.502,0),NumberSequenceKeypoint.new(1,0)})})
		TweenService:Create(mask,TweenInfo.new(time/2,Enum.EasingStyle.Linear,Enum.EasingDirection.In,0,false,i*time/2),
			{Rotation=(i+1)*180}):Play()
	end
end

function Window:_mount(item)
	local theme=kinds[item.kind]
	local color=theme[1]
	local card=box(self.tray,"Notice"..item.id,px(0,0),u(1,0,0,74))
	item.card=card
	card.Active=true
	card:SetAttribute("Kind",item.kind)
	for i=1,4 do
		local shadow=box(card,"Shadow",px(-i,2),u(1,i*2,1,i*2),hex("25474C"),18+i)
		shadow.BackgroundTransparency=.956+i*.007
	end
	local surface=box(card,"Surface",px(0,0),full,white,18)
	surface.BackgroundTransparency=.055
	stroke(surface,white,.12,1.2)
	new("UIGradient",surface,{Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,color:Lerp(white,.82)),
		ColorSequenceKeypoint.new(.48,color:Lerp(white,.972)),
		ColorSequenceKeypoint.new(1,white)})})
	local left=17
	if self.noticeIcons then
		local sign=box(card,"Badge",px(32,37),px(25,25),color,18)
		sign.AnchorPoint=center
		icon(sign,theme[2],pct(.5,.5),15,white)
		countdown(sign,color,item.remaining)
		left=63
	end
	local title=text(card,"Title",item.title,px(left,10),u(1,-left-36,0,23),18,ink,bold)
	local msg=text(card,"Message",item.message,px(left,33),u(1,-left-14,0,36),16,muted,regular)
	msg.TextWrapped=true
	msg.TextYAlignment=Enum.TextYAlignment.Top
	local function centerText()
		local one=msg.TextBounds.Y<=20*self.toastScale.Scale
		title.Position=px(left,one and 14 or 8)
		msg.Position=px(left,one and 39 or 31)
	end
	msg:GetPropertyChangedSignal("TextBounds"):Connect(centerText)
	centerText()
	local close=button(card,"Close",u(1,-36,0,6),px(33,33),line,17)
	close.BackgroundTransparency=1
	hover(close,.78)
	icon(close,"close",pct(.5,.5),13,subtle)
	close.Activated:Connect(function() item:Close() end)
	item.started=os.clock()
	item.timer=task.delay(item.remaining,function()
		item.timer=nil
		item:Close()
	end)
end

function Window:_placeNotices()
	if self.dead then return end
	local size=self.safe.AbsoluteSize
	local zoom=math.clamp(size.X/965,.85,1)
	if size.X<600 then zoom=.94 end
	self.toastScale.Scale=zoom
	local limit=math.clamp(math.floor((size.Y-18)/(84*zoom)),1,math.min(3,self.maxNotices))
	if size.X<600 or size.Y<420 then limit=math.min(limit,2) end
	-- Fit the toast column beside a centered panel whenever there is room.
	local gutter=((size.X-self.frame.AbsoluteSize.X)/2-24)/zoom
	local width=gutter>=224 and math.min(316,math.floor(gutter)) or math.clamp(size.X-24,140,284)
	self.tray.Size=px(width,math.min(limit,#self.queue)*84)
	self.tray.AnchorPoint=Vector2.new(1,self.bottomNotice and 1 or 0)
	self.tray.Position=u(1,-12,self.bottomNotice and 1 or 0,self.bottomNotice and -4 or 12)
	for i,item in ipairs(self.queue) do
		if i>limit then
			if not item.card then break end
			unmount(item)
		else
			local isNew=not item.card
			if isNew then self:_mount(item) end
			local y=(self.bottomNotice and (math.min(limit,#self.queue)-i) or (i-1))*84
			if isNew then item.card.Position=px(65,y+4) end
			move(item.card,self.speed,{Position=px(0,y)})
		end
	end
end

-- Notify("Saved") or Notify({Type="info",Title="Sync",Message="Ready",Duration=4}).
function Window:Notify(options)
	assert(not self.dead,"Window was destroyed")
	if type(options)=="string" then options={Message=options} end
	local kind=options.Type or "success"
	assert(kinds[kind],"Type must be success, info, warning or error")
	local win=self
	self.version+=1
	local item={id=self.version,kind=kind,title=options.Title or kinds[kind][3],
		message=options.Message or "",remaining=math.clamp(options.Duration or self.duration, .25, 120)}
	function item:Close()
		if self.closed then return end
		self.closed=true
		unmount(self)
		local at=table.find(win.queue,self)
		if at then table.remove(win.queue,at) end
		win:_placeNotices()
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

function Window:SetNotificationPosition(bottom)
	self.bottomNotice=bottom
	self:_placeNotices()
end

-- Navigation keeps a compact segmented control for a few tabs. Larger
-- sets have previous/next buttons, native touch scrolling and a page picker.
function Window:_revealCurrent()
	if self.mini or not self.current then return end
	local width=self.nav.AbsoluteWindowSize.X
	if width<1 then return end
	local slot=self.tabWidth*self.scale.Scale
	local index=self.current.index
	local first=math.clamp(index-1-math.floor((self.visibleCount-1)/2),0,
		math.max(0,#self.pages-self.visibleCount))
	local x=math.min(first*slot,math.max(0,self.nav.AbsoluteCanvasSize.X-width))
	self.nav.CanvasPosition=Vector2.new(math.round(x),0)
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
	local cols=size.X>=580 and 3 or 2
	local rows=math.ceil(count/cols)
	local w,h=math.min(494,size.X-24),math.min(78+rows*52,size.Y-24,436)
	local shield=button(self.safe,"TabPicker",px(0,0),full,ink)
	self.popup=shield
	shield.BackgroundTransparency,shield.ZIndex=1,20
	box(shield,"Shade",px(-200,-200),u(1,400,1,400),ink).BackgroundTransparency=.78
	shield.Activated:Connect(function() self:_dismiss() end)
	local sheet=box(shield,"Panel",pct(.5,.5),px(w,h),glass,20)
	sheet.AnchorPoint=center
	sheet.Active=true
	stroke(sheet,white,0,1.5)
	new("UIScale",sheet,{Scale=scale})
	text(sheet,"Title","全部标签",px(21,0),px(130,60),21,ink,bold)
	text(sheet,"Count",string.format("%02d  /  %02d",self.current.index,count),
		u(1,-160,0,0),px(92,60),16,subtle,bold,Enum.TextXAlignment.Right)
	local close=button(sheet,"Close",u(1,-51,0,13),px(34,34),white,17)
	icon(close,"close",pct(.5,.5),16,muted)
	close.Activated:Connect(function() self:_dismiss() end)
	local list=scroll(sheet,"List")
	list.Size,list.Position=u(1,-26,1,-70),px(13,58)
	list.CanvasSize=px(0,rows*52+4)
	local cell=(w-26)/cols
	for i,page in ipairs(self.pages) do
		local active=page==self.current
		local at=px((i-1)%cols*cell+4,math.floor((i-1)/cols)*52+4)
		local b=button(list,"Item"..i,at,px(cell-8,44),active and self.accent or white,12)
		stroke(b,active and self.accent or line,active and 0 or .52)
		text(b,"Index",string.format("%02d",i),px(12,0),u(0,25,1,0),14,
			active and readable(self.accent) or subtle,bold)
		text(b,"Title",page.title,px(39,0),u(1,-45,1,0),17,active and readable(self.accent) or ink,active and bold or medium)
		b.Activated:Connect(function() page:Select() end)
	end
	local row=math.floor((self.current.index-1)/cols)
	list.CanvasPosition=Vector2.new(0,math.max(0,(row*52-(h-124)/2)*scale))
end

function Window:_layoutTabs(w,pad,bar)
	if self.mini then
		self.nav.Visible,self.prevTab.Visible,self.nextTab.Visible,self.allTabs.Visible=false,false,false,false
		return
	end
	local count=math.max(1,#self.pages)
	local stacked=self.stacked
	local available=stacked and w-pad*2 or math.min(w-270,460)
	local overflow=count>math.floor(available/86)
	local total=overflow and available or (stacked and available or math.min(available,math.max(312,count*86)))
	local x=stacked and 0 or 14
	local y=stacked and 77 or bar/2
	local width=total-(overflow and 128 or 0)
	local visible=overflow and math.max(1,math.floor((width-8)/68)) or count
	local tabW=(width-8)/visible
	self.visibleCount,self.tabWidth=visible,tabW
	self.nav.Visible=not self.mini
	self.nav.Size=px(width,44)
	self.nav.Position=u(.5,x-(overflow and 24 or 0),0,y)
	self.nav.CanvasSize=px(tabW*count+8,0)
	self.nav.ScrollingEnabled=overflow
	self.prevTab.Position=u(.5,x-total/2+18,0,y)
	self.nextTab.Position=u(.5,x+total/2-66,0,y)
	self.allTabs.Position=u(.5,x+total/2-22,0,y)
	for _,b in ipairs({self.prevTab,self.nextTab,self.allTabs}) do
		b.Visible=overflow and not self.mini
	end
	self.allTabs.Count.Text=tostring(#self.pages)
	for i,page in ipairs(self.pages) do
		page.nav.Size=px(tabW,36)
		page.nav.Position=px((i-1)*tabW+4,4)
	end
	self:_revealCurrent()
end

function Window:_layout()
	local size=self.safe.AbsoluteSize
	if size.X<1 or size.Y<1 then return end
	self:_dismissPopup()
	local stacked=size.X<620
	local s=math.clamp(math.min(size.X/800,size.Y/496),.78,1.16)
	if size.Y<366 then s=math.clamp((size.Y-18)/416,.72,.81) end
	if stacked then s=math.clamp(math.min((size.X-22)/374,(size.Y-24)/756),.81,1.06) end
	local w=math.min(stacked and 410 or 740,math.floor((size.X-24)/s))
	local h=math.min(stacked and 754 or 432,math.floor((size.Y-18)/s))
	local narrow=h<430 and not stacked
	local pad=stacked and 13 or 22
	local head=stacked and 112 or (narrow and 62 or 80)
	local bar=stacked and 57 or head
	if self.mini then w=math.min(w,290) h=54 bar=54 end
	self.stacked,self.width,self.narrow=stacked,w,narrow
	self.scale.Scale=s
	self.frame.Size=px(w,h)
	self.title.Size=u(1,0,0,bar)
	self.brand.Size=u(0,116,1,0)
	self.logo.Position=u(0,36,.5,0)
	self:_layoutTabs(w,pad,bar)
	for _,layer in ipairs(self.layers) do layer:_layout() end
	self:_placeNotices()
	self.collapse.Icon.Rotation=self.mini and 90 or 0
	for _,page in ipairs(self.pages) do
		page.body.Visible=page==self.current and not self.mini
		page.body.Position=px(pad-3,head-2)
		page.body.Size=u(1,-2*pad+6,1,-head-9)
		page:_arrange(w-2*pad)
	end
	if not self.lastView or self.lastView~=size then self.offset=Vector2.zero self.lastView=size end
	self:_position(self.offset)
end

function UI.new(config)
	config=config or {}
	local parent=config.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local order=config.DisplayOrder or 40
	local self=setmetatable({pages={},layers={},flags={},flagOrder={},usedKeys={},paints={},shadows={},offset=Vector2.zero,speed=.16,version=0,
		accent=config.Accent or defaultAccent,queue={},duration=config.Duration or 3,
		maxNotices=math.clamp(math.floor(config.MaxNotifications or 3),1,3),noticeIcons=true,bottomNotice=config.BottomNotice==true},Window)
	self.gui=new("ScreenGui",parent,{Name=config.Name or "AsterUI",ResetOnSpawn=false,DisplayOrder=order,
		ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.backGui=new("ScreenGui",parent,{Name=self.gui.Name.."Backdrop",ResetOnSpawn=false,DisplayOrder=order-1,
		ScreenInsets=Enum.ScreenInsets.None,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	self.keys=new("InputContext",self.gui,{Name="AsterKeys",Enabled=true,Priority=1150,Sink=false})
	local released=game:GetService("UserInputService").InputEnded:Connect(function(io)
		if io.KeyCode.Name==self.capturedKey then self.capturedKey=nil end
	end)
	local blurred=game:GetService("UserInputService").WindowFocusReleased:Connect(function() self.capturedKey=nil end)
	self.gui.Destroying:Connect(function()
		self:CancelListening()
		released:Disconnect()
		blurred:Disconnect()
		self.dead=true
		self:_dismissPopup()
		self:ClearNotifications()
		self.backGui:Destroy()
	end)
	self.backdrop=box(self.backGui,"Mist",px(0,0),full,glass)
	self.backdrop.BackgroundTransparency=.9
	self.safe=box(self.gui,"SafeArea",px(0,0),full)
	self.frame=box(self.safe,"Window",pct(.5,.5),px(740,432),glass,23)
	local win=self.frame
	win.AnchorPoint,win.Active=center,true
	self.scale=new("UIScale",win,{Scale=1})
	self:SetGlass(config.Opacity or .78)
	stroke(win,white,.14,1.45)
	new("UIGradient",win,{Color=ColorSequence.new(white,hex("EBF3F3")),Rotation=58})
	-- The shadow frames sit behind the glass, outside its child hierarchy.
	for i=1,12 do
		local shadow=box(self.safe,"Shadow",win.Position,win.Size,hex("19363A"),23+i*1.9)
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
	local drag=box(self.title,"DragArea",px(0,0),u(1,-106,1,0))
	self.detector=new("UIDragDetector",drag,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset})
	local start,origin
	self.detector.DragStart:Connect(function(at) start,origin=at,self.offset end)
	self.detector.DragContinue:Connect(function(at) if start then self:_position(origin+at-start) end end)
	local logo,paintLogo=mark(self.title,u(0,36,.5,0),28)
	self.logo=logo
	self.brand=text(self.title,"Brand",config.Title or "Aster",px(63,0),px(110,80),25,ink,bold)
	self.nav=scroll(win,"Tabs")
	self.nav.AnchorPoint=center
	self.nav.BackgroundColor3,self.nav.BackgroundTransparency=hex("819A9D"),.83
	self.nav.ScrollingDirection=Enum.ScrollingDirection.X
	self.nav.ScrollBarThickness=0
	self.nav.ScrollBarImageTransparency=1
	corner(self.nav,15)
	local function navigationButton(name,id,width,callback)
		local b=button(win,name,px(0,0),px(width,40),white,14)
		b.BackgroundTransparency=.52
		b.AnchorPoint=center
		icon(b,id,pct(.5,.5),16,muted)
		hover(b,.08)
		b.Activated:Connect(callback)
		return b
	end
	local function step(d)
		local count=#self.pages
		if count>0 then self:SelectTab((self.current.index-1+d)%count+1) end
	end
	self.prevTab=navigationButton("PreviousTab","left",34,function() step(-1) end)
	self.nextTab=navigationButton("NextTab","right",34,function() step(1) end)
	self.allTabs=navigationButton("AllTabs","down",48,function() self:ShowTabs() end)
	self.allTabs.Icon.Position=u(1,-12,.5,0)
	text(self.allTabs,"Count","0",px(2,0),u(1,-19,1,0),16,ink,bold,Enum.TextXAlignment.Center)
	local function reveal() self:_revealCurrent() end
	self.nav:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(reveal)
	self.nav:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(reveal)
	local function windowButton(id,symbol,x,callback)
		local b=button(self.title,id,u(1,x,.5,0),px(33,33),white,20)
		b.AnchorPoint,b.BackgroundTransparency=center,.52
		icon(b,symbol,pct(.5,.5),17,muted)
		hover(b,.08)
		b.Activated:Connect(callback)
		return b
	end
	self.collapse=windowButton("Minimize","minus",-76,function() self:SetMinimized(not self.mini) end)
	windowButton("Close","close",-35,function() self:SetVisible(false) end)
	self.launcher=button(self.safe,"Launcher",u(.5,0,0,12),px(48,48),glass,17)
	self.launcher.AnchorPoint,self.launcher.Visible=Vector2.new(.5,0),false
	stroke(self.launcher,white)
	local _,paintSmall=mark(self.launcher,pct(.5,.5),27)
	self.launcher.Activated:Connect(function() self:SetVisible(true) end)
	self.tray=box(self.safe,"Notifications",px(0,0),px(316,0))
	self.toastScale=new("UIScale",self.tray,{Scale=1})
	self.tray.ZIndex=12
	win:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:_placeNotices() end)
	self:_bind(function(c) paintLogo(c) paintSmall(c) end)
	self.safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:_layout() end)
	self:_layout()
	syncShadows()
	return self
end

function Window:Tab(title)
	local page=setmetatable({window=self,title=title,items={},width=696,index=#self.pages+1},Page)
	page.body=scroll(self.frame,"Page"..(#self.pages+1))
	page.body.Visible=false
	page.nav=button(self.nav,"Tab"..(#self.pages+1),px(0,0),px(100,36),white,12)
	local b=page.nav
	local edge=stroke(b,white,.15)
	local lbl=text(b,"Label",title,px(0,0),full,18,muted,medium,Enum.TextXAlignment.Center)
	local over=false
	local function paint()
		local selected=self.current==page
		lbl.TextColor3=selected and self.accent:Lerp(ink,.25) or muted
		lbl.Font=selected and bold or medium
		edge.Enabled=selected
		move(b,self.speed,{BackgroundTransparency=selected and .04 or (over and .65 or 1)})
	end
	page.paint=paint
	b.MouseEnter:Connect(function() over=true paint() end)
	b.MouseLeave:Connect(function() over=false paint() end)
	b.Activated:Connect(function() page:Select() end)
	table.insert(self.pages,page)
	self:_bind(paint)
	self:_layout()
	if not self.current then page:Select() end
	return page
end

function Page:Select()
	local win=self.window
	win:_dismiss()
	win.current=self
	win:_revealCurrent()
	for _,page in ipairs(win.pages) do
		page.body.Visible=page==self and not win.mini
		page.paint()
	end
	if self.onSelect then self.onSelect() end
end

-- Pair adjacent groups when the width permits. The same cards stack on phones.
function Page:_arrange(width)
	self.width=width or self.width
	local gap=self.window.stacked and 12 or 16
	local y,i=3,1
	while i<=#self.items do
		local a,b=self.items[i],self.items[i+1]
		local paired=not self.window.stacked and a.group and b and b.group
		local w=paired and (self.width-gap)/2 or self.width
		local h=paired and math.max(a.height,b.height) or a.height
		local align=paired and math.abs(a.height-b.height)<=24
		a.frame.Position,a.frame.Size=px(3,y),px(w,align and h or a.height)
		if paired then
			b.frame.Position,b.frame.Size=px(w+gap+3,y),px(w,align and h or b.height)
			i+=1
		end
		y+=h+gap
		i+=1
	end
	self.body.CanvasSize=px(0,y-gap+5)
end

function Page:Custom(height)
	local area=box(self.body,"Section"..(#self.items+1),px(0,0),full)
	local item={frame=area,height=height}
	table.insert(self.items,item)
	self:_arrange()
	return area,item
end

function Page:Group(title,symbol,opts)
	local area,item=self:Custom(66)
	item.group=true
	area.BackgroundColor3,area.BackgroundTransparency=white,.23
	corner(area,17)
	stroke(area,white,.12,1.2)
	local _,tint=icon(area,symbol or "window",px(31,32),21,muted)
	text(area,"Heading",title,px(52,0),u(1,-66,0,64),21,ink,bold)
	self.window:_bind(tint)
	self:_arrange()
	local g=setmetatable({page=self,window=self.window,item=item,frame=area,count=0,rows={}},Group)
	if opts and opts.Collapsible then
		local hit=button(area,"Fold",px(0,0),u(1,0,0,59))
		g.caret=icon(hit,"down",u(1,-29,.5,0),16,muted)
		hit.Activated:Connect(function() g:Collapse(not g.collapsed) end)
		g:Collapse(opts.Collapsed==true)
	end
	return g
end

function Group:_flow()
	local y=60
	for _,r in ipairs(self.rows) do
		r.Visible=not self.collapsed and not r:GetAttribute("Hidden")
		if r.Visible then r.Position=px(0,y) y+=r.Size.Y.Offset end
	end
	self.item.height=y+6
	self.page:_arrange()
end

function Group:Collapse(value)
	self.collapsed=value
	local focused=game:GetService("UserInputService"):GetFocusedTextBox()
	if value and focused and focused:IsDescendantOf(self.frame) then focused:ReleaseFocus() end
	if value and self.window.popupOwner and self.window.popupOwner.Frame.Parent==self.frame then
		self.window:_dismissPopup()
	end
	if self.caret then self.caret.Rotation=value and -90 or 0 end
	self:_flow()
end

function Group:_row(opts,height)
	local y=self.item.height-6
	local h=height or 62
	self.item.height+=h
	self.count+=1
	local r=box(self.frame,opts.Id or ("Row"..self.count),px(0,y),u(1,0,0,h))
	box(r,"Divider",px(20,0),u(1,-40,0,1),line).BackgroundTransparency=.59
	local label=text(r,"Label",opts.Label,px(20,0),u(.5,-20,1,0),18,muted,medium)
	table.insert(self.rows,r)
	self:_flow()
	return r,label
end

function Group:Value(opts)
	local row=self:_row(opts)
	return text(row,"Value",opts.Text or "",pct(.45,0),u(.55,-20,1,0),17,ink,bold,Enum.TextXAlignment.Right)
end

-- Shared state and lifecycle for all value controls.
local HttpService=game:GetService("HttpService")
local UserInputService=game:GetService("UserInputService")
local danger=hex("A34D50")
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
		local bg=focused and white or (hot and hex("F9FCFC") or hex("EEF4F4"))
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
			local height=math.max(math.ceil(viewport/scale),lines(value)+3)
			o.Size=u(1,-5,0,height)
			parent.CanvasSize=px(0,height)
			if not o:IsFocused() or o.CursorPosition<1 then return end
			-- CursorPosition is a byte offset, even for a composed character.
			local bottom=(lines(value:sub(1,o.CursorPosition-1))+2)*scale
			local y=math.max(0,math.min(bottom-20*scale,math.max(bottom-viewport,parent.CanvasPosition.Y)))
			parent.CanvasPosition=Vector2.new(0,y)
		end
		parent:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(follow)
		o:GetPropertyChangedSignal("Text"):Connect(follow)
		o:GetPropertyChangedSignal("CursorPosition"):Connect(follow)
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
		local disk=box(clear,"Disk",pct(.46,.5),px(17,17),hex("C9D7D9"),10)
		disk.AnchorPoint=center
		icon(disk,"close",pct(.5,.5),11,muted)
		clear.MouseEnter:Connect(function() move(disk,.1,{BackgroundColor3=line}) end)
		clear.MouseLeave:Connect(function() move(disk,.1,{BackgroundColor3=hex("C9D7D9")}) end)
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

local function paintButton(b,variant,c)
	local filled=variant=="Primary" or variant=="Danger"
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
	b.MouseEnter:Connect(function() move(wash,.1,{BackgroundTransparency=.94}) end)
	b.MouseLeave:Connect(function() move(wash,.1,{BackgroundTransparency=1}) end)
	b.Activated:Connect(function() if b.Interactable and cb then cb() end end)
	return b
end

local function attach(group,row,opts)
	local c={Frame=row,enabled=true,visible=true}
	local veil=box(row,"Disabled",px(1,1),u(1,-2,1,-2),white,12)
	veil.ZIndex,veil.BackgroundTransparency,veil.Visible=7,.5,false
	function c:SetEnabled(value)
		self.enabled=value==true
		if not self.enabled and self._deactivate then self:_deactivate() end
		veil.Visible=not self.enabled
		row.Interactable=self.enabled
		for _,v in ipairs(row:GetDescendants()) do
			if v:IsA("UIDragDetector") then v.Enabled=self.enabled end
		end
		return self
	end
	function c:SetVisible(value)
		self.visible=value==true
		if not self.visible and self._deactivate then self:_deactivate() end
		row:SetAttribute("Hidden",not self.visible)
		group:_flow()
		return self
	end
	function c:SetLabel(value)
		row.Label.Text=value
		return self
	end
	if opts.Disabled then c:SetEnabled(false) end
	if opts.Visible==false then c:SetVisible(false) end
	return c
end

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

function Window:ExportConfig()
	local t={}
	for flag,c in pairs(self.flags) do
		local v=c:Get()
		if typeof(v)=="Color3" then v="#"..v:ToHex() end
		t[flag]=v
	end
	return HttpService:JSONEncode(t)
end

local function applyValues(win,changes,silent)
	-- Check the final map, allowing a swap such as K <-> J.
	local occupied=table.clone(win.usedKeys)
	for _,pair in ipairs(changes) do
		local c=pair[1]
		if c.shortcut then occupied[c:Get()]=nil end
	end
	for _,pair in ipairs(changes) do
		local c,v=pair[1],pair[2]
		if c.shortcut and v~="None" then
			if occupied[v] then return false,"Duplicate shortcut: "..v end
			occupied[v]=c.shortcut
		end
	end
	win:CancelListening()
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

function Window:ImportConfig(source,silent)
	-- Validate the complete payload before applying any values.
	local ok,changes=pcall(function()
		local t=HttpService:JSONDecode(source)
		assert(type(t)=="table" and source:match("^%s*{"),"Expected a JSON object")
		local staged={}
		for _,flag in ipairs(self.flagOrder) do
			local v,c=t[flag],self.flags[flag]
			if v~=nil then
				if typeof(c.default)=="Color3" then
					assert(type(v)=="string" and v:match("^#%x%x%x%x%x%x$"),"Expected #RRGGBB")
					v=hex(v:sub(2))
				end
				table.insert(staged,{c,c:_normalize(v)})
			end
		end
		assert(#staged>0,"No matching settings")
		return staged
	end)
	if not ok then return false,tostring(changes) end
	return applyValues(self,changes,silent)
end

function Window:ResetConfig(silent)
	local values={}
	for _,k in ipairs(self.flagOrder) do
		local c=self.flags[k]
		table.insert(values,{c,c.default})
	end
	return applyValues(self,values,silent)
end

-- Capture is transient. Only InputActions handle assigned shortcuts.
local allowedKeys={}
for _,k in ipairs(Enum.KeyCode:GetEnumItems()) do
	local n=k.Name
	if k.Value>0 and k.Value<1000 and n~="Escape" and n~="Backspace" and n~="Delete"
		and n~="Left" and n~="Right" and n~="Unknown" and not n:match("^World") then
		allowedKeys[n]=k
	end
end

function Window:CancelListening()
	local capture=self.listening
	if not capture then return end
	self.listening=nil
	for _,signal in ipairs(capture.signals) do signal:Disconnect() end
	if capture.button.Parent then capture.paint() end
end

function Window:Toggle()
	self:SetVisible(not self.frame.Visible or self.mini==true)
end

function Group:Keybind(opts)
	local row=self:_row(opts)
	local win=self.window
	local owningPage=self.page
	local b=action(row,"Bind","None",u(1,-19,.5,0),u(.44,0,0,37),"Secondary",win.accent)
	b.AnchorPoint=Vector2.new(1,.5)
	local input=new("InputAction",win.keys,{Name="Shortcut",Type=Enum.InputActionType.Bool,Enabled=false})
	local binding=new("InputBinding",input,{Name="Key"})
	local c
	local function normalize(name)
		if name=="None" then return name end
		assert(allowedKeys[name],"Unsupported key "..tostring(name))
		return name
	end
	local function paint()
		local active=win.listening and win.listening.button==b
		paintButton(b,active and "Primary" or "Secondary",win.accent)
		b.Caption.Text=active and "请按键…" or c:Get()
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
		b.Caption.Text=name
	end
	opts.Default=opts.Default or "None"
	if typeof(opts.Default)=="EnumItem" then opts.Default=opts.Default.Name end
	c=control(self,row,opts,assign,normalize)
	c.shortcut=input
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
		return set(self,value,silent)
	end
	function c:Clear() self:Set("None") end
	function c:Cancel()
		if win.listening and win.listening.button==b then win:CancelListening() end
	end
	function c:Listen()
		if not self.enabled or not row.Visible or not owningPage.body.Visible or not win.frame.Visible or win.mini or win.popup or #win.layers>0 then return end
		if win.listening and win.listening.button==b then self:Cancel() return end
		win:CancelListening()
		local state={button=b,signals={},paint=paint}
		win.listening=state
		paint()
		local function cancel()
			if win.listening==state then win:CancelListening() end
		end
		local function listen(signal,fn) table.insert(state.signals,signal:Connect(fn)) end
		listen(UserInputService.TextBoxFocused,cancel)
		listen(UserInputService.WindowFocusReleased,cancel)
		listen(game:GetService("GuiService").MenuOpened,cancel)
		listen(UserInputService.InputBegan,function(io,processed)
			if win.listening~=state or io.UserInputType~=Enum.UserInputType.Keyboard then return end
			local name=io.KeyCode.Name
			if name=="Escape" then cancel() return end
			if processed or UserInputService:GetFocusedTextBox() then return end
			if name=="Backspace" or name=="Delete" then cancel() c:Clear() return end
			if not allowedKeys[name] then return end
			if win.usedKeys[name] and win.usedKeys[name]~=input then
				b.Caption.Text="按键已占用"
				return
			end
			-- Suppress the capture press until its release, including a held key.
			win.capturedKey=name
			cancel()
			c:Set(name)
		end)
	end
	b.Activated:Connect(function() c:Listen() end)
	row:GetPropertyChangedSignal("Visible"):Connect(function() if not row.Visible then c:Cancel() end end)
	row:GetPropertyChangedSignal("Interactable"):Connect(function() if not row.Interactable then c:Cancel() end end)
	input.Pressed:Connect(function()
		if win.dead or not c.enabled or win.listening or win.capturedKey==c:Get() or win.popup or #win.layers>0
			or UserInputService:GetFocusedTextBox() or game:GetService("GuiService").MenuIsOpen then return end
		if opts.WindowToggle then win:Toggle() end
		if opts.Target and opts.Target.enabled then opts.Target:Set(not opts.Target:Get()) end
		if opts.Activated then opts.Activated(c:Get()) end
	end)
	return c
end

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
	if top then top.root.Visible=true else win.frame.Interactable=true end
	for _,old in ipairs(closed) do
		if old.onClose then old.onClose(reason or "cancel") end
	end
end

function Window:_sheet(title,symbol,w,h,options)
	options=options or {}
	self:_dismissPopup()
	local top=self.layers[#self.layers]
	if top then top.root.Visible=false else self.frame.Interactable=false end
	local root=box(self.safe,"Modal"..(#self.layers+1),px(0,0),full)
	root.ZIndex=32
	local shade=button(root,"Backdrop",px(-160,-160),u(1,320,1,320),ink)
	shade.BackgroundTransparency=.74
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
	if self.speed>0 then panel.Position=u(.5,0,.5,10) move(panel,self.speed,{Position=pct(.5,.5)}) end
	return layer
end

function Layer:Buttons(list)
	local n=#list
	assert(n>0 and n<=3,"Use 1 to 3 dialog buttons")
	local bar=box(self.panel,"Actions",u(0,18,1,-60),u(1,-36,0,42))
	for i,item in ipairs(list) do
		local function click()
			if self.closed or self.busy then return end
			self.busy=true
			local ok,keep=pcall(function() if item.Activated then return item.Activated(self) end end)
			self.busy=false
			if not ok then warn(keep) return end
			if keep~=false and not self.closed then self:Close(item.Id or "submit") end
		end
		action(bar,item.Id or ("Action"..i),item.Label,u((i-1)/n,8*(i-1)/n,0,0),
			u(1/n,-8*(n-1)/n,1,0),item.Variant or (i==n and "Primary" or "Secondary"),self.win.accent,click)
	end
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
	local row=self:_row({Label="",Id=opts.Id},64)
	local win=self.window
	local c=attach(self,row,opts)
	local side=opts.Secondary
	local gap=opts.Items and 51 or (side and (side.Width or 108)+8 or 0)
	local function run()
		if c.loading or not c.enabled then return end
		if opts.Activated then opts.Activated(c)
		elseif opts.Items then win:Menu({Title=opts.Label,Items=opts.Items}) end
	end
	local main=action(row,"Main",opts.Label,px(18,12),u(1,-36-gap,0,40),opts.Variant or "Primary",win.accent,run)
	local function refresh(color) paintButton(main,opts.Variant or "Primary",color) end
	win:_bind(refresh)
	if opts.Items then
		local arrow=button(row,"More",u(1,-61,0,12),px(43,40),white,10)
		icon(arrow,"down",pct(.5,.5),16,muted)
		stroke(arrow,line,.25)
		arrow.Activated:Connect(function()
			if c.enabled and not c.loading then win:Menu({Title=opts.MenuTitle or opts.Label,Items=opts.Items}) end
		end)
	elseif side then
		local second=action(row,"Secondary",side.Label,u(1,-gap-10,0,12),px(gap-8,40),
			side.Variant or "Secondary",win.accent,function()
				if c.enabled and not c.loading and side.Activated then side.Activated(c) end
			end)
		win:_bind(function(color) paintButton(second,side.Variant or "Secondary",color) end)
	end
	function c:SetLabel(value) opts.Label=value main.Caption.Text=value return self end
	function c:SetLoading(value,caption)
		self.loading=value
		row.Interactable=self.enabled and not value
		main.Caption.Text=value and (caption or "处理中…") or opts.Label
		return self
	end
	return c
end

function Group:Submenu(opts)
	local o=table.clone(opts)
	o.Variant=o.Variant or "Secondary"
	return self:Button(o)
end

function Group:Checkbox(opts)
	local row,label=self:_row(opts,52)
	local b=button(row,"Checkbox",px(0,0),full)
	label.Size=u(1,-77,1,0)
	local markBox=box(b,"Box",u(1,-40,.5,-11),px(22,22),white,6)
	local rim=stroke(markBox,line)
	local tick,tintTick=icon(markBox,"check",pct(.5,.5),16,white)
	opts.Default=opts.Default==true
	local function paint(on)
		markBox.BackgroundColor3=on and self.window.accent or white
		rim.Color=on and self.window.accent or line
		tintTick(readable(self.window.accent))
		tick.Visible=on
	end
	local c=control(self,row,opts,paint)
	self.window:_bind(function() paint(c:Get()) end)
	b.Activated:Connect(function() c:Set(not c:Get()) end)
	return c
end

function Group:Stepper(opts)
	local row=self:_row(opts)
	local lo,hi,step=opts.Min or 0,opts.Max or 100,opts.Step or 1
	assert(hi>=lo and step>0,"Invalid range")
	opts.Default=opts.Default or lo
	local value=field(row,"Value",u(1,-130,.5,-18),px(71,36),"",nil,self.window,{Compact=true})
	value.TextXAlignment=Enum.TextXAlignment.Center
	local c=control(self,row,opts,function(n) value.Text=string.format("%.5g",n) end,
		function(n) return math.clamp(lo+math.round((n-lo)/step)*step,lo,hi) end)
	for i,delta in ipairs({-1,1}) do
		local name=delta==-1 and "Minus" or "Plus"
		local b=button(row,name,u(1,i==1 and -173 or -52,.5,-18),px(35,36),white,10)
		stroke(b,line,.35)
		icon(b,delta==-1 and "minus" or "plus",pct(.5,.5),15,muted)
		b.Activated:Connect(function() c:Set(c:Get()+delta*step) end)
	end
	value.FocusLost:Connect(function()
		local n=tonumber(value.Text)
		c:Set(n and math.abs(n)<math.huge and n or c:Get())
	end)
	return c
end

function Group:Progress(opts)
	local row,title=self:_row(opts,73)
	title.Size=u(1,-105,0,45)
	local value=text(row,"Value","",u(1,-83,0,0),px(63,45),16,ink,bold,Enum.TextXAlignment.Right)
	local track=box(row,"Track",px(20,49),u(1,-40,0,7),trackColor,5)
	local fill=box(track,"Fill",px(0,0),full,self.window.accent,5)
	self.window:_bind(function(c) fill.BackgroundColor3=c end)
	opts.Default=opts.Default or 0
	return control(self,row,opts,function(n,initial)
		value.Text=tostring(math.round(n)).."%"
		move(fill,initial and 0 or self.window.speed,{Size=pct(n/100,1)})
	end,function(v) return math.clamp(v,0,100) end)
end

function Group:Paragraph(opts)
	local row,label=self:_row(opts,opts.Height or 85)
	label.Size=u(1,-38,0,35)
	label.TextColor3,label.Font=ink,bold
	local message=wrap(row,"Message",opts.Text or "",px(20,33),u(1,-40,1,-39),16,muted)
	message.TextYAlignment=Enum.TextYAlignment.Top
	local c=attach(self,row,opts)
	function c:Set(value) message.Text=value return self end
	function c:Get() return message.Text end
	return c
end

function Group:Divider(label)
	local row,t=self:_row({Label=label or ""},label and 40 or 12)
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
	local buttons={}
	for i,name in ipairs(opts.Options) do
		local b=button(area,"Choice"..i,radio and px(0,(i-1)*38) or u((i-1)/count,3,0,3),
			radio and u(1,0,0,38) or u(1/count,-6,1,-6),white,9)
		if radio then
			local dot=box(b,"Radio",px(5,11),px(17,17),nil,10)
			stroke(dot,line,0,1.5)
			box(dot,"Selected",px(3,3),px(11,11),group.window.accent,8)
		end
		text(b,"Title",name,px(radio and 34 or 0,0),u(1,radio and -38 or 0,1,0),17,ink,medium,
			radio and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center)
		buttons[i]=b
	end
	local function paint(value)
		for i,b in ipairs(buttons) do
			local chosen=opts.Options[i]==value
			local c=group.window.accent
			b.BackgroundTransparency=chosen and not radio and 0 or 1
			b.Title.TextColor3=chosen and c:Lerp(ink,.22) or muted
			b.Title.Font=chosen and bold or medium
			if radio then
				b.Radio.Selected.BackgroundColor3=c
				b.Radio.Selected.Visible=chosen
				b.Radio.UIStroke.Color=chosen and c or line
			end
		end
	end
	opts.Default=opts.Default or opts.Options[1]
	local c=control(group,row,opts,paint,function(v) assert(table.find(opts.Options,v),"Unknown option") return v end)
	group.window:_bind(function() paint(c:Get()) end)
	for i,b in ipairs(buttons) do b.Activated:Connect(function() c:Set(opts.Options[i]) end) end
	return c
end

function Group:Radio(opts) return optionButtons(self,opts,true) end
function Group:Segmented(opts) return optionButtons(self,opts,false) end

-- Pickers use the safe area so a clipped/scrolled page cannot crop the menu.
local function checkedOptions(list)
	assert(type(list)=="table" and #list>0,"Options required")
	local seen={}
	for _,name in ipairs(list) do
		assert(type(name)=="string" and not seen[name],"Options must be unique strings")
		seen[name]=true
	end
	return table.clone(list)
end

local function picker(group,opts,multi)
	opts=table.clone(opts)
	opts.Options=checkedOptions(opts.Options)
	local win=group.window
	local row,label=group:_row(opts,opts.Height or 62)
	label.Size=u(.44,-26,1,0)
	local open=button(row,"Dropdown",u(.44,0,.5,0),u(.56,-18,0,40),white,11)
	open.AnchorPoint=Vector2.new(0,.5)
	local paint=surface(open,win)
	local arrow,tint=icon(open,"down",u(1,-20,.5,0),16,muted)
	local decorated=(opts.Colors or opts.Icons) and not multi
	local start=decorated and 43 or 13
	local value=text(open,"Value","",px(start,0),u(1,-start-(multi and 63 or 36),1,0),17,ink)
	local badge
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
		badge=box(open,"Count",u(1,-47,.5,0),px(24,23),white,8)
		badge.AnchorPoint=center
		text(badge,"Number","",px(0,0),full,15,ink,bold,Enum.TextXAlignment.Center)
	end
	local function normalize(v)
		if not multi then assert(table.find(opts.Options,v),"Unknown value") return v end
		for k in pairs(v) do assert(type(k)=="number" and k>=1 and k<=#v and k%1==0,"Expected list") end
		local list={}
		for _,name in ipairs(v) do
			assert(table.find(opts.Options,name),"Unknown value")
			if not table.find(list,name) then table.insert(list,name) end
		end
		return list
	end
	local symbol
	local function draw(v)
		if multi then
			value.Text=#v==0 and (opts.Placeholder or "未选择") or table.concat(v,"、")
			value.TextColor3=#v==0 and subtle or ink
			badge.Number.Text=tostring(#v)
		else
			value.Text=v
			if symbol then symbol:Destroy() end
			if decorated then symbol=glyph(open,v,u(0,22,.5,0)) end
		end
	end
	opts.Default=opts.Default or (multi and {} or opts.Options[1])
	local c=control(group,row,opts,draw,normalize)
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
			badge.BackgroundColor3=color:Lerp(white,.81)
			badge.Number.TextColor3=color:Lerp(ink,.32)
		end
		if decorated then draw(c:Get()) end
		highlight(win.popupOwner==c)
	end)
	function c:IsOpen() return win.popupOwner==self end
	function c:Close()
		if self:IsOpen() then win:_dismissPopup() end
		return self
	end
	c._deactivate=c.Close
	function c:SetOptions(options)
		local list=checkedOptions(options)
		self:Close()
		opts.Options=list
		local function keep(v)
			if not multi then return table.find(list,v) and v or list[1] end
			local result={}
			for _,o in ipairs(v) do if table.find(list,o) then table.insert(result,o) end end
			return result
		end
		self.default=keep(self.default)
		return self:Set(keep(self:Get()))
	end

	function c:Open()
		if self:IsOpen() then return true end
		if win.dead or not self.enabled or not row.Visible or group.page~=win.current or win.mini or not win.frame.Visible
			or #win.layers>0 then return false end
		win:_dismiss()
		local draft=self:Get()
		local searchable=opts.Search==true or (opts.Search==nil and (multi or #opts.Options>=7))
		local scale=win.scale.Scale
		local safe=win.safe.AbsoluteSize/scale
		local anchor=(open.AbsolutePosition-win.safe.AbsolutePosition)/scale
		local extent=open.AbsoluteSize/scale
		local gap=8
		local w=math.min(safe.X-22,math.max(extent.X,multi and 306 or (searchable and 274 or 198)))
		local step=win.stacked and 46 or 42
		local top=searchable and 57 or 8
		local bottom=multi and 60 or 8
		local desired=math.min(#opts.Options,6)*step+top+bottom
		local below=safe.Y-anchor.Y-extent.Y-gap-10
		local above=anchor.Y-gap-10
		local up=below<desired and above>below
		local room=up and above or below
		local floating=anchor.Y<0 or anchor.Y+extent.Y>safe.Y or room<math.min(desired,top+bottom+3*step)
			or (win.stacked and (searchable or multi))
		local free=math.min(desired,floating and safe.Y-24 or room)
		local rows=math.floor((free-top-bottom)/step)
		local h=rows>0 and rows*step+top+bottom or free
		local x=math.clamp(anchor.X+extent.X-w,11,math.max(11,safe.X-w-11))
		local y=up and anchor.Y-h-gap or anchor.Y+extent.Y+gap
		if floating then
			w=math.min(safe.X-24,math.max(w,318))
			x,y=(safe.X-w)/2,(safe.Y-h)/2
		end
		local shield=box(win.safe,"DropdownLayer",px(0,0),full)
		shield.ZIndex=18
		local outside=button(shield,"Dismiss",px(-220,-220),u(1,440,1,440),ink)
		outside.BackgroundTransparency=1
		if floating then
			local origin=win.frame.AbsolutePosition-win.safe.AbsolutePosition
			local dim=box(outside,"Dim",px(220+origin.X,220+origin.Y),
				px(win.frame.AbsoluteSize.X,win.frame.AbsoluteSize.Y),ink,23*scale)
			dim.BackgroundTransparency=.84
		end
		outside.Activated:Connect(function() c:Close() end)
		win.popup,win.popupOwner=shield,self
		highlight(true)
		local target=px(math.round(x*scale),math.round(y*scale))
		local dock=box(shield,"Dock",target,px(w,h))
		dock.ZIndex=2
		new("UIScale",dock,{Scale=scale})
		for i=1,8 do
			local shadow=box(dock,"Shadow",px(-i,i*.2),u(1,i*2,1,i*1.5),hex("18383A"),16+i)
			shadow.BackgroundTransparency=1-.046*(1-i/10)
		end
		local menu=box(dock,"Menu",px(0,0),full,hex("FCFEFE"),16)
		menu.Active=true
		menu.BackgroundTransparency=.015
		stroke(menu,line,.5)
		if win.speed>0 then
			dock.Position=target+px(0,up and 5 or -5)
			move(dock,win.speed,{Position=target})
		end
		local search
		if searchable then
			search=field(menu,"Search",px(10,10),u(1,-20,0,39),opts.SearchPlaceholder or ("搜索"..opts.Label),"",win,{Icon="search"})
		end
		local list=scroll(menu,"Options")
		list.Position,list.Size=px(7,top),u(1,-14,1,-top-bottom)
		list.ScrollBarImageTransparency=.55
		local empty=text(list,"Empty","没有匹配的选项",px(0,0),full,16,subtle,medium,Enum.TextXAlignment.Center)
		local entries,filtered={},{}
		local cursor=0
		local clear,apply
		local function mark(i)
			local b=entries[i]
			local name=opts.Options[i]
			local chosen=multi and table.find(draft,name)~=nil or draft==name
			local active=filtered[cursor]==i
			b.BackgroundColor3=chosen and win.accent:Lerp(white,.84) or hex("EDF3F4")
			b.BackgroundTransparency=(chosen or active) and 0 or 1
			b.Title.TextColor3=chosen and win.accent:Lerp(ink,.34) or ink
			b.Title.Font=chosen and bold or medium
			b.Cursor.Enabled=active
			if multi then
				b.Tick.BackgroundColor3=chosen and win.accent or white
				b.Tick.Edge.Color=chosen and win.accent or line
				b.Tick.Icon.Visible=chosen
			else b.Tick.Visible=chosen end
		end
		local function selectIndex(index,scrollTo)
			local previous=filtered[cursor]
			cursor=index
			if previous then mark(previous) end
			if not filtered[index] then return end
			mark(filtered[index])
			if scrollTo then
				local low=(index-1)*step*scale
				local high=index*step*scale-list.AbsoluteWindowSize.Y
				local offset=list.CanvasPosition.Y
				list.CanvasPosition=Vector2.new(0,math.max(0,math.min(low,math.max(high,offset))))
			end
		end
		local function update()
			for _,i in ipairs(filtered) do mark(i) end
			if multi then
				apply.Caption.Text=(opts.ConfirmText or "确定").."  ("..#draft..")"
				clear.Interactable=#draft>0
				clear.Caption.TextTransparency=#draft==0 and .5 or 0
			end
		end
		local function choose(i)
			if win.popup~=shield or not i then return end
			local name=opts.Options[i]
			if not multi then c:Close() c:Set(name) return end
			local ix=table.find(draft,name)
			if ix then table.remove(draft,ix) else table.insert(draft,name) end
			update()
		end
		if multi then
			box(menu,"Rule",u(0,14,1,-56),u(1,-28,0,1),trackColor)
			clear=action(menu,"Clear","清空",u(0,10,1,-47),px(65,37),"Ghost",win.accent,function()
				table.clear(draft) update()
			end)
			action(menu,"Cancel",opts.CancelText or "取消",u(1,-191,1,-47),px(72,37),"Secondary",win.accent,function() c:Close() end)
			apply=action(menu,"Apply","",u(1,-111,1,-47),px(101,37),"Primary",win.accent,function()
				c:Close() c:Set(draft)
			end)
		end
		for i,name in ipairs(opts.Options) do
			local b=button(list,"Option"..i,px(2,0),u(1,-6,0,step-4),white,10)
			entries[i]=b
			stroke(b,win.accent,.52).Name="Cursor"
			local at=glyph(b,name,u(0,22,.5,0)) and 43 or 13
			text(b,"Title",name,px(at,0),u(1,-at-42,1,0),17,ink)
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
			b.MouseEnter:Connect(function() selectIndex(table.find(filtered,i) or 0,false) end)
			b.MouseLeave:Connect(function() if filtered[cursor]==i then selectIndex(0,false) end end)
			b.Activated:Connect(function() choose(i) end)
		end
		local function filter()
			local query=search and search.Text:lower():match("^%s*(.-)%s*$") or ""
			table.clear(filtered)
			cursor=0
			for i,b in ipairs(entries) do
				b.Visible=opts.Options[i]:lower():find(query,1,true)~=nil
				if b.Visible then
					b.Position=px(2,#filtered*step+2)
					table.insert(filtered,i)
				end
			end
			empty.Visible=#filtered==0
			if searchable then
				local needed=math.min(h,top+bottom+math.max(1,#filtered)*step)
				dock.Size=px(w,needed)
				if up and not floating then dock.Position=target+px(0,math.round((h-needed)*scale)) end
			end
			list.CanvasSize=px(0,step*#filtered)
			local current=not multi and query=="" and table.find(opts.Options,draft) or 1
			local first=math.clamp(current-2,0,math.max(0,#filtered-rows))
			list.CanvasPosition=Vector2.new(0,first*step*scale)
			update()
		end
		if search then search:GetPropertyChangedSignal("Text"):Connect(filter) end
		filter()
		local keys=UserInputService.InputBegan:Connect(function(io)
			if win.popup~=shield or io.UserInputType~=Enum.UserInputType.Keyboard then return end
			local key=io.KeyCode
			if key==Enum.KeyCode.Escape then c:Close() return end
			if #filtered==0 then return end
			if key==Enum.KeyCode.Down or key==Enum.KeyCode.Up then
				local nextIndex=cursor+(key==Enum.KeyCode.Down and 1 or -1)
				if nextIndex<1 then nextIndex=#filtered elseif nextIndex>#filtered then nextIndex=1 end
				selectIndex(nextIndex,true)
			elseif key==Enum.KeyCode.Return or key==Enum.KeyCode.KeypadEnter then
				choose(filtered[cursor] or filtered[1])
			end
		end)
		win.popupCleanup=function()
			keys:Disconnect()
			if search and search:IsFocused() then search:ReleaseFocus() end
			if not win.dead then highlight(false) end
		end
		if search and not UserInputService.TouchEnabled then task.defer(function()
			if win.popup==shield then search:CaptureFocus() end
		end) end
		return true
	end
	open.Activated:Connect(function() if c:IsOpen() then c:Close() else c:Open() end end)
	return c
end
function Group:MultiSelect(opts) return picker(self,opts,true) end
function Group:Dropdown(opts) return picker(self,opts,false) end

function Group:ColorPicker(opts)
	local row=self:_row(opts)
	local win=self.window
	local open=button(row,"ColorPicker",u(1,-17,.5,0),px(143,38),white,10)
	open.AnchorPoint=Vector2.new(1,.5)
	stroke(open,line,.22)
	local swatch=box(open,"Swatch",px(9,7),px(24,24),white,8)
	stroke(swatch,line,.38)
	local code=text(open,"Hex","",px(44,0),u(1,-52,1,0),16,ink,bold)
	opts.Default=opts.Default or win.accent
	local c=control(self,row,opts,function(v) swatch.BackgroundColor3=v code.Text="#"..v:ToHex():upper() end)
	open.Activated:Connect(function()
		local layer=win:_sheet(opts.Label,"sliders",395,368,{Footer=true})
		local body=layer.body
		local plane=button(body,"Saturation",px(5,2),u(1,-10,0,126),white,10)
		local shade=box(plane,"Value",px(0,0),full,black,10)
		new("UIGradient",shade,{Transparency=NumberSequence.new(1,0),Rotation=90})
		local gradient=new("UIGradient",plane,{})
		local pointer=box(plane,"Pointer",px(0,0),px(13,13),nil,10)
		pointer.AnchorPoint=center
		stroke(pointer,white,0,2)
		local hue=button(body,"Hue",px(5,139),u(1,-10,0,26),white,12)
		local seq={}
		for i=0,6 do table.insert(seq,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1))) end
		new("UIGradient",hue,{Color=ColorSequence.new(seq)})
		local thumb=box(hue,"Thumb",pct(0,.5),px(6,24),white,4)
		thumb.AnchorPoint=center
		stroke(thumb,ink,.6)
		local preview=box(body,"Preview",px(5,181),px(42,40),white,10)
		local entry,editor=field(body,"Hex",px(58,181),u(1,-64,0,40),"#RRGGBB",nil,win)
		local h,s,v=c:Get():ToHSV()
		local function paint()
			local col=Color3.fromHSV(h,s,v)
			preview.BackgroundColor3=col
			entry.Text="#"..col:ToHex():upper()
			entry.TextColor3=ink
			editor:Paint(false)
			gradient.Color=ColorSequence.new(white,Color3.fromHSV(h,1,1))
			pointer.Position=pct(s,1-v)
			thumb.Position=pct(h,.5)
		end
		local function drag(b,fn)
			local d=new("UIDragDetector",b,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset})
			local function change(at)
				local f=(at-b.AbsolutePosition)/b.AbsoluteSize
				fn(math.clamp(f.X,0,1),math.clamp(f.Y,0,1))
				paint()
			end
			d.DragStart:Connect(change)
			d.DragContinue:Connect(change)
			d.DragEnd:Connect(change)
		end
		drag(plane,function(x,y) s,v=x,1-y end)
		drag(hue,function(x) h=x end)
		local function parse()
			local digits=entry.Text:match("^#?(%x%x%x%x%x%x)$")
			if not digits then editor:Paint(true) entry.TextColor3=danger return false end
			h,s,v=hex(digits):ToHSV()
			paint()
			return true
		end
		entry.FocusLost:Connect(parse)
		paint()
		layer:Buttons(pairActions(opts,function()
			if not parse() then return false end
			c:Set(preview.BackgroundColor3)
		end))
	end)
	return c
end

function Group:Toggle(opts)
	local r=self:_row(opts)
	local win=self.window
	local hit=button(r,"Toggle",px(0,0),full,white,12)
	hit.BackgroundTransparency=1
	hover(hit,.64)
	local track=box(hit,"Switch",u(1,-17,.5,0),px(43,24),line,20)
	track.AnchorPoint=Vector2.new(1,.5)
	local knob=box(track,"Knob",pct(0,.5),px(18,18),white,20)
	knob.AnchorPoint=center
	stroke(knob,line,.8)
	if opts.Settings then
		track.Position=u(1,-64,.5,0)
		local more=button(r,"Settings",u(1,-49,.5,-17),px(34,34),white,9)
		icon(more,"sliders",pct(.5,.5),17,muted)
		stroke(more,line,.32)
		more.Activated:Connect(function() win:Menu({Title=opts.Label,Items=opts.Settings}) end)
	end
	local function paint(on,init)
		local t=init and 0 or win.speed
		move(track,t,{BackgroundColor3=on and win.accent or hex("A4B4B6")})
		move(knob,t,{Position=on and u(1,-12,.5,0) or u(0,12,.5,0),BackgroundColor3=white})
	end
	opts.Default=opts.Default==true
	local c=control(self,r,opts,paint)
	win:_bind(function() paint(c:Get(),true) end)
	if opts.Keybind then
		local bind=table.clone(opts.Keybind)
		bind.Label=bind.Label or opts.Label.."快捷键"
		bind.Target=c
		c.Keybind=self:Keybind(bind)
	end
	hit.Activated:Connect(function() c:Set(not c:Get()) end)
	return c
end

function Group:Slider(opts)
	local r,caption=self:_row(opts,84)
	local lo,hi,step=opts.Min or 0,opts.Max or 100,opts.Step or 1
	assert(hi>lo and step>0,"Invalid slider range")
	opts.Default=opts.Default or lo
	caption.Size=u(1,-102,0,47)
	local value=text(r,"Value","",u(1,-88,0,0),px(68,47),16,ink,bold,Enum.TextXAlignment.Right)
	local area=button(r,"Slider",px(25,36),u(1,-50,0,41))
	local track=box(area,"Track",u(0,0,.5,-2.5),u(1,0,0,5),trackColor,9)
	local fill=box(track,"Fill",px(0,0),full,white,9)
	local knob=box(track,"Thumb",pct(0,.5),px(16,16),white,12)
	knob.AnchorPoint=center
	local rim=stroke(knob,white,0,2.25)
	self.window:_bind(function(accent)
		fill.BackgroundColor3,rim.Color,value.TextColor3=accent,accent,accent:Lerp(ink,.25)
	end)
	local c=control(self,r,opts,function(n)
		local fraction=(n-lo)/(hi-lo)
		fill.Size=pct(fraction,1)
		knob.Position=pct(fraction,.5)
		value.Text=string.format("%.5g",n)..(opts.Unit or "")
	end,function(n)
		return math.clamp(lo+math.round((n-lo)/step)*step,lo,hi)
	end)
	local function slide(at)
		local ratio=(at.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X)
		c:Set(lo+(hi-lo)*math.clamp(ratio,0,1))
	end
	local d=new("UIDragDetector",area,{ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset,
		DragStyle=Enum.UIDragDetectorDragStyle.TranslateLine,DragAxis=Vector2.new(1,0)})
	d.DragStart:Connect(slide)
	d.DragContinue:Connect(slide)
	d.DragEnd:Connect(slide)
	return c
end

function Group:Input(opts)
	local win,page=self.window,self.page
	local stacked=opts.Style=="Stacked" or opts.MultiLine==true
	local limit=opts.MaxLength or 24
	assert(type(limit)=="number" and limit>=0 and limit%1==0,"Expected a whole MaxLength")
	local height=opts.MultiLine and math.max(66,opts.Height or 72) or 40
	local base=stacked and height+42 or 62
	local row,label=self:_row(opts,base)
	local pos=stacked and px(20,33) or u(.44,0,0,11)
	local size=stacked and u(1,-40,0,height) or u(.56,-18,0,height)
	local count
	if stacked then
		row.Divider.Visible=false
		label.Position,label.Size,label.TextSize=px(21,0),u(1,-112,0,31),16
		if opts.Counter~=false then
			count=text(row,"Count","",u(1,-100,0,0),px(79,31),15,subtle,medium,Enum.TextXAlignment.Right)
		end
	else
		label.Size=u(.44,-26,0,62)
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
		local _,n,over=limitText(input.Text,limit)
		count.Text=(over and tostring(n).."+" or tostring(n)).." / "..limit
		count.TextColor3=over and danger or (input:IsFocused() and win.accent:Lerp(ink,.25) or subtle)
	end
	opts.Default=opts.Default or ""
	local function normalize(s)
		if not opts.MultiLine then s=s:gsub("[\r\n]+"," ") end
		return (limitText(s,limit))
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
	function c:SetPlaceholder(s) input.PlaceholderText=s return self end
	function c:SetError(msg) status(msg) return self end
	function c:Focus()
		if not win.dead and self.enabled and row.Visible and win.current==page and win.frame.Visible and not win.mini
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
	local r,label=self:_row(opts)
	local chips={}
	opts.Default=opts.Default or opts.Options[1]
	label.Size=u(1,-#opts.Options*35-64,1,0)
	local c=control(self,r,opts,function(color)
		for v,mark in pairs(chips) do mark.Visible=v==color end
	end)
	for i,color in ipairs(opts.Options) do
		local x=-34-35*(#opts.Options-i)
		local hit=button(r,"Color"..i,u(1,x,.5,0),px(35,44))
		hit.AnchorPoint=center
		local swatch=box(hit,"Swatch",pct(.5,.5),px(24,24),color,20)
		swatch.AnchorPoint=center
		local mark=icon(swatch,"check",pct(.5,.5),16,white)
		chips[color]=mark
		stroke(swatch,color,.5)
		mark.Visible=color==c:Get()
		hit.Activated:Connect(function() c:Set(color) end)
	end
	return c
end

function Page:Actions(list)
	local parent=self:Custom(44)
	local result={}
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
		b.Activated:Connect(opts.Activated)
		table.insert(result,b)
	end
	return result
end

UI.Version="1.1.0"
UI.Icon=icon
return UI
