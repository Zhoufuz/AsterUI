# Aster UI

适用于 Roblox 客户端的 Luau UI 库。一个模块即可创建可拖动的磨砂窗口，支持标签导航、控件搜索、按键绑定、弹窗和通知。

[源码](src/main.luau) · [快速示例](examples/Quickstart.client.luau) · [Studio 示例工程](examples/AsterDemo.rbxl) · [中文手册](docs/guide.md)

## 导入 UI

按运行环境选择一种方式。两种方式都将模块赋给 `ui`，共用下方的窗口示例。

### Roblox Studio

1. 在 `ReplicatedStorage` 下创建名为 `AsterUI` 的 `ModuleScript`，粘贴 [src/main.luau](src/main.luau) 的完整内容。
2. 在 `StarterPlayer → StarterPlayerScripts` 下创建 `LocalScript`，用 `require` 导入模块。

```luau
local ui = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
```

### Executor

```luau
local ui = loadstring(game:HttpGet("https://raw.githubusercontent.com/Zhoufuz/AsterUI/refs/heads/main/src/main.luau"))()
```

此方式需要运行环境支持 `loadstring` 和 `game:HttpGet`，并且源码可以公开读取。链接跟随 `main` 分支更新。

## 创建第一个窗口

把下面的代码接在导入语句后面。使用 Studio 时也可以直接复制 [完整 LocalScript](examples/Quickstart.client.luau)。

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

快捷键默认是 `None`。点键位后按一个键完成绑定，再点一次取消监听。监听时按 Backspace 或 Delete 可清除绑定。

## 预览

用 Roblox Studio 打开 [AsterDemo.rbxl](examples/AsterDemo.rbxl)，点击 Play。示例包含 12 个标签，点击标题栏的放大镜即可搜索控件。完整示例代码见 [AsterDemo.client.luau](examples/AsterDemo.client.luau)。

![Aster UI 示例窗口，包含主题色、透明度和背景效果](docs/screenshots/Aster.png)

| 功能 | 预览 |
| --- | --- |
| 导航与输入 | [快速查找](docs/screenshots/Aster-Find.png) · [输入框](docs/screenshots/Aster-Input.png) · [多选下拉框](docs/screenshots/Aster-MultiSelect.png) |
| 调色与数值 | [调色盘](docs/screenshots/Aster-ColorPicker.png) · [RGB 微调](docs/screenshots/Aster-RGB.png) · [区间滑块](docs/screenshots/Aster-Range.png) |
| 交互 | [主次按钮](docs/screenshots/Aster-Buttons.png) · [二级菜单](docs/screenshots/Aster-Submenu.png) · [弹窗](docs/screenshots/Aster-Dialog.png) · [通知](docs/screenshots/Aster-Notifications.png) |
| 配置与布局 | [预设](docs/screenshots/Aster-Profiles.png) · [导入预览](docs/screenshots/Aster-Review.png) · [手机竖屏](docs/screenshots/Aster-Mobile.png) · [手机横屏](docs/screenshots/Aster-Landscape.png) |

示例中的外观预设仅在本次运行内有效。要跨会话使用，可在“预设”页导出 JSON，下次导入时先核对改动。

## 仓库结构

| 目录 | 内容 |
| --- | --- |
| [src/](src/) | UI 库入口 `main.luau` |
| [examples/](examples/) | 快速示例、完整 Demo 脚本和 Studio 工程 |
| [docs/](docs/) | [控件与配置手册](docs/guide.md) 和 [界面截图](docs/screenshots/) |
| [tests/](tests/) | [客户端回归测试](tests/AsterTests.luau)，[运行方法](docs/guide.md#回归测试) |

## 许可证

[MIT](LICENSE)
