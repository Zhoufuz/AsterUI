# 颜色选择器

以下代码接在[快速接入](guide.md)创建的设置面板后。`Preview` 用于暂时展示色值。只有用户确认后，`Changed` 才会应用主题。

```luau
local picker = group:ColorPicker({
    Label = "主题色", Default = Color3.fromHex("467B76"), Flag = "accent",
    Presets = {Color3.fromHex("467B76"), Color3.fromHex("547495")},
    Preview = function(color) print("试色", color:ToHex()) end,
    Cancelled = function(original) print("取消", original:ToHex()) end,
    Changed = function(color) win:SetAccent(color) end,
})
```

在饱和度与明度色板上拖动圆环，或拖动下方色相条。点原色上的回转箭头可撤销本次试色。支持带或不带井号的三位、六位 HEX，RGB 通道接受 0 到 255 的整数。非法输入会标红并阻止确认。最近用色在同一窗口中共享，最多保存六个，关闭窗口实例后清除。

`picker:Open()` 返回调色弹窗。可用 `dialog:GetDraft()` 读取试色，`dialog:TryApply()` 尝试确认。调用 `picker:Close()` 取消，`picker:IsOpen()` 查询状态。只有确认后的颜色会写入控件并进入最近用色。若在 Preview 中自行改变场景，可在 Cancelled 中还原。

![色板、HEX、RGB 和最近用色](screenshots/Aster-ColorPicker.png)

## 快速选色

只需要展示固定的几个色值时，可以使用 `Colors`。选择色块后，更新上方的颜色选择器。

```luau
group:Colors({
    Label = "常用色",
    Options = {
        Color3.fromHex("467B76"), Color3.fromHex("547495"),
        Color3.fromHex("79678B"), Color3.fromHex("9B665C"),
    },
    Changed = function(color) picker:Set(color) end,
})
```
