---
description: 设置可拖动的快捷键面板、快捷按钮和浮标，分别保存横竖屏位置。
---

# 悬浮组件与富文本

隐藏窗口后，轻点 Aster 浮标就能重新打开。按住拖动可调整位置，移动超过 6 像素后松手不会打开窗口。最小化会保留可拖动的标题栏，同时关闭整屏底色和弹窗遮罩。若项目另外创建了模糊效果，可按本页末尾的示例同步。

![Studio 中隐藏窗口后，左侧显示浮标和快捷键面板，右侧显示水印和快捷按钮](screenshots/Aster-HUD.jpg)

## 快速接入

下面的代码接在导入模块得到 `ui` 后面。示例按键默认均为 `None`，截图中的键位是手动设置的。

```luau
local win = ui.new({Title = "Aster"})
local page = win:Tab("快捷操作")
local group = page:Group("窗口", "key")

local shadow = group:Toggle({
    Label = "窗口阴影", Flag = "shadow", Default = true,
    Changed = function(v) win:SetShadow(v) end,
    Keybind = {Label = "窗口阴影", Flag = "shadowKey"},
})
group:Keybind({Label = "显示窗口", WindowToggle = true, Flag = "windowKey"})

local watermark = win:Watermark({
    Title = 'Aster <font color="rgb(33,85,245)">UI</font>',
    User = true, FPS = true, Ping = true, Time = true,
})
local keys = win:Hotkeys({Style = "Glass", ShowUnbound = true, MaxRows = 5})
local shortcut = win:QuickButton({Label = "窗口阴影", Icon = "stack", Target = shadow})
group:Button({
    Label = "预览悬浮组件",
    Activated = function() win:SetVisible(false) end,
})
```

也可以给 `ui.new` 传入 `Watermark = true` 和 `Hotkeys = true`，或分别传入选项表。旧项目不会自动多出这些组件。每个窗口只有一个水印和一个快捷键面板，再次创建会替换原组件。快捷按钮可以创建多个。

## 水印

[水印指南](watermark.md)介绍字段选择、深色主题、紧凑模式和运行时调整。用 `watermark:SetFields({Time = false})` 可以只隐藏时钟，保留玩家名称、帧率和延迟。

## 快捷键面板

![Hotkeys 面板在 Studio 中显示开关状态和数值](screenshots/Aster-Hotkeys.jpg)

`win:Hotkeys()` 默认使用图中的分块样式。拖动标题可以移动，面板中心越过屏幕中线时，图标和名称左右换位。松手后，右侧面板会保持与屏幕右边缘的距离，最长一行消失时也不会跳位。点标题可折叠或展开，点某一行会触发对应操作。

默认只显示已绑定且当前生效的项目。开关打开时显示开关图标，独立操作触发后短暂显示键名。行按名称显示宽度从大到小排序，列表为空时连同标题一起隐藏。未设置按键时，请先在窗口里绑定再打开对应开关。

### 让数值跟随滑块

把这段代码接在本页的快速接入示例后。第一行将磨砂面板替换为分块面板。给「切换补光」绑定按键，拖动亮度滑块，方块中的数字会跟着变化。

```luau
keys = win:Hotkeys()
local level = group:Slider({Label = "亮度", Min = 0, Max = 100, Default = 100})
local light = group:Toggle({Label = "补光", Default = true})
local key = group:Keybind({
    Label = "切换补光", Target = light,
    HotkeyLabel = "补光", HotkeyValue = level,
})
```

`HotkeyValue` 可以是数字、短文本，或同一窗口中返回数字或字符串的控件。滑块、进度条、输入框都能直接使用。导入配置和静默更新也会刷新显示，原控件的 `Changed` 回调保持不变。

- `key:SetHotkeyValue(80)` 改用固定数字。传入另一个控件即可切换来源，传入 `nil` 恢复图标或键名。
- `key:SetHotkeyLabel("灯光")` 只修改面板名称。传入 `nil` 后重新跟随控件标签。

