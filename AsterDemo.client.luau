-- Aster UI 1.3 · LocalScript in StarterPlayerScripts
local UI=require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
local StarterGui=game:GetService("StarterGui")
local GuiService=game:GetService("GuiService")
local hex=Color3.fromHex
local palette={hex("467B76"),hex("547495"),hex("79678B"),hex("9B665C"),hex("515D65")}

local win=UI.new({Title="Aster",Opacity=.78,Accent=palette[1],Duration=4})
local look=win:Tab("外观")
local notifications=win:Tab("通知")
local behavior=win:Tab("按键")
local dialogs=win:Tab("弹窗")
local buttons=win:Tab("按钮")
local choices=win:Tab("选择")
local inputs=win:Tab("输入")
local swatches=win:Tab("调色")
local ranges=win:Tab("数值")
local profiles=win:Tab("预设")
local combo=win:Tab("队列")
local overview=win:Tab("总览")

-- Only the demo manages built-in controls. Restore their previous state on close.
local blur=Instance.new("BlurEffect")
blur.Name="AsterFrost"
blur.Size=20
blur.Parent=workspace.CurrentCamera
local chat,touch
local function showMenu(enabled)
	blur.Enabled=enabled
	if enabled and chat==nil then
		chat=StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
		touch=GuiService.TouchControlsEnabled
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
		GuiService.TouchControlsEnabled=false
	elseif not enabled and chat~=nil then
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,chat)
		GuiService.TouchControlsEnabled=touch
		chat=nil
	end
end
win.backGui:GetPropertyChangedSignal("Enabled"):Connect(function() showMenu(win.backGui.Enabled) end)
win.gui.Destroying:Connect(function() showMenu(false) blur:Destroy() end)
showMenu(true)
local tone={["晨雾"]=hex("E4F3F2"),["暖沙"]=hex("F9EBD3"),["暮蓝"]=hex("577698"),["原色"]=hex("FFFFFF")}
local function applyTone(s)
	win.backdrop.BackgroundColor3=tone[s]
	win.backdrop.BackgroundTransparency=s=="原色" and 1 or .73
end
applyTone("晨雾")

-- Each group becomes one column. Values can be read with Get and updated with Set.
local panel=look:Group("窗口样式","window")
local color=panel:ColorPicker({Label="主题色",Keywords={"颜色","配色","color","theme","主题"},Flag="accent",Presets=palette,Default=palette[1],Changed=function(c) win:SetAccent(c) end})
local opacity=panel:Slider({Label="不透明度",Keywords={"透明度","opacity"},Ticks=5,Flag="opacity",Min=35,Max=100,Default=78,Unit="%",Changed=function(n) win:SetGlass(n/100) end})
local shadow=panel:Toggle({Label="窗口投影",Flag="shadow",Default=true,Changed=function(v) win:SetShadow(v) end})

local effects=look:Group("背景效果","stack")
local tint=effects:Dropdown({Label="背景色调",Flag="tone",Colors=tone,Options={"晨雾","暖沙","暮蓝","原色"},Changed=applyTone})
local enabled
local frost=effects:Slider({Label="模糊强度",Ticks=5,Flag="strength",Default=50,Unit="%",Changed=function(n) blur.Size=enabled:Get() and n*.4 or 0 end})
enabled=effects:Toggle({Label="背景虚化",Keywords={"模糊","blur"},Flag="blur",Default=true,Changed=function(v) blur.Size=v and frost:Get()*.4 or 0 end})
local controls={color,opacity,shadow,tint,frost,enabled}
local function snapshot()
	local state={}
	for i,control in ipairs(controls) do state[i]=control:Get() end
	return state
end
local function restore(state)
	for i,control in ipairs(controls) do control:Set(state[i]) end
	blur.Size=enabled:Get() and frost:Get()*.4 or 0
end
local original=snapshot()
local records={}
local slot,input,status,updateInfo
local function readSlot()
	local record=records[slot:Get()]
	input:Set(record and record.name or "",true)
	updateInfo()
