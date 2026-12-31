---
description: 通过色板、HEX、RGB 或 HSV 选择颜色，区分预览、取消和确认。
---

# 颜色选择器

以下代码接在[快速接入](guide.md)创建的设置面板后。`Preview` 用于暂时展示色值。只有用户确认后，`Changed` 才会应用主题。

```luau
local picker = group:ColorPicker({
    Label = "主题色", Default = Color3.fromHex("2155F5"), Flag = "accent",
    Presets = {Color3.fromHex("2155F5"), Color3.fromHex("7840E0")},
    Preview = function(color) print("试色", color:ToHex()) end,
    Cancelled = function(original) print("取消", original:ToHex()) end,
    Changed = function(color) win:SetAccent(color) end,
})
```

在饱和度与明度色板上拖动圆环，或拖动下方色相条。点原色上的回转箭头可撤销本次试色。支持带或不带井号的三位、六位 HEX，RGB 通道接受 0 到 255 的整数。点击 HSV 可输入色相（0 到 360）、饱和度和明度（0 到 100）。宽屏左右排列，窄屏上下排列，左侧原色块可以还原。创建时传 `Format = "HSV"` 可默认打开 HSV。非法输入会标红并阻止确认。最近用色在同一窗口中共享，最多保存六个，关闭窗口实例后清除。

`picker:Open()` 返回调色弹窗。用 `dialog:SetFormat("HSV")` 切换格式，`dialog:GetFormat()` 查询格式，`dialog:SetDraft(Color3.fromHex("0BCDA4"))` 试色。可用 `dialog:GetDraft()` 读取试色，`dialog:TryApply()` 尝试确认。调用 `picker:Close()` 取消，`picker:IsOpen()` 查询状态。只有确认后的颜色会写入控件并进入最近用色。若在 Preview 中自行改变场景，可在 Cancelled 中还原。

![原色对照和 HSV 输入](screenshots/Aster-ColorPicker.jpg)

输入 `#7840E0` 时，RGB 三个通道分别为 120、64、224。确认前可以继续调整各通道。

![紫色预览和三个 RGB 输入框](screenshots/Aster-RGB.jpg)

## 快速选色

只需要展示固定的几个色值时，可以使用 `Colors`。选择色块后，更新上方的颜色选择器。

```luau
group:Colors({
    Label = "常用色",
    Options = {
        Color3.fromHex("2155F5"), Color3.fromHex("7840E0"),
        Color3.fromHex("79678B"), Color3.fromHex("9B665C"),
    },
    Changed = function(color) picker:Set(color) end,
})
```
