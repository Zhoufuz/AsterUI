# Aster UI 1.3 使用手册

[项目首页](../README.md) · [界面图集](gallery.md) · [库源码](../src/main.luau) · [快速示例](../examples/Quickstart.client.luau)

打开 [AsterDemo.rbxl](../examples/AsterDemo.rbxl)，在 Studio 点击 Play，默认进入第 1 页“外观”。第 6 页可试用多选下拉框与搜索，第 7 页可编辑通知，第 8 页可微调 RGB，第 9 页可拖动区间滑块。第 3 页演示按键，第 4 页演示弹窗，第 5 页演示分体按钮和嵌套菜单。点击标题栏里的数字打开全部 12 个标签。

## 接入已有游戏

1. 在 ReplicatedStorage 里创建名为 `AsterUI` 的 ModuleScript，把 [src/main.luau](../src/main.luau) 的完整内容粘贴进去。
2. 在 StarterPlayer → StarterPlayerScripts 创建一个 LocalScript，使用下面的代码。完整示例见 [AsterDemo.client.luau](../examples/AsterDemo.client.luau)。
3. UI 在客户端运行。示例会在面板打开时隐藏聊天和移动控件、给相机添加模糊，关闭时恢复。基础库不负责修改这些游戏设置。

```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
local win = UI.new({Title = "Aster", Name = "Settings", Opacity = .78})
local tab = win:Tab("常规")
local group = tab:Group("操作", "controls", {Collapsible = true})

local sound = group:Toggle({
    Label = "提示音", Flag = "sound", Default = true,
    Changed = function(on)
        win:Notify(on and "提示音已开" or "提示音已关")
    end,
    Keybind = {Label = "提示音快捷键", Flag = "soundKey"},
})
local bind = group:Keybind({Label = "显示或隐藏", WindowToggle = true, Flag = "windowKey"})
local nextTab = win:Tab("更多")
nextTab:Group("外观", "window"):Slider({
    Label = "不透明度", Min = 35, Max = 100, Default = 78, Unit = "%",
    Changed = function(v) win:SetGlass(v / 100) end,
})
```

## 快速查找

[全部标签](screenshots/Aster-Tabs.png) · [控件搜索](screenshots/Aster-Find.png)

点窗口标题栏的放大镜。输入“颜色”可找到主题色和调色控件，输入“图像 相机”这样的多词查询时，结果需同时包含各关键词。按上下键移动，按回车或点击一行定位到目标。定位会展开折叠分组并滚动到该控件，不会执行查到的按钮操作。空白查询优先显示最近访问的 5 个目标，记录只保留在当前窗口。

```lua
group:Toggle({
    Label = "背景虚化", Flag = "blur",
    Keywords = {"模糊", "景深", "blur"},
})
group:Keybind({
    Label = "快速查找", Flag = "searchKey",
    Activated = function() win:OpenSearch() end,
})
local hits = win:Find("景深")
if hits[1] then win:Reveal(hits[1]) end
```

- `win:OpenSearch("初始文字")` 打开查找弹窗，已有其他模态弹窗时不打开。`win:Find(query)` 返回包含 Page、Group、Frame、Label 和 Icon 的结果列表。对标签和页脚操作，Group 为空。
- 搜索范围包括标签名称、分组标题、控件标签、Flag 和 Keywords，不检索文本框中的草稿或值。用 `Keywords` 传单个字符串或数组。控件、页脚动作或分组可设置 `Searchable=false`。已隐藏的控件会从结果中移除。
- 第 3 页可以设置查找快捷键，默认未绑定。第 12 页“窗口不透明度”使用可搜索的长列表，修改后与第 1 页的滑块同步。

## 按键

[按键设置预览](screenshots/Aster-Keys.png)

