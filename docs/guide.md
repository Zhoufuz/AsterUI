---
description: 在客户端导入模块，创建一个可以调节不透明度、切换阴影和绑定快捷键的窗口。
---

# 快速接入

## 导入模块

选择一个运行环境，复制对应的导入语句。后面的窗口和控件代码都放在同一脚本里。

{% tabs %}
{% tab title="Roblox Studio" %}
1. 下载 [AsterUI.rbxm](https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm)。请使用打包好的模型，单文件源码超过了 Studio 的单脚本长度限制。
2. 在 Studio 的资源管理器中右键点击 `ReplicatedStorage`，选择从文件插入，选中刚下载的模型。确认其中只有一个名为 `AsterUI` 的模块，并保留它下面的 `Navigation`、`ViewportFrame`、`Watermark`、`Tooltips` 四个子模块。升级时请替换整个旧模块。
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
local win = ui.new({Name = "Settings", Title = "Aster", Opacity = 0.9})
local tab = win:Tab("外观", {Id = "appearance", Icon = "palette"})
local group = tab:Group("窗口", "sliders")

group:Toggle({
    Label = "窗口阴影", Flag = "shadow", Default = true,
    Changed = function(on) win:SetShadow(on) end,
})

group:Slider({
    Label = "不透明度", Flag = "opacity",
    Min = 35, Max = 100, Default = 90, Unit = "%",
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

## 常见问题

- **一直停在导入语句**　检查 `ReplicatedStorage` 的直接子级是否有 `AsterUI`，以及模型中的四个子模块是否完整。
- **运行后没有显示窗口**　确认使用 `LocalScript` 并启动客户端测试。默认位置和自定义父级见[窗口与挂载](window.md)。
- **希望收起窗口后保留信息**　添加[水印](watermark.md)或[快捷操作](hud.md)。要用键盘重新打开，请先[设置显隐键](keybinds.md)。

下图是扩展示例，包含多个标签、预先设置的键位和主题选项。运行上面的入门代码时只会创建一个标签。

![扩展示例中的外观设置与快捷操作](screenshots/Aster-Desktop.jpg)
