---
description: 在一行内显示品牌、玩家、帧率、延迟和时间。支持运行时增减字段。
---

# 水印

![同一个品牌标志，分别使用浅色、深色和紧凑显示](screenshots/Aster-Watermark.jpg)

## 创建和预览

把下面的代码接在[创建设置面板](guide.md#创建设置面板)之后。运行后点「查看水印」隐藏主窗口，拖动水印可改变位置。点 Aster 浮标回到面板。

```luau
local mark = win:Watermark({
    Title = 'Aster <font color="#2155F5">UI</font>',
    User = true,
    FPS = true,
    Ping = true,
    Time = true,
    LayoutFlag = "watermarkLayout",
})

group:Button({
    Label = "查看水印",
    Activated = function()
        win:SetVisible(false)
    end,
})
```

每个窗口只有一个水印。再次调用会销毁旧实例并返回新实例，请保留新的返回值。旧写法 `win:Watermarker(options)` 继续可用。也可以在创建窗口时传入 `Watermark = true` 或选项表。

## 选择显示内容

| 选项 | 默认值 | 作用 |
| --- | --- | --- |
| `Title` | 窗口标题 | 支持[富文本](hud.md#富文本)。标题过长时按可用空间截断 |
| `User` | `true` | 显示本地玩家的显示名。传字符串可使用固定名称，传 `false` 则隐藏 |
| `FPS` | `true` | 显示最近一段时间内的平均帧率 |
| `Ping` | `true` | 显示网络延迟，单位为毫秒 |
| `Time` | `true` | 以 24 小时制显示本地时间 |
| `Theme` | 浅色 | 传 `"Dark"` 使用深色底板，品牌色跟随窗口 |
| `Compact` | `false` | 主动使用 36 像素高的紧凑布局，常规高度为 44 |
| `MaxWidth` | 随安全区调整 | 限制总宽度，最小可设置为 80 |
| `Visible`、`AutoHide` | `true` | 初始可见。与展开的主窗口重叠时自动隐藏 |

帧率和延迟各占固定宽度，数值变化不会带动整条水印移动。水印隐藏或没有可见的动态字段时停止采样。

## 运行时调整

以下开关只改变指定字段，其他字段保持原样。要切换主题，请重新创建水印并更新 `mark`。

```luau
group:Toggle({
    Label = "显示时间",
    Default = true,
    Changed = function(on)
        mark:SetFields({Time = on})
    end,
})

mark:SetTitle("Aster")
mark:SetFields({User = "Studio", Ping = true})
mark:SetCompact(true):SetMaxWidth(320)
```

调用 `mark:SetMaxWidth(nil)` 可取消宽度上限。`mark:SetCompact(false)` 恢复按屏幕宽度选择密度。`mark:SetVisible(false)` 暂时隐藏，`mark:Destroy()` 移除水印并释放采样连接。

## 手机与位置

可用宽度不足 460 时自动切到紧凑布局。标题占位后，按帧率、延迟、用户名、时钟的顺序尝试放入各字段。空间恢复后，启用的字段会重新出现。

![竖屏下保留名称、帧率和延迟，时钟因宽度不足自动隐藏](screenshots/Aster-HUD-Phone.jpg)

初始位置在安全区右上角。`mark:SetPosition(UDim2.fromOffset(24, 80))` 可指定左上角坐标，`mark:GetPosition()` 读取当前位置，`mark:ResetPosition()` 恢复默认位置。

拖到右侧后，修改标题或开关字段会尽量保留右侧边距。横屏和竖屏分别保存拖动位置。指定独立的 `LayoutFlag` 后，位置会进入[导出的配置](configuration.md)。如要保留字段开关本身，请为相应控件设置独立的 `Flag`。
