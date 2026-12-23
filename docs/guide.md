---
description: 导入 Aster UI，创建第一个可以交互的设置窗口。
---

# 快速接入

## 导入模块

选用一种方式，得到局部变量 `ui`。后面的示例共用这个变量。

{% tabs %}
{% tab title="Roblox Studio" %}
1. 下载 [AsterUI.rbxm](https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm)。从 1.7 起，单文件源码超过了 Studio 写入单个脚本的长度限制。
2. 在 Studio 的资源管理器中右键点击 `ReplicatedStorage`，选择从文件插入，选中刚下载的模型。确认其中只有一个名为 `AsterUI` 的模块，并保留它下面的 `Navigation` 和 `ViewportFrame` 子模块。升级时请替换整个旧模块。
3. 在 `StarterPlayer → StarterPlayerScripts` 下创建 `LocalScript`，写入以下代码。

```luau
local ui = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
```
{% endtab %}

{% tab title="Executor" %}
```luau
local ui = loadstring(game:HttpGet("https://raw.githubusercontent.com/Zhoufuz/AsterUI/refs/heads/main/src/main.luau"))()
```

链接指向 `main` 分支的最新源码。直接加载需要源码公开可读，且运行环境支持 `loadstring` 和 `game:HttpGet`。
{% endtab %}
{% endtabs %}

## 创建设置面板

将以下代码粘贴到导入语句后面。在 Studio 中点击 **Play**，拖动滑块可以改变窗口的不透明度。

```luau
local win = ui.new({Name = "Settings", Title = "Aster", Opacity = 0.8})
local tab = win:Tab("设置")
local group = tab:Group("窗口", "sliders")

group:Toggle({
    Label = "显示投影", Flag = "shadow", Default = true,
    Changed = function(on) win:SetShadow(on) end,
})

group:Slider({
    Label = "不透明度", Flag = "opacity",
    Min = 35, Max = 100, Default = 80, Unit = "%",
    Changed = function(value) win:SetGlass(value / 100) end,
})

group:Keybind({
    Label = "显示或隐藏窗口", Flag = "windowKey", WindowToggle = true,
})
```

点击 **None** 后按下一个键，即可用它显示或隐藏窗口。监听时再次点击可取消，按 Backspace 或 Delete 可清除绑定。

## 继续添加控件

其他章节里的代码可以接在上面这段代码后面。`win` 是窗口，`tab` 是标签页，`group` 是页内分组。每一节的示例都可以单独试用。

```luau
group:Button({
    Label = "预览通知",
    Activated = function()
        win:Notify({Type = "success", Title = "设置", Message = "界面已就绪。"})
    end,
})
```

检查实际界面位置时，请看[窗口与挂载](window.md)。想让控件响应快捷键，请看[按键绑定](keybinds.md)。