- `group:Keybind({Label="窗口",WindowToggle=true})` 控制窗口显隐。关闭窗口后仍然能按键重开。也可以点屏幕上方的浮动图标。
- `group:Keybind({Label="声音",Target=sound})` 切换已有布尔控件。用 `Activated=function(key) ... end` 接收独立动作。两种写法都能配合 `Changed` 监听绑定值的变更。
- 默认值是字符串 `"None"`。点键位开始监听，再点同一个键位取消，旧值保留。监听时按 Backspace 或 Delete 清空。切页、隐藏窗口、进入文本框或打开系统菜单会结束监听。
- 仅接收键盘键。触摸、鼠标按键、Esc 和左右方向键不录入。Esc 保留给 Roblox。输入框聚焦、显示模态层或监听按键期间不会触发已绑定操作。同一窗口不能重复占用同一个键。
- 可调用 `bind:Listen()`、`bind:Cancel()`、`bind:Clear()`、`bind:Set("K")`、`bind:Set(Enum.KeyCode.K)`、`bind:Get()`。不支持的键或冲突会返回 `false, 原因`。按键动作使用 InputContext，不拦截游戏自身的输入。尽量避开移动、跳跃等游戏已有按键。

## 主按钮、次要按钮和二级菜单

```lua
local tools = tab:Group("管理", "stack")
tools:Button({
    Label = "保存",
    Activated = function() win:Notify("已保存") end,
    Secondary = {Label = "另存为", Activated = function()
        win:Prompt({
            Title = "另存为", Message = "为这组设置取个名字。", Placeholder = "名称",
            Validate = function(s) return s:match("%S") ~= nil, "请输入名称" end,
            Confirmed = function(s) win:Notify("名称为 " .. s) end,
        })
    end},
})
local menu = {
    {Label = "窗口", Hint = "调整显示状态", Children = {
        {Label = "居中", Activated = function() win:Center() end},
        {Label = "最小化", Activated = function() win:SetMinimized(true) end},
    }},
    {Label = "重置", Danger = true, Activated = function()
        win:Confirm({
            Title = "恢复默认设置？", Message = "本窗口内带 Flag 的控件将恢复初始值。",
            Danger = true, ConfirmText = "重置", Confirmed = function() win:ResetConfig() end,
        })
    end},
}
tools:Button({Label = "更多操作", Variant = "Secondary", Items = menu})
```

- 主按钮加 `Secondary` 显示两个独立按钮。主按钮加 `Items` 显示独立箭头，主按钮没有指定回调时也会打开菜单。两种配置按需选一种。
- 样式为 `Primary`、`Secondary`、`Ghost`、`Danger`。支持 `button:SetLoading(true, "保存中…")` 和 `button:SetLoading(false)`。
- 菜单可直接用 `win:Menu({Title="操作",Items=menu})`，也可用 `group:Submenu(...)`。开关可用 `Settings=menu` 添加独立设置入口。子菜单点左上角箭头返回，点叶子项默认关闭整条菜单。设 `KeepOpen=true` 保留菜单。
- `win:Alert` 为单按钮提示，`win:Confirm` 为双按钮确认，`win:Prompt` 可输入。自定义 `win:Dialog` 支持 `Buttons` 列表，含 1 至 3 个 `{Id,Label,Variant,Activated}`。回调返回 false 保持弹窗，`Dismissible=false` 禁止点外侧关闭。返回的弹窗对象可调用 `:Close()`。自定义内容可传 `ContentHeight` 与 `Render=function(parent, dialog) ... end`。

## 通知

```lua
local item = win:Notify({
    Type = "info", Title = "已切换", Message = "使用当前设置。", Duration = 4,
})
-- item:Close()
-- win:ClearNotifications()
local total, visible = win:NotificationCount()
```

类型为 `success`、`info`、`warning`、`error`。可简写为 `win:Notify("已完成")`。创建窗口时用 `MaxNotifications` 设置 1 到 3 条同屏通知，较小屏幕自动降低上限。等待中的消息显示后才开始计时。用 `win:SetNotificationPosition(true)` 改为右下角，false 恢复右上角。通知用于短消息，长文本建议使用弹窗。

## 输入框

从第 7 页的通知编辑器开始试用。清空标题后点“预览通知”会看到行内校验。填写标题后，选择通知类型、位置和时长，再次预览。

```lua
local title = group:Input({
    Label = "标题", Style = "Stacked", Icon = "type",
    Placeholder = "输入通知标题", MaxLength = 14, Clearable = true,
    Validate = function(value)
        return value:match("%S") ~= nil, "请填写标题"
    end,
    OnInput = function(draft) print("正在编辑", draft) end,
    Changed = function(value, old) print("已提交", value, old) end,
})
local body = group:Input({
    Label = "正文", Icon = "paragraph", MultiLine = true,
    MaxLength = 80, Height = 90, Placeholder = "输入内容",
})
group:Button({Label = "预览", Activated = function()
    if not title:Commit() then title:Focus() return end
    body:Commit()
    win:Notify({Title = title:Get(), Message = body:Get()})
end})
```

