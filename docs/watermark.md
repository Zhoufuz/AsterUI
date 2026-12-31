---
description: 为水印设置样式、动效和自定义字段，指定手机上优先保留的信息。
---

# 水印

![Studio 中的浅色水印、深色区域状态条和极简模式水印](screenshots/Aster-Watermark-Motion.jpg)

## 创建和预览

将这段代码接在[创建设置面板](guide.md#创建设置面板)之后。点「查看水印」隐藏窗口，拖动水印可以改变位置。点浮标回到面板。

```luau
local mark = win:Watermark({
    Title = 'Aster <font color="#2155F5">UI</font>',
    LayoutFlag = "watermarkLayout",
    TimeFormat = "Seconds",
    Duration = 0.26,
})

group:Button({
    Label = "查看水印",
    Activated = function()
        win:SetVisible(false)
    end,
})
```

默认按可用宽度和优先级显示玩家名称、帧率、延迟和本地时间。用 `User = "Studio"` 固定显示名称，或传 `User = false` 隐藏名称。每个窗口只有一个水印。再次调用 `win:Watermark()` 会替换旧实例。旧名称 `win:Watermarker()` 仍然有效。

## 自定义内容与顺序

下面的代码把水印改成上图中间的深色样式。区域名称由你的脚本提供。切换区域后调用 `mark:SetField("Zone", "Paris")` 即可更新。

```luau
mark:Configure({
    Title = "Aurora",
    Theme = "Dark",
    Logo = "cube",
    Height = 48,
    Radius = 17,
    Accent = Color3.fromHex("7349FF"),
    Order = {"Zone", "FPS", "Time"},
    Fields = {
        Zone = {
            Text = "Tokyo", Icon = "compass", Width = 94, Priority = 95,
            Color = Color3.fromHex("A9F5DA"),
            IconColor = Color3.fromHex("59DCB9"),
            Background = Color3.fromHex("13424A"),
        },
        FPS = {Suffix = " fps", Color = Color3.fromHex("DED8FF")},
    },
})
```

- `Order` 决定从左到右显示哪些字段。未列入的字段保留配置。用 `mark:SetOrder({})` 恢复 `User`、`FPS`、`Ping`、`Time` 和按名称排列的自定义字段。
- `Priority` 决定窄屏优先保留谁。数值越大越优先，同分时靠前的字段优先。默认帧率为 100、延迟为 80、自定义字段为 70、玩家名称为 60、时间为 40。
- `Width` 可固定为 32 到 640，包含图标和内边距。默认根据内容估算。帧率与延迟预留固定宽度，数值更新时其他字段保持原位。
- 单个字段可配置 `Text`、`Icon`、`Prefix`、`Suffix`、`Visible`、`Chip`、`Color`、`IconColor` 和 `Background`。内置字段设置 `Text` 后显示固定值，传 `Text = false` 恢复实时内容。

## 动画与更新

显示时水印滑入并淡入。增减字段时底板跟随内容伸缩，保留的字段移动到新位置。数值改变时旧值向上淡出，新值从下方进入。

```luau
mark:Configure({Motion = true, Duration = 0.32, Interval = 1})
mark:SetOrder({"FPS", "Zone", "Time"})
mark:SetField("Zone", "Paris")

group:Toggle({
    Label = "数值滚动",
    Default = true,
    Changed = function(on)
        mark:Configure({AnimateValues = on})
    end,
})
```

| 选项 | 默认值 | 作用 |
| --- | --- | --- |
| `Motion` | `true` | `mark:SetMotion(false)` 单独关闭水印动效。`win:SetMotion(false)` 关闭整个窗口的动效 |
| `Duration` | 0.26 秒 | 显隐和布局过渡的基准时长，范围 0 到 1 秒。0 表示立即完成 |
| `AnimateValues` | `true` | 只控制字段文本更新时的滚动 |
| `Interval` | 0.75 秒 | 帧率、延迟和时间的刷新间隔，范围 0.25 到 15 秒。水印隐藏或没有实时字段时停止采样 |
| `TimeFormat` | `Short` | `Short` 显示时分，`Seconds` 加上秒，`Twelve` 使用 12 小时制 |

## 外观

`mark:Configure(options)` 只修改传入的选项。`mark:GetOptions()` 返回当前配置的副本。

| 选项 | 设置方法 |
| --- | --- |
| `Theme`、`Style` | `Light` 或 `Dark`。可搭配 `Glass` 渐变、`Solid` 纯色、`Minimal` 极简底板 |
| `Title`、`Logo` | 标题支持[富文本](hud.md#富文本)。标志可用内置图标名、数值图片 ID、`true` 恢复默认或 `false` 隐藏 |
| `ShowTitle`、`Icons`、`Divider`、`Border` | 分别开关标题、字段图标、分隔线、描边 |
| `Accent`、`Background`、`ChipColor`、`BorderColor` | 设置强调色、底板、字段底色和描边。颜色传 `Color3`，传 `false` 恢复默认 |
| `TextColor`、`MutedColor` | 标题和正文字色、辅助图标及分隔线颜色 |
| `Opacity`、`Radius`、`Gap` | 底板不透明度 0 到 1，圆角 0 到 36，字段间距 0 到 20 |
| `Height`、`MaxWidth` | 高度 30 到 72，宽度上限 80 到 4096。调用 `mark:SetMaxWidth(nil)` 恢复默认宽度策略 |
| `TitleSize`、`TextSize`、`IconSize`、`TitleWidth` | 标题字号 12 到 28，正文字号 11 到 22，图标尺寸 10 到 26，标题宽度上限 32 到 420 |

```luau
mark:SetTheme("Light"):SetTitle("Studio")
mark:SetFields({User = "Studio", Ping = true, Time = false})
mark:SetOrder({"User", "FPS", "Ping"})
mark:SetCompact(true):SetMaxWidth(320)
```

## 手机与位置

默认紧凑高度 32，宽度上限为 264，小屏上限为 192。设 `Compact = false` 恢复常规高度 44 和可用宽度，显式设置 `Height` 时优先使用指定高度。空间恢复后，因宽度不足隐藏的字段会自动回来。

![竖屏下保留名称、帧率和延迟](screenshots/Aster-HUD-Phone.jpg)

- `Anchor` 默认为 `TopRight`，也可指定 `TopLeft`、`BottomLeft` 或 `BottomRight`。`Margin` 默认 12，范围 4 到 80。
- `mark:SetPosition(UDim2.fromOffset(24, 80))` 指定左上角坐标。`mark:GetPosition()` 读取位置，`mark:ResetPosition()` 清除手动位置并回到锚点。`Draggable = false` 禁用拖动。
- 默认与展开的窗口重叠时暂时隐藏。传 `AutoHide = false` 允许重叠。`mark:SetVisible(false)` 手动隐藏，`mark:Destroy()` 移除水印并停止采样。
- 横屏和竖屏分别保存拖动位置。创建时指定唯一的 `LayoutFlag` 后，位置会进入[导出的配置](configuration.md)。要保存字段开关，请给对应的控件设置独立的 `Flag`。
