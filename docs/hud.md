# 悬浮组件与富文本

隐藏窗口后，轻点 Aster 浮标就能重新打开。按住拖动可调整位置，移动超过 6 像素后松手不会打开窗口。最小化会保留可拖动的标题栏，同时关闭整屏底色和弹窗遮罩。若项目另外创建了模糊效果，可按本页末尾的示例同步。

![Studio 中隐藏窗口后，左侧显示浮标和四个快捷键，右侧显示水印和快捷按钮](screenshots/Aster-HUD.jpg)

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
    Title = 'Aster <font color="rgb(65,132,124)">UI</font>',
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

拖动水印任意位置即可移动。`win:Watermarker()` 和 `win:Watermark()` 是同一个接口。

| 参数 | 用法 |
| --- | --- |
| `Title` | 默认使用窗口标题。可调用 `watermark:SetTitle(text)` 更新 |
| `User` | 默认显示本地玩家的显示名。可以传入固定文本或设为 `false` |
| `FPS`、`Ping`、`Time` | 分别控制帧率、网络往返延迟和时钟，默认开启。窄屏优先保留标题和帧率 |
| `Theme` | 默认浅色，传入 `"Dark"` 使用深色。快捷按钮和磨砂样式的快捷键面板也支持 |

隐藏水印或销毁窗口后会断开采样连接。水印截图使用自定义名称 Studio。

## 快捷键面板

![Hotkeys 面板在 Studio 中显示开关状态和数值](screenshots/Aster-Hotkeys.png)

`win:Hotkeys()` 默认使用图中的分块样式。拖动标题可以移动，拖到屏幕右半边后，图标和名称会左右换位。点标题折叠或展开，点某一行会触发它的按键操作。

默认只显示已绑定且当前生效的项目。开关打开时显示开关图标，独立操作触发后短暂显示键名。行按名称显示宽度从大到小排序，列表为空时连同标题一起隐藏。未设置按键时，请先在窗口里绑定再打开对应开关。

### 在方块中显示数值

```luau
local light = group:Toggle({Label = "补光", Default = true})
local key = group:Keybind({
    Label = "切换补光", Target = light,
    HotkeyLabel = "补光", HotkeyValue = 100,
})
key:SetHotkeyValue(80)
key:SetHotkeyValue(nil) -- 恢复开关图标
```

`HotkeyLabel` 单独设置面板里的名称，省略时跟随按键控件的标签。给 `HotkeyValue` 传入数字或短文本可以替换图标，不会改变绑定的按键。长文字会缩小以适应方块。

| 面板选项 | 行为 |
| --- | --- |
| `Scale` | 默认 1，标题和行高 56，间距 12。用 `Scale = 0.65` 缩小整个面板。窄屏自动缩放 |
| `Width` | 限制分块样式的最大显示宽度。默认随最长一行变化 |
| `OnlyActive = false` | 同时保留未生效的已绑定项。关闭的开关只显示名称 |
| `ShowKeys = true` | 方块显示绑定键名。指定了 `HotkeyValue` 时优先显示该值 |
| `ShowUnbound = true` | 也显示未分配的项目。若同时指定 `OnlyActive = true`，则仍按生效状态筛选 |
| `MaxRows` | 限制可见行数，超出后滚动。默认按可用高度计算 |
| `Collapsed = true` | 初始折叠。运行时调用 `keys:SetCollapsed(false)` 展开 |
| `Style = "Glass"` | 使用本页顶部的磨砂卡片，可搭配 `Theme = "Dark"`。默认最多显示 6 行 |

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

位置以安全区左上角为起点。横屏和竖屏分别记住拖动位置，仅在当前窗口存活期间保留。各组件可以调用 `:Destroy()` 单独销毁。`win:ResetHUD()` 恢复所有悬浮组件的默认位置。

## 富文本

![编辑水印标题时能修改原始标签，输入框失焦后显示渲染结果](screenshots/Aster-RichText.jpg)

标题、标签、控件文字、选项、通知、弹窗和悬浮组件支持 Roblox 富文本。用单引号包住 Luau 字符串，标签属性里就能直接写双引号。

```luau
local color = '<font color="rgb(255,255,255)">xxxx</font>'
group:Button({Label = color, Variant = "Primary"})
group:Paragraph({
    Label = "<b>当前状态</b>",
    Text = '主题已切换为 <font color="#467B76">晨雾</font>',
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