### 运行时调整

磨砂面板显示键帽、操作名称和模式。设为 `ShowMode = false` 可压缩行高。按住模式的快捷键支持直接按住悬浮行，松开后恢复。未绑定的条目只用于展示。

![磨砂快捷键面板展示切换、单次和按住模式](screenshots/Aster-Hotkeys-Glass.jpg)

```luau
local glass = win:Hotkeys({Style = "Glass", Theme = "Light", ShowMode = true})
glass:SetShowUnbound(true):SetMaxRows(5):SetOnlyActive(false)
```

分块面板保留原来的布局和按名称宽度排序。以下代码接在分块面板的创建示例之后运行。

```luau
keys:SetScale(0.75)
keys:SetOnlyActive(false)
keys:SetShowKeys(true)
keys:SetMaxRows(5)
```

调整时会保留当前拖动位置。用 `keys:SetMaxRows(nil)` 恢复按屏幕高度计算。滚动后，如果上方的项目被移除，面板会尽量保持当前首行的位置。

长键名独占一行，`RightControl` 显示为 `RCtrl`，`KeypadSeven` 显示为 `Num7`。`key:Get()` 仍返回原始键名。开关图标和短数字保留方形底块。自定义数值优先于键名。

![包含 12 个绑定的面板，一次显示 5 行](screenshots/Aster-Hotkeys-List.jpg)

![面板在右侧显示快捷键和数值](screenshots/Aster-Hotkeys-Right.jpg)

![收起窗口后的 Hotkeys、水印与屏幕快捷键](screenshots/Aster-PocketHUD.jpg)

### 创建选项

| 面板选项 | 行为 |
| --- | --- |
| `Scale` | 触屏或小屏默认 0.44，其余默认 0.56。`Compact = false` 使用 1，可设置 0.3 到 3。原始行高 56，间距 12。空间不足时会自动缩小 |
| `Width` | 限制分块样式的最大显示宽度。默认随最长一行变化 |
| `OnlyActive = false` | 同时保留未生效的已绑定项。关闭的开关只显示名称 |
| `ShowKeys = true` | 方块显示绑定键名。指定了 `HotkeyValue` 时优先显示该值 |
| `ShowUnbound = true` | 也显示未分配的项目。若同时指定 `OnlyActive = true`，则仍按生效状态筛选 |
| `MaxRows` | 限制可见行数，超出后滚动。分块样式触屏或小屏默认最多 3 行，其他屏幕最多 5 行，空间不足继续缩减 |
| `Collapsed = true` | 初始折叠。运行时调用 `keys:SetCollapsed(false)` 展开 |
| `Style = "Glass"` | 使用本页顶部的磨砂卡片，可搭配 `Theme = "Dark"`。默认最多显示 4 行。`ShowMode = true` 显示模式，`Compact = false` 恢复 6 行和模式说明 |

在单个 `Keybind` 上设置 `ShowInHotkeys = false` 可隐藏该项。窗口显隐键默认不在活动列表中显示，可用 `ShowInHotkeys = true` 加入。详见[按键绑定](keybinds.md)。

## 快捷按钮和位置

`QuickButton` 可用 `Target` 关联当前窗口的布尔控件，也可以通过 `Activated = function(button) ... end` 处理单次操作。省略 `Label` 时显示图标按钮。拖动按钮不会执行操作。

水印、快捷键面板和快捷按钮均支持 `Visible`、`Position`、`AutoHide`。默认在遮挡展开的主窗口时暂时隐藏，最小化或关闭主窗口后重新显示。设为 `AutoHide = false` 可保持显示。

```luau
win:SetLauncherPosition(UDim2.fromOffset(24, 80))
keys:SetPosition(UDim2.fromOffset(24, 150))
local position = keys:GetPosition()
shortcut:SetVisible(false)
shortcut:SetVisible(true)
keys:ResetPosition()
win:ResetHUD()
```

