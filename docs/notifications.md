---
description: 自定义通知主题、停靠位置、任务进度、操作按钮和队列计时。
---

# 通知队列

![同一组通知的浅色和深色外观，包含同步进度和两个操作按钮](screenshots/Aster-Notifications.jpg)

## 发送通知

接在[快速接入](guide.md)创建的窗口后。简写 `win:Notify("设置已保存")` 使用成功图标，文字显示在正文。只显示一行时传入 `Title` 即可。

```luau
local item = win:Notify({
    Type = "success",
    Title = "配置已保存",
    Message = "已将当前设置保存到「日常」。",
    Duration = 4,
})
```

## 统一样式与位置

在 `ui.new` 中传入 `Notifications`，或用 `win:SetNotifications` 更新窗口里的现有通知和后续通知。单条通知可以覆盖自己的外观和行为。布局选项由整个队列共享。

```luau
win:SetNotifications({
    Position = "BottomRight", Width = 332, Margin = 14, Gap = 10,
    MaxVisible = 3, Theme = "Dark", Radius = 16,
    PauseOnHover = true, Duration = 4,
})
```

| 布局选项 | 默认值 | 说明 |
| --- | --- | --- |
| `Position` | `TopRight` | `TopLeft`、`TopCenter`、`TopRight`、`BottomLeft`、`BottomCenter`、`BottomRight` |
| `Width` | 330 | 180–560，窄屏自动收窄 |
| `Margin`、`Gap` | 14、10 | 屏幕边距 0–60，卡片间距 0–32 |
| `MaxVisible` | 3 | 1–6 条。空间不足时自动排队，窄屏和矮屏最多同时显示两条 |
| `AvoidHeader` | `true` | 顶部停靠且空间允许时避开窗口标题栏。靠近屏幕边缘的[水印](watermark.md)也会影响停靠位置 |

可以单独调用 `win:SetNotificationPosition("BottomCenter")`。兼容旧的布尔写法，`true` 为右下，`false` 为右上。窗口顶层的 `Duration`、`BottomNotice` 和 `MaxNotifications` 仍可使用，`Notifications` 中的对应选项优先。

## 自定义单条通知

| 选项 | 用法 |
| --- | --- |
| `Type` | `success`、`info`、`warning`、`error`，默认 `success` |
| `Title`、`Message` | 支持富文本。标题一行，正文按内容增高。用 `Lines` 设置正文上限 1–6 行，默认 3 行 |
| `Icon`、`IconSize` | 内置图标名或 Roblox 图片资源 ID，传 `false` 隐藏。尺寸 12–26 |
| `Theme`、`Compact` | `Light` 或 `Dark`，`Compact = true` 减小字号和留白 |
| `Color`、`Background` | 状态色与卡片背景色，均用 Color3。用 `Transparency` 调整背景透明度 0–1 |
| `TitleColor`、`MessageColor` | 标题和正文颜色。字号分别用 `TitleSize`（12–24）和 `MessageSize`（11–22）调整 |
| `Radius`、`Shadow`、`Border`、`BorderColor` | 圆角 0–32。阴影和描边可以独立关闭，描边颜色使用 Color3 |
| `Duration`、`Timer` | 默认 3 秒，可设为 0.25–120 秒。0 表示常驻。`Timer = false` 只隐藏倒计时条 |
| `PauseOnHover`、`Closable`、`Animate` | 分别控制鼠标悬停暂停、关闭按钮和切换动画，默认开启 |

## 同步进度

用 `Duration = 0` 保持任务可见。下面的循环模拟进度，接入实际任务时在进度回调里调用 `SetProgress`。

```luau
local job = win:Notify({
    Key = "sync", Type = "info", Icon = "pulse",
    Title = "正在同步", Message = "正在上传设置…",
    Progress = 0, Duration = 0,
})
for i = 1, 20 do
    task.wait(0.12)
    job:SetProgress(i / 20)
end
job:Update({
    Type = "success", Icon = "check", Title = "同步完成",
    Message = "已上传全部设置。", Progress = false, Duration = 3,
})
```

- `SetProgress(0.6)` 显示 60% 进度。传 `false` 恢复倒计时条。手动进度不会自动延长停留时间。
- `Update(patch)` 保留未指定的选项和剩余时间。传入 `Duration` 或第二个参数 `true` 可重新计时。
- 用同一个 `Key` 再调用 `Notify` 会更新还在队列中的原通知，并重新计时。

## 操作按钮

最多放两个按钮。默认先关闭卡片，再调用 `Activated(item)`。需要继续更新原通知时传 `Close = false`。按钮执行的业务逻辑由接入脚本负责。

```luau
win:Notify({
    Type = "warning", Title = "发现未保存的更改",
    Message = "切换配置前，要保留本次修改吗？", Duration = 0,
    Actions = {
        {Label = "保存修改", Activated = function()
            print("在这里调用保存逻辑")
        end},
        {Label = "取消"},
    },
})
```

## 队列与关闭

只有可见卡片消耗停留时间。用 `item:Pause()` 和 `item:Resume()` 控制计时，`item:Close()` 可以提前关闭。常驻卡片建议保留关闭按钮或提供操作按钮，避免后续消息一直等待。

```luau
local total, visible = win:NotificationCount()
print("等待中", total - visible)
-- win:ClearNotifications()
```

用 `Closed = function(reason, item) ... end` 监听关闭。原因包括 `timeout`（超时）、`dismiss`（关闭按钮）、`action`（操作按钮）、`manual`（手动调用）、`clear`（清空）和 `destroy`（窗口销毁）。