- 默认为横排。用 `Style="Stacked"` 把标签放在上方，并显示实时计数。`Counter=false` 隐藏计数，`Clearable=false` 隐藏清空按钮。`MultiLine=true` 自动使用上下布局，可用 `Height` 调整编辑区域高度，最低 66。
- 输入表面、图标、聚焦、清空和错误状态由 Aster 绘制。透明的 Roblox TextBox 处理输入法、光标、选区和粘贴。多行正文可以换行和滚动。单行输入会将连续换行替换为空格。
- `MaxLength` 默认 24，按 Unicode 字素簇计数。编辑中允许超出并标红计数，在失焦或主动提交时截断，避免打断输入法组字。
- `OnInput` 接收编辑中的草稿。`field:Commit()` 执行 `Validate`，成功返回 true，失败返回 false 和错误消息。失败时保留草稿，`field:Get()` 仍为上次提交的值。`Changed` 只在提交值发生改变时触发。代码调用 `:Set()` 会规范长度和换行，跳过交互校验。
- `field:Focus()` 开始输入，`field:Cancel()` 放弃草稿，`field:SetPlaceholder(s)` 设置占位文字，`field:SetError(s)` 设置行内提示，传 nil 清除。通过 `field.TextBox` 读取选区或设置光标。

## 下拉菜单与多选

[单选下拉框](screenshots/Aster-Dropdown.png) · [搜索下拉框](screenshots/Aster-Search.png) · [多选下拉框](screenshots/Aster-MultiSelect.png)

```lua
local kind = group:Dropdown({
    Label = "通知类型", Options = {"成功", "提示", "错误"},
    Icons = {["成功"]="check", ["提示"]="info", ["错误"]="close"},
    Colors = {["成功"]=Color3.fromHex("367A65"), ["错误"]=Color3.fromHex("A85756")},
})
local channels = group:MultiSelect({
    Label = "接收范围", Options = {"队伍", "好友", "公会"},
    Default = {"队伍"}, SearchPlaceholder = "搜索接收范围",
    Changed = function(values) print(table.concat(values, "、")) end,
})
channels:SetOptions({"队伍", "公会", "全部"})
```

- `Options` 是非空字符串数组，名称需唯一。可按名称提供 `Icons` 或 `Colors`。只有颜色时渲染色点。单选点击即提交，多选点击“确定”才提交。“清空”只清除本次勾选，取消、点击菜单外部或切页均丢弃未确认的选择。
- 单选达到 7 项时自动显示搜索框。多选默认带搜索。用 `Search=true` 强制开启或 `Search=false` 关闭。搜索匹配文字片段，忽略首尾空格及英文字母大小写。上下方向键移动，回车选择当前项，Esc 收起菜单。Roblox 也可能响应 Esc 打开系统菜单。
- `:Open()` 返回能否展开，`:IsOpen()` 查询状态，`:Close()` 收起并放弃草稿。控件隐藏、禁用、窗口最小化、切到别的页面或显示弹窗时无法展开。
- `:SetOptions(list)` 会关闭当前菜单，保留仍有效的值和默认值。已删除的单选项回退到首项，多选移除失效项。菜单依据安全区向上或向下展开，空间不足时居中，长列表可滚动。

- `group:Dropdown({Multi=true, ...})` 和 `group:MultiSelect({...})` 都可创建多选下拉框。设置 `MaxSelected` 限制最多选中几项。搜索后“全选”和“取消全选”只操作当前匹配项。达到上限时停止添加。“清空”作用于整个草稿，点击“确定”才提交。
- 收起时最多显示两个标签，剩余数量显示在标签后。点击标签文字展开菜单，点击叉号立即移除这一项。调用 `:ToggleOption(name)` 可切换单项，成功返回 true，达到上限或名称无效时返回 false。`:Clear()` 立即清空已提交的选项。

超过 32 项的下拉列表会复用可见行及附近几行。可用方向键逐项移动，PageUp、PageDown 逐屏移动。搜索、全选和已选项仍按完整数据处理。自定义脚本请调用控件的公共方法，不要依赖某个选项的 GUI 实例一直存在。

## 数值与开关