位置以安全区左上角为起点。横屏和竖屏分别记住拖动位置。各组件可以调用 `:Destroy()` 单独销毁。`win:ResetHUD()` 清除所有悬浮组件的自定义位置。

## 保存布局

默认情况下，位置只在当前窗口存活期间保留。要把布局写入 [JSON 配置](configuration.md)，创建组件时为每一项指定独立的字段名。以下示例从已导入的 `ui` 开始。

```luau
local win = ui.new({Title = "Aster", LauncherLayoutFlag = "launcherLayout"})
local watermark = win:Watermark({LayoutFlag = "watermarkLayout"})
local keys = win:Hotkeys({LayoutFlag = "keysLayout", MaxRows = 5})
local group = win:Tab("设置"):Group("外观")
local shadow = group:Toggle({
    Label = "窗口阴影", Default = true, Flag = "shadow",
    Changed = function(v) win:SetShadow(v) end,
})
group:Keybind({Label = "窗口阴影", Target = shadow, Flag = "shadowKey"})
win:QuickButton({Label = "阴影", Target = shadow, LayoutFlag = "shadowButtonLayout"})
```

`win:ExportConfig()` 会包含每个组件的初始定位和横竖屏拖动位置。快捷键面板还会记录折叠状态。重新创建同名字段后，调用 `win:ImportConfig(json)` 即可恢复。未指定的组件和没有布局字段的旧配置沿用原有行为。

- `LayoutFlag`、`LauncherLayoutFlag` 和普通控件的 `Flag` 共用同一窗口的字段名，不能重复。
- 位置、折叠状态随布局保存。若要同时保存缩放、可见行数和显示模式，可给控制这些选项的滑块、步进器或开关设置 `Flag`。
- 配置预览、撤销、重做和恢复默认值都支持布局。导入后再手动拖动同一组件时，撤销会保留新位置并返回冲突提示。
- 库不会自动写文件或上传配置。跨会话使用时需保存导出的 JSON。

## 富文本

![输入框失焦后显示彩色水印标题，旁边预览粗体、斜体和下划线](screenshots/Aster-RichText.jpg)

标题、标签、控件文字、选项、通知、弹窗和悬浮组件支持 Roblox 富文本。用单引号包住 Luau 字符串，标签属性里就能直接写双引号。

```luau
local color = '<font color="rgb(255,255,255)">xxxx</font>'
group:Button({Label = color, Variant = "Primary"})
group:Paragraph({
    Label = "<b>当前状态</b>",
    Text = '主题已切换为 <font color="#2155F5">晨雾</font>',
})
local input = group:Input({
    Label = "标题", Default = color, MaxLength = 12, Style = "Stacked",
})
win:Notify({Title = "设置", Message = '<font color="#367A65">保存成功</font>'})
```

搜索按可见文字匹配。输入框聚焦时编辑原始字符串，失焦后显示格式。字数上限按可见字符计算，`:Get()` 和配置导出保留标签。对代码或其他需要按原文编辑的内容，可在 `Input` 上设置 `RichText = false`。配置导入导出窗口中的 JSON 始终按原文显示。

用 `ui.Escape(text)` 把普通字符串中的尖括号和 & 转义后再拼到富文本里。用 `ui.PlainText(text)` 取得去掉样式的文本。

## 自定义背景虚化

库只控制自己的背景。若项目有单独的模糊效果，将它与 `win.backGui.Enabled` 同步，就能在收起窗口时恢复清晰画面。

```luau
local blur = Instance.new("BlurEffect")
blur.Size = 14
blur.Parent = workspace.CurrentCamera
local function syncBlur()
    blur.Enabled = win.backGui.Enabled
end
win.backGui:GetPropertyChangedSignal("Enabled"):Connect(syncBlur)
win.gui.Destroying:Connect(function() blur:Destroy() end)
syncBlur()
```
