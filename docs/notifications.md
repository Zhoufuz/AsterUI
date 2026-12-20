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

![队列示意，六条中三条正在显示](screenshots/Aster-Notifications.png)
