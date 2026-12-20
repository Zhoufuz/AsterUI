[![Aster UI · Roblox 与 Luau 磨砂窗口预览](docs/screenshots/Aster-Cover.png)](docs/gallery.md)

<p align="center">
  <strong>Aster UI</strong> 是一个单文件 Roblox 界面库，磨砂窗口可自动适配桌面和手机。
</p>

<p align="center">
  <a href="examples/AsterDemo.rbxl"><strong>示例工程</strong></a> · <a href="#快速接入">快速接入</a> · <a href="docs/gallery.md">图集</a> · <a href="docs/guide.md">手册</a> · <a href="src/main.luau">源码</a>
</p>

## 试用控件

在 Roblox Studio 打开 [AsterDemo.rbxl](examples/AsterDemo.rbxl)，点击 **Play**。点顶部的 **12** 浏览全部标签，或用放大镜搜索「颜色」。

[![调色盘可输入 HEX 和 RGB，多选菜单支持搜索，三条通知各自计时](docs/screenshots/Aster-Components.png)](docs/gallery.md#调色与数值)

- **调色**　点「自定义色」，拖动色板或输入 HEX。确认后点「应用主题」给窗口换色。
- **选择**　勾选多种通知类型，点「确定」再点「发送选中」，查看通知队列。
- **预设**　导入 JSON 前可以[逐项核对更改](docs/gallery.md#配置与预设)，应用后也能撤销。三个预设只在本次运行中有效。

## 快速接入

### Roblox Studio

1. 在 `ReplicatedStorage` 中创建名为 `AsterUI` 的 `ModuleScript`，粘贴 [src/main.luau](src/main.luau) 的全部内容。
2. 在 `StarterPlayer → StarterPlayerScripts` 中创建 `LocalScript`，用 `require` 导入模块。

```luau
local ui = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
```

### Executor

```luau
local ui = loadstring(game:HttpGet("https://raw.githubusercontent.com/Zhoufuz/AsterUI/refs/heads/main/src/main.luau"))()
```

链接跟随 `main` 分支更新。直接加载需要仓库公开可读，并且运行环境支持 `loadstring` 和 `game:HttpGet`。

## 创建第一个窗口

将这段代码接在任一导入语句后。用 Studio 时，也可以直接复制 [完整 LocalScript](examples/Quickstart.client.luau)。

```luau
local window = ui.new({Name = "AsterQuickstart", Title = "Aster", Opacity = 0.8})
local page = window:Tab("设置")
local group = page:Group("窗口", "sliders")

group:Toggle({
    Label = "显示投影", Default = true,
    Changed = function(on) window:SetShadow(on) end,
})

group:Slider({
    Label = "不透明度", Min = 35, Max = 100, Default = 80, Unit = "%",
    Changed = function(value) window:SetGlass(value / 100) end,
})

group:Keybind({Label = "显示或隐藏窗口", WindowToggle = true})
```

点 **None** 后按键，即可用它切换窗口显隐。监听时再点一次可取消，按 <kbd>Backspace</kbd> 或 <kbd>Delete</kbd> 清除绑定。

---

<p align="center">
  <a href="docs/guide.md#组件速查">组件速查</a> · <a href="examples/AsterDemo.client.luau">示例代码</a> · <a href="docs/guide.md#回归测试">测试</a> · <a href="LICENSE">MIT</a>
</p>