```lua
local opacity = group:Slider({
    Label = "透明度", Min = 0, Max = 100, Step = 0.5,
    Default = 60, Unit = "%", Ticks = 5,
    Changed = function(value) print(value) end,
    DragEnded = function(value, previous) print(previous, value) end,
})
local range = group:RangeSlider({
    Label = "可调范围", Min = 0, Max = 100,
    MinGap = 1, Default = {10, 90}, Flag = "bounds",
    Changed = function(pair) opacity:SetRange(pair[1], pair[2]) end,
})
local pair = range:Get()
opacity:SetRange(pair[1], pair[2])
local step = group:Stepper({Label="数量", Min=1, Max=20, Step=1, Default=5})
local shadow = group:Toggle({
    Label = "窗口投影", Default = true,
    Changed = function(on) win:SetShadow(on) end,
})
```

- 单滑块、区间滑块和步进器支持 `:SetRange(min, max, step)`。省略 step 会保留原步长。点数值框可精确输入，回车或失焦时提交。数值会对齐步长并限制在范围内，无法解析的文本会恢复成当前值。
- `Slider` 返回数字，`RangeSlider` 返回按从小到大排列的两个数字。可以拖动任一端点，也能分别输入数值。`MinGap` 设置两端最小间距，默认 0。`Ticks` 指定等分刻度数量，最多 24 段。`Color` 允许单独设置轨道强调色。
- `Changed` 在值变化时执行，`DragEnded` 只在拖动结束后执行。调用 `range:Increment(delta, 2)` 调整上限，索引为 1 时调整下限。`slider:Increment()` 和 `step:Increment()` 默认增加一个步长。长按步进器的加减按钮可连续调整，设置 `Repeat=false` 关闭长按。
- 开关支持点按整行、拖动滑钮和调用 `shadow:Toggle()`。关闭过渡动画可调用 `win:SetMotion(false)`，恢复使用 `win:SetMotion(true)`。示例的第 3 页提供这个开关。

## 调色盘

```lua
local picker = group:ColorPicker({
    Label = "主题色", Default = Color3.fromHex("467B76"), Flag = "accent",
    Presets = {Color3.fromHex("467B76"), Color3.fromHex("547495")},
    Preview = function(color) print("试色", color:ToHex()) end,
    Cancelled = function(original) print("取消", original:ToHex()) end,
    Changed = function(color) win:SetAccent(color) end,
})
```

在饱和度与明度色板上拖动圆环，或拖动下方色相条。点原色上的回转箭头可撤销本次试色。支持带或不带井号的三位、六位 HEX，RGB 通道接受 0 到 255 的整数。非法输入会标红并阻止确认。最近用色在同一窗口中共享，最多保存六个，关闭窗口实例后清除。

`picker:Open()` 返回调色弹窗。可用 `dialog:GetDraft()` 读取试色，`dialog:TryApply()` 尝试确认。调用 `picker:Close()` 取消，`picker:IsOpen()` 查询状态。只有确认后的颜色会写入控件并进入最近用色。若在 Preview 中自行改变场景，可在 Cancelled 中还原。第 1 页直接更新主题，第 8 页可通过三条 RGB 滑块微调后再应用。

## 组件速查

| 接口 | 主要参数与返回值 |
| --- | --- |
| `win:Tab(title)` | 返回页面。使用 `page:Select()`、`win:SelectTab(12)`、`win:ShowTabs()`。 |
| `page:Group(title, icon, opts)` | 桌面双列，竖屏单列。支持 `Collapsible`、`Collapsed`、`group:Collapse(bool)`。 |
| `page:Custom(height)` | 返回可放置自定义内容的 Frame。 |
| `page:Actions(list)` | 页脚左右两个操作，右侧按钮设置 `Primary=true`。 |
| `Toggle`、`Checkbox` | 布尔值。Toggle 支持内联 Keybind 与 Settings。 |
| `Slider`、`Stepper` | 数值，支持 Min、Max、Step。均可精确输入。Slider 支持 Unit 和 Ticks，Stepper 支持长按。 |
| `RangeSlider` | 区间数组，支持 MinGap 和两个可编辑的端点。 |
| `Progress` | 通过 Set 更新 0 到 100 的完成度。 |
| `Dropdown`、`Radio`、`Segmented` | Options 为非空字符串数组，返回选中项。Dropdown 传 Search=true 启用搜索。 |
| `MultiSelect` | 默认值、返回值都是数组。带搜索，点击确定才提交。单选下拉和多选均支持 SetOptions。 |
| `Input` | 字符串，失焦提交。支持单行、多行、计数、清空、草稿与校验。 |
| `Colors`、`ColorPicker` | 返回 Color3。前者提供一组色板，后者支持 HSV 拖动、RGB、HEX、试色与最近用色。 |
| `Summary` | 带图标色块的摘要行。指定 Label、Text、Color、Icon，后续用 `:Set(title, description, color)` 更新。 |
| `Value`、`Paragraph`、`Divider` | Value 返回 TextLabel，直接更新 Text。Paragraph 用 Set 更新正文。Divider 直接传分隔文字。 |

