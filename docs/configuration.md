---
description: 在导入前查看差异，按字段恢复窗口设置，并撤销或重做。
---

# 导入、导出与撤销

## 预览更改

以下代码接在[快速接入](guide.md)创建的设置面板后。 快速接入为窗口阴影、不透明度和窗口快捷键设置了 `Flag`。下面以不透明度为例，先预览单个字段的变化，再让用户确认是否应用。

```luau
local json = '{"opacity":65}'
local ok, changes, matched = win:PreviewConfig(json)
if ok then
    print("匹配项", matched, "改变项", #changes)
    for _, change in ipairs(changes) do
        print(change.Page, change.Label, change.Before, change.After)
    end
    win:ConfigDialog("Import", {Text = json})
else
    warn(changes)
end
```

实际差异取决于窗口中注册的字段。下图来自带主题色、背景色调和通知时长的扩展示例。

![应用前对比设置的旧值和新值](screenshots/Aster-Review.jpg)

## 保存与恢复

悬浮组件可以通过 `LayoutFlag` 一起导出。浮标使用窗口的 `LauncherLayoutFlag`，详见[保存布局](hud.md#保存布局)。

```luau
group:Button({Label = "导出", Activated = function()
    win:ConfigDialog("Export")
end})
group:Button({Label = "导入", Activated = function()
    win:ConfigDialog("Import")
end})
```

- 给需要导出的控件设置唯一的字符串 Flag。用 `win:GetControl(flag)` 获取对应控件。代码调用 `win:ExportConfig()` 返回紧凑 JSON，传 true 返回分行文本。颜色使用 #RRGGBB，多选和区间滑块使用数组。
- `win:PreviewConfig(json)` 检查类型、值范围、输入校验与快捷键冲突，返回是否成功、更改数组和匹配数。每项包含 Flag、Page、Label、Before、After。无效时返回 false 和错误原因。未知字段会被忽略，没有匹配字段时报错。自定义 Validate 应只负责检查值。
- `win:ImportConfig(json, silent)` 直接应用通过检查的配置。若希望先让玩家核对差异，可用 `win:ConfigDialog("Import", {Text=json, Applied=function(n) print(n) end})`。检查后可返回原稿继续编辑，确认后才写入。
- `win:UndoConfig()`、`win:RedoConfig()` 分别撤销和重做配置导入。两者都支持传 true 静默执行。用 `win:ConfigHistory()` 获取可撤销和重做的次数。最多保留 15 次有实际改动的导入。后续手动编辑了同一字段时，撤销或重做会返回 false 并保留当前值。其他字段的编辑不受影响。新导入会清除旧的重做记录。

{% hint style="info" %}
导出功能生成 JSON。库不会自动保存到服务器或本地文件，跨会话使用时请自行保存导出的内容。
{% endhint %}