end
local function save()
	local key=slot:Get()
	local name=input:Get():match("^%s*(.-)%s*$")
	if name=="" then name=key end
	local values=snapshot()
	local function commit()
		records[key]={name=name,values=values}
		readSlot()
		win:Notify({Title="预设已保存",Message=key.."，本次运行有效。"})
	end
	local old=records[key]
	if old then
		win:Confirm({Title="覆盖已有预设？",Icon="bookmark",ConfirmText="覆盖保存",
			Message=key.." 中的「"..old.name.."」将替换为「"..name.."」。",Confirmed=commit})
	else commit() end
end
look:Actions({
	{Label="恢复默认",Icon="reset",Activated=function() restore(original) win:Notify("外观已恢复默认") end},
	{Label="保存预设",Icon="bookmark",Primary=true,Activated=save},
})

-- Notifications retain the simple win:Notify("message") form as well.
local names={"成功","提示","提醒","错误"}
local types={"success","info","warning","error"}
local statusColors={["成功"]=hex("367A65"),["提示"]=hex("4C709B"),["提醒"]=hex("9C6C2C"),["错误"]=hex("A85756")}
local statusIcons={["成功"]="check",["提示"]="info",["提醒"]="alert",["错误"]="close"}
local placementIcons={["顶部"]="top",["底部"]="bottom"}
local examples={
	{"发送成功","通知已进入队列。"},
	{"快捷切换","点顶部数字可直达任意标签。"},
	{"临时预设","本地预设仅在本次运行中生效。"},
	{"错误示例","此位置为空，无法载入预设。"},
}
local function push(i,seconds)
	win:Notify({Type=types[i],Title=examples[i][1],Message=examples[i][2],Duration=seconds})
end
local function burst()
	for i=1,4 do push(i,win.duration+(i-1)*.65) end
end
local function clear()
	win:ClearNotifications()
end

local notices=notifications:Group("通知样式","message")
local kind=notices:Dropdown({Label="消息类型",Options=names,Colors=statusColors,Icons=statusIcons})
local timeout=notices:Slider({Flag="duration",Label="停留时长",Min=1,Max=10,Default=4,Unit=" s",Changed=function(n) win.duration=n end})
local badge=notices:Toggle({Label="状态图标",Flag="noticeIcons",Default=true,Changed=function(v) win.noticeIcons=v end})
local content=notifications:Group("消息内容","sliders")
local heading=content:Input({Label="标题",Placeholder="使用示例标题",MaxLength=14})
local body=content:Input({Label="正文",Placeholder="使用示例正文",MaxLength=32})
local placement=content:Dropdown({Flag="placement",Label="弹出位置",Options={"顶部","底部"},Icons=placementIcons,Changed=function(s) win:SetNotificationPosition(s=="底部") end})
local function send()
	local i=table.find(names,kind:Get())
	win:Notify({
		Type=types[i],
		Title=heading:Get()~="" and heading:Get() or examples[i][1],
		Message=body:Get()~="" and body:Get() or examples[i][2],
		Duration=timeout:Get(),
	})
end
notifications:Actions({
	{Label="连发四条",Id="Burst",Icon="stack",Activated=burst},
	{Label="发送通知",Id="Send",Icon="message",Primary=true,Activated=send},
})

local tabs={}
for i,page in ipairs(win.pages) do tabs[i]=string.format("%02d    %s",i,page.title) end