除特别说明外，组件挂在 Group 上，传入包含 `Label` 的参数表。值控件用 `Default` 初始化，用 `Changed=function(value, previous) ... end` 接收变化。支持 `:Get()`、`:Set(v)`、`:Set(v,true)` 静默设置、`:Reset()`、`:SetVisible(bool)`、`:SetEnabled(bool)`。初始值不会触发 Changed。

## 配置、预设与清理

第 10 页左侧有三个会话内预设位置，保存主题色、窗口透明度、窗口投影、背景色调、模糊强度和背景虚化。覆盖已有预设前会请求确认。右侧可以导出和导入当前窗口中带 Flag 的设置。导出的文本不包含三个预设槽本身。示例没有连接服务器存储，跨会话需要把文本保存在本地。

```lua
win:ConfigDialog("Export") -- 选中后复制
-- 从另一个按钮调用 win:ConfigDialog("Import")
local pretty = win:ExportConfig(true)
local ok, changes, matched = win:PreviewConfig(pretty)
if ok then
    print("匹配项", matched, "改变项", #changes)
    for _, change in ipairs(changes) do
        print(change.Page, change.Label, change.Before, change.After)
    end
else
    warn(changes)
end
```

- 给需要导出的控件设置唯一的字符串 Flag。用 `win:GetControl(flag)` 获取对应控件。代码调用 `win:ExportConfig()` 返回紧凑 JSON，传 true 返回分行文本。颜色使用 #RRGGBB，多选和区间滑块使用数组。
- `win:PreviewConfig(json)` 检查类型、值范围、输入校验与快捷键冲突，返回是否成功、更改数组和匹配数。每项包含 Flag、Page、Label、Before、After。无效时返回 false 和错误原因。未知字段会被忽略，没有匹配字段时报错。自定义 Validate 应只负责检查值。
- `win:ImportConfig(json, silent)` 直接应用通过检查的配置。若希望先让玩家核对差异，可用 `win:ConfigDialog("Import", {Text=json, Applied=function(n) print(n) end})`。检查后可返回原稿继续编辑，确认后才写入。
- `win:UndoConfig()`、`win:RedoConfig()` 分别撤销和重做配置导入。两者都支持传 true 静默执行。用 `win:ConfigHistory()` 获取可撤销和重做的次数。最多保留 15 次有实际改动的导入。后续手动编辑了同一字段时，撤销或重做会返回 false 并保留当前值。其他字段的编辑不受影响。新导入会清除旧的重做记录。
- `win:Prompt` 可传 `AutoFocus=true` 自动定位到输入框。默认按钮的非危险操作可按回车提交，`SubmitOnEnter=false` 关闭此行为。自定义按钮请用弹窗的 `:Activate(id)` 触发。禁用、忙碌、隐藏或已关闭的弹窗操作会返回 false。
- 换项目时只需复制 AsterUI 模块。用 `win:Destroy()` 删除窗口、通知和相关连接。

## 回归测试

[示例工程](../examples/AsterDemo.rbxl) 的 ReplicatedStorage 已包含 [AsterTests](../tests/AsterTests.luau)，默认不运行。进入 Studio 的 Play 模式后，在客户端命令栏运行以下代码。测试会创建临时窗口，执行时请先结束正在进行的编辑。

```lua
local r = game:GetService("ReplicatedStorage")
local run = require(r.AsterTests)
print("通过检查数", run(require(r.AsterUI)))
```

v1.3 预期返回 380。涵盖标签导航、通知队列、按键绑定、弹窗、配置和表单状态。模块仅供测试，游戏接入时只需复制 AsterUI。
