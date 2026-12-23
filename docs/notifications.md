---
description: 设置通知状态和显示时间，控制位置、队列长度与关闭行为。
---

# 通知队列

以下代码接在[快速接入](guide.md)创建的设置面板后。用 `Type` 选择状态图标，`Duration` 设置停留秒数。需要提前移除通知时，调用返回对象的 `:Close()`。

```luau
local item = win:Notify({
    Type = "info", Title = "已切换", Message = "使用当前设置。", Duration = 4,
})
-- item:Close()
-- win:ClearNotifications()
local total, visible = win:NotificationCount()
```

类型为 `success`、`info`、`warning`、`error`。可简写为 `win:Notify("已完成")`。创建窗口时用 `MaxNotifications` 设置 1 到 3 条同屏通知，较小屏幕自动降低上限。等待中的消息显示后才开始计时。用 `win:SetNotificationPosition(true)` 改为右下角，false 恢复右上角。通知用于短消息，长文本建议使用弹窗。

## 与水印一起使用

通知默认靠右上角显示。如果那里有可见的[水印](watermark.md)，通知队列会避开它。也可以调用 `win:SetNotificationPosition(true)` 切换到底部。

## 批量发送

```luau
for i, kind in ipairs({"success", "info", "warning", "error"}) do
    win:Notify({
        Type = kind, Title = "通知 " .. i,
        Message = "当前状态为 " .. kind, Duration = 4,
    })
end
local total, visible = win:NotificationCount()
print("等待中", total - visible)
```

![水印下方同时显示三条通知，其他消息排队等待](screenshots/Aster-Notifications.jpg)