-- Each shortcut starts unassigned. The window binding survives closing the panel.
local keys=behavior:Group("按键绑定","key")
local toggleKey=keys:Keybind({Id="WindowKey",Flag="windowKey",Label="显示或隐藏窗口",WindowToggle=true})
local effectKey=keys:Keybind({Id="FrostKey",Flag="frostKey",Label="切换背景虚化",Target=enabled})
local noticeKey=keys:Keybind({Id="NoticeKey",Flag="noticeKey",Label="发送通知",Activated=send})
local shortcuts=behavior:Group("操作偏好","sliders")
local drag=shortcuts:Toggle({Flag="canDrag",Label="拖动窗口",Default=true,Changed=function(v) win.detector.Enabled=v end})
local motion=shortcuts:Toggle({Flag="motion",Label="过渡动画",Default=true,Changed=function(v) win:SetMotion(v) end})
local searchKey=shortcuts:Keybind({Id="SearchKey",Flag="searchKey",Label="快速查找",Activated=function() win:OpenSearch() end})
behavior:Actions({
	{Label="清空绑定",Icon="reset",Activated=function()
		win:Confirm({Title="清空全部绑定？",Message="四个快捷键都会恢复为 None。仍可点击浮动图标打开窗口。",
			Danger=true,ConfirmText="清空",Confirmed=function() toggleKey:Clear() effectKey:Clear() noticeKey:Clear() searchKey:Clear() end})
	end},
	{Label="窗口居中",Icon="focus",Primary=true,Activated=function() win:Center() end},
})

local function confirmReset()
	win:Confirm({Title="恢复默认外观？",Icon="reset",Message="将重置主题色、窗口透明度和背景效果。已保存的预设不会改变。",
		ConfirmText="恢复默认",Confirmed=function() restore(original) win:Notify("已恢复默认外观。") end})
end

local function rename()
	win:Prompt({Title="命名预设",AutoFocus=true,Icon="bookmark",Message="为当前配置取一个名称，保存在 "..slot:Get().."。",Default=input:Get(),
		Placeholder="输入 1 至 10 个字符",ConfirmText="保存",Validate=function(s)
			return s:match("%S")~=nil and utf8.len(s)<=10,"名称不能为空，最多输入 10 个字符。"
		end,Confirmed=function(v) input:Set(v) save() end})
end
local function erase()
	win:Confirm({Title="删除 "..slot:Get().."？",Danger=true,ConfirmText="删除预设",Dismissible=false,
		Message="只删除所选位置的本地记录。当前窗口样式会保留。",Confirmed=function()
			records[slot:Get()]=nil readSlot() win:Notify("已清空所选预设。")
		end})
end
local function decision()
	win:Dialog({Title="保存当前设置？",Icon="bookmark",Message="可以直接保存到 "..slot:Get().."，或为预设指定新名称。",
		Buttons={{Id="Cancel",Label="取消",Variant="Ghost"},{Id="Rename",Label="命名保存",Activated=function(d)
			d:Close("rename") rename()
		end},{Id="Save",Label="保存",Activated=save}}})
end
local function alert()
	win:Alert({Title="预设保存在哪里？",Icon="info",Message="预设会保留到本次运行结束。需要下次继续使用时，可从预设页导出配置。",ConfirmText="知道了"})
end
local function more()
	return {
		{Label="窗口操作",Icon="window",Hint="居中、收起和隐藏",Children={
			{Label="窗口居中",Icon="focus",Activated=function() win:Center() end},
			{Label="最小化",Icon="minus",Activated=function() win:SetMinimized(true) end},
			{Label="隐藏窗口",Icon="close",Activated=function() win:SetVisible(false) end},
		}},
		{Label="预设管理",Icon="bookmark",Hint="命名、载入或删除本地预设",Children={
			{Label="命名保存",Icon="bookmark",Activated=rename},
			{Label="查看预设",Icon="stack",Activated=function() profiles:Select() end},
			{Label="删除选中预设",Danger=true,Icon="close",Activated=erase},
		}},
		{Label="恢复默认外观",Icon="reset",Activated=confirmReset},
	}
end
local prompts=dialogs:Group("弹窗","message")
prompts:Button({Label="打开确认弹窗",Activated=confirmReset})
prompts:Button({Label="输入预设名称",Variant="Secondary",Activated=rename})
prompts:Button({Label="删除选中预设",Variant="Danger",Activated=erase})
local layers=dialogs:Group("多级操作","stack")
layers:Button({Label="查看说明",Variant="Secondary",Activated=alert})
layers:Button({Label="三按钮弹窗",Variant="Secondary",Activated=decision})
layers:Submenu({Label="打开二级菜单",Items=more()})
dialogs:Actions({
	{Label="全部标签",Icon="stack",Activated=function() win:ShowTabs() end},
	{Label="按键绑定",Icon="key",Primary=true,Activated=function() behavior:Select() end},
})

