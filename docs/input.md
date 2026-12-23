---
description: 编辑单行标题或多行正文，在提交前校验并提示错误。
---

# 输入框与校验

## 编辑与提交

以下代码接在[快速接入](guide.md)创建的设置面板后。把标题留空再点「预览」，可以看到校验提示。输入标题后再次点击会显示通知。

```luau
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

## 样式与事件

单行标题适合用 `MaxLength` 限制长度。多行正文建议同时指定 `Height`，让玩家在提交前能读到完整内容。

- 默认为横排。用 `Style="Stacked"` 把标签放在上方，并显示实时计数。`Counter=false` 隐藏计数，`Clearable=false` 隐藏清空按钮。`MultiLine=true` 自动使用上下布局，可用 `Height` 调整编辑区域高度，最低 66。
- 输入表面、图标、聚焦、清空和错误状态由 Aster 绘制。透明的 Roblox TextBox 处理输入法、光标、选区和粘贴。多行正文可以换行和滚动。单行输入会将连续换行替换为空格。
- `MaxLength` 默认 24，按 Unicode 字素簇计数。编辑中允许超出并标红计数，在失焦或主动提交时截断，避免打断输入法组字。
- `OnInput` 接收编辑中的草稿。`field:Commit()` 执行 `Validate`，成功返回 true，失败返回 false 和错误消息。失败时保留草稿，`field:Get()` 仍为上次提交的值。`Changed` 只在提交值发生改变时触发。代码调用 `:Set()` 会规范长度和换行，跳过交互校验。
- `field:Focus()` 开始输入，`field:Cancel()` 放弃草稿，`field:SetPlaceholder(s)` 设置占位文字，`field:SetError(s)` 设置行内提示，传 nil 清除。通过 `field.TextBox` 读取选区或设置光标。

![带字符计数的标题和多行正文](screenshots/Aster-Input.jpg)