local main=buttons:Group("按钮组合","controls")
main:Button({Id="Pair",Label="保存当前",Activated=save,Secondary={Label="另存为",Activated=rename}})
main:Button({Id="Split",Label="查看预设",Activated=function() profiles:Select() end,Items=more()})
main:Button({Label="恢复默认外观",Variant="Ghost",Activated=confirmReset})
local states=buttons:Group("控件状态","sliders",{Collapsible=true})
local run=states:Button({Label="模拟加载",Activated=function(button)
	button:SetLoading(true,"加载中…")
	task.delay(1.6,function()
		if button.Frame.Parent then button:SetLoading(false) win:Notify("加载完成。") end
	end)
end})
states:Checkbox({Label="禁用上方按钮",Changed=function(v) run:SetEnabled(not v) end})
states:Toggle({Label="显示按钮",Default=true,Settings=more(),Changed=function(v) run:SetVisible(v) end})
buttons:Actions({
	{Label="更多操作",Icon="stack",Activated=function() win:Menu({Title="更多操作",Items=more()}) end},
	{Label="打开弹窗",Icon="message",Primary=true,Activated=decision},
})

local options=choices:Group("多选与搜索","stack")
local multiple=options:MultiSelect({Label="通知类型",Keywords={"多选","multiselect"},Options=names,Colors=statusColors,Icons=statusIcons,Default={names[1],names[2]},Flag="chosenTypes"})
local target=options:Dropdown({Label="直达标签",Search=true,SearchPlaceholder="搜索 12 个标签",Options=tabs,Default=tabs[12]})
local position=options:Segmented({Label="弹出位置",Options={"顶部","底部"},Changed=function(v) placement:Set(v) end})
local radiogroup=choices:Group("单选与复选","check")
local radio=radiogroup:Radio({Label="消息时长",Options={"短暂","标准","延长"},Default="标准"})
local symbols=radiogroup:Checkbox({Label="显示状态图标",Default=true,Changed=function(v) badge:Set(v) end})
choices.onSelect=function()
	position:Set(placement:Get(),true)
	symbols:Set(badge:Get(),true)
end
choices:Actions({
	{Label="跳转标签",Icon="right",Activated=function() win:SelectTab(table.find(tabs,target:Get())) end},
	{Label="发送选中",Icon="message",Primary=true,Activated=function()
		local selected=multiple:Get()
		if #selected==0 then win:Notify({Type="info",Message="请先选择通知类型。"}) return end
		for _,name in ipairs(selected) do push(table.find(names,name),radio:Get()=="短暂" and 2 or (radio:Get()=="标准" and 4 or 7)) end
	end},
})

local function values(page,heading,captions)
	local group=page:Group(heading,"stack")
	local labels={}
	for i,caption in ipairs(captions) do labels[i]=group:Value({Label=caption}) end
	return labels
end

local fields=inputs:Group("通知内容","message")
local titleField=fields:Input({Label="标题",Style="Stacked",Icon="type",Placeholder="输入通知标题",
	Default="预设已保存",MaxLength=14,Validate=function(s) return s:match("%S")~=nil,"请填写通知标题" end})
local bodyField=fields:Input({Label="正文",MultiLine=true,Icon="paragraph",Placeholder="写下要显示的内容",
	Default="已保存当前外观，可在预设中随时切换。",MaxLength=36,Height=84})
local sending=inputs:Group("显示设置","sliders")
local messageType=sending:Dropdown({Label="通知类型",Options=names,Colors=statusColors,Icons=statusIcons})
local location=sending:Dropdown({Label="弹出位置",Options={"顶部","底部"},Icons=placementIcons,Changed=function(v) placement:Set(v) end})
local seconds=sending:Slider({Label="停留时长",Min=1,Max=10,Default=4,Unit=" 秒",Changed=function(v) timeout:Set(v) end})
inputs.onSelect=function()
	location:Set(placement:Get(),true)
	seconds:Set(timeout:Get(),true)
end
inputs:Actions({
	{Label="清空内容",Icon="reset",Activated=function()
		titleField:Set("") bodyField:Set("") titleField:Focus()
	end},
	{Label="预览通知",Icon="message",Primary=true,Activated=function()
		if not titleField:Commit() then titleField:Focus() return end
		bodyField:Commit()
		local i=table.find(names,messageType:Get())
		win:Notify({Type=types[i],Title=titleField:Get(),Message=bodyField:Get(),Duration=seconds:Get()})
	end},
})

local paint=swatches:Group("颜色设置","palette")
local channels=swatches:Group("RGB 微调","sliders")
local custom,quick
local numbers={}
local function sample(c)
	custom:Set(c,true)
	quick:Set(c,true)
	for i,v in ipairs({c.R,c.G,c.B}) do numbers[i]:Set(math.round(v*255),true) end
end
custom=paint:ColorPicker({Label="自定义色",Presets=palette,Default=palette[1],Changed=sample})
quick=paint:Colors({Label="快速选色",Options=palette,Changed=sample})
paint:Paragraph({Label="精细调色",Height=84,Text="点击色值打开调色盘，或直接编辑 RGB。点击「应用主题」后生效。"})
for i,name in ipairs({"红色","绿色","蓝色"}) do
	numbers[i]=channels:Slider({Label=name,Min=0,Max=255,Height=69,
		Color=({hex("B56864"),hex("438878"),hex("557CAA")})[i],Changed=function()
			local col=Color3.fromRGB(numbers[1]:Get(),numbers[2]:Get(),numbers[3]:Get())
			custom:Set(col,true)
			quick:Set(col,true)
		end})
end
swatches.onSelect=function() sample(color:Get()) end
swatches:Actions({
	{Label="恢复默认",Icon="reset",Activated=function() color:Set(palette[1]) sample(palette[1]) end},
	{Label="应用主题",Icon="check",Primary=true,Activated=function() color:Set(custom:Get()) win:Notify("已应用新的主题色。") end},
})

local sliders=ranges:Group("数值与进度","sliders")
local progress=sliders:Progress({Label="完成度",Height=56,Default=60})
local value=sliders:Slider({Label="当前进度",Height=74,Default=60,Unit="%",Changed=function(n) progress:Set(n) end})
local limits=sliders:RangeSlider({Label="可调范围",Height=78,Default={10,90},MinGap=1,Ticks=10,Unit="%",Changed=function(v)
	value:SetRange(v[1],v[2])
end})
value:SetRange(10,90)
local extra=ranges:Group("相机和控件","controls",{Collapsible=true})
local fov=extra:Slider({Label="相机视野",Min=50,Max=100,Default=workspace.CurrentCamera.FieldOfView,Unit="°",
	Changed=function(n) workspace.CurrentCamera.FieldOfView=n end})
local step=extra:Stepper({Label="增量",Min=1,Max=25,Default=5})
extra:Toggle({Label="显示进度条",Default=true,Changed=function(v) progress:SetVisible(v) end})
ranges:Actions({
	{Label="进度归零",Icon="reset",Activated=function() limits:Set({0,100}) value:Set(0) end},
	{Label="增加进度",Icon="plus",Primary=true,Activated=function() value:Set(value:Get()+step:Get()) end},
})

local area=profiles:Group("本地预设","bookmark")
slot=area:Segmented({Label="存储位置",Options={"预设 01","预设 02","预设 03"},Changed=readSlot})
input=area:Input({Label="预设名称",Placeholder="输入名称",MaxLength=10})
status=area:Summary({Label="空白预设",Icon="bookmark"})
local info=profiles:Group("配置管理","stack")
info:Button({Id="Export",Label="导出配置",Keywords={"JSON","复制"},Variant="Secondary",
	Activated=function() win:ConfigDialog("Export") end})
info:Button({Id="Import",Label="导入配置",Keywords={"JSON","粘贴"},Activated=function()
	win:ConfigDialog("Import",{Applied=function() updateInfo() end})
end})
local function history(redo)
	local ok,why
	if redo then ok,why=win:RedoConfig() else ok,why=win:UndoConfig() end
	updateInfo()
	win:Notify({Type=ok and "success" or "warning",Message=ok and (redo and "已重做导入。" or "已撤销导入。") or why})
end
local undo=info:Button({Id="History",Label="撤销导入",Keywords={"重做","历史"},Variant="Ghost",Activated=function() history(false) end,
	Secondary={Label="重做",Variant="Ghost",Activated=function() history(true) end}})
updateInfo=function()
	local record=records[slot:Get()]
	if record then
		local v=record.values
		status:Set(record.name,"#"..v[1]:ToHex():upper().."   /   "..v[2].."%   /   "..v[4],v[1])
	else
		status:Set("空白预设","本次运行内可用",hex("91A6AA"))
	end
	local back,forward=win:ConfigHistory()
	for _,pair in ipairs({{undo.Frame.Main,back},{undo.Frame.Secondary,forward}}) do
		pair[1].Interactable=pair[2]>0
		pair[1].Caption.TextTransparency=pair[2]>0 and 0 or .48
	end
end
profiles.onSelect=updateInfo
readSlot()
profiles:Actions({
	{Label="保存当前",Icon="bookmark",Activated=save},
	{Label="载入预设",Icon="check",Primary=true,Activated=function()
		local item=records[slot:Get()]
		if not item then win:Notify({Type="warning",Message="请先保存一份预设。"}) return end
		restore(item.values)
		look:Select()
		win:Notify("已载入 "..item.name)
	end},
})

local batch=combo:Group("通知队列","stack")
local state=values(combo,"队列状态",{"显示中","等待中","合计"})
local amount=batch:Slider({Label="发送条数",Min=1,Max=12,Default=6})
local mode=batch:Dropdown({Label="消息类型",Colors=statusColors,Icons=statusIcons,Options={"依次切换","成功","提示","提醒","错误"}})
local duration=batch:Dropdown({Label="每条时长",Options={"2 秒","4 秒","6 秒"},Default="4 秒"})
local function syncQueue()
	local count,visible=win:NotificationCount()
	state[1].Text=tostring(visible) state[2].Text=tostring(count-visible) state[3].Text=tostring(count)
end
win.tray.ChildAdded:Connect(syncQueue)
win.tray.ChildRemoved:Connect(syncQueue)
combo.onSelect=syncQueue
combo:Actions({
	{Label="清空队列",Icon="close",Activated=function() clear() syncQueue() end},
	{Label="批量发送",Icon="message",Primary=true,Activated=function()
		for i=1,amount:Get() do
			local k=table.find(names,mode:Get()) or ((i-1)%4+1)
			win:Notify({Title=names[k].."    "..i.." / "..amount:Get(),Type=types[k],
				Message=examples[k][2],Duration=tonumber(duration:Get():sub(1,1))})
		end
		syncQueue()
	end},
})

local summary=values(overview,"标签总览",{"当前标签","首个标签","末尾标签"})
summary[1].Text="12 / 12" summary[2].Text=tabs[1] summary[3].Text=tabs[12]
local stats=overview:Group("当前外观","sliders")
local themeValue=stats:Value({Label="主题色"})
local percentages={}
for i=35,100 do table.insert(percentages,i.."%") end
local percent=stats:Dropdown({Label="窗口不透明度",Options=percentages,Search=true,SearchPlaceholder="搜索 35 到 100",
	Changed=function(s) opacity:Set(tonumber(s:match("%d+"))) end})
local toneValue=stats:Value({Label="背景色调"})
overview.onSelect=function()
	themeValue.Text="#"..color:Get():ToHex():upper()
	percent:Set(opacity:Get().."%",true)
	toneValue.Text=tint:Get()
end
overview:Actions({
	{Label="回到首页",Icon="left",Activated=function() look:Select() end},
	{Label="全部标签",Icon="stack",Primary=true,Activated=function() win:ShowTabs() end},
})
look:Select()
