[![Aster UI · 置顶标签与分组侧栏](docs/screenshots/Aster-Tabs-Pinned.jpg)](https://golt.gitbook.io/aster-ui/)

<p align="center">
  <strong>Aster UI</strong> 是一个单文件 Roblox 界面库，磨砂窗口可自动适配桌面和手机。
</p>

<p align="center">
  <a href="https://golt.gitbook.io/aster-ui/"><strong>GitBook 文档</strong></a> · <a href="#快速接入">快速接入</a> · <a href="https://golt.gitbook.io/aster-ui/gallery">图集</a> · <a href="src/main.luau">源码</a>
</p>

## 自定义标签栏

**1.9.0** 支持把常用页置顶、拖动标签排序，或把侧栏收起到只显示图标。右键标签可编辑名称、图标和颜色。手机上长按松开打开菜单，长按后拖动调整顺序。

[![折叠后的图标侧栏](docs/screenshots/Aster-Tabs-Icons.jpg)](docs/navigation.md#自定义导航)

[设置导航和保存布局](docs/navigation.md#自定义导航) · [标签编辑器](docs/screenshots/Aster-Tabs-Editor.jpg) · [手机长按菜单](docs/screenshots/Aster-Tabs-MobileMenu.jpg) · [标签页分组](docs/navigation.md#标签页分组)

## 3D 模型预览

**1.7.0** 新增 [ViewportFrame 控件](docs/viewport.md)。拖动模型查看不同角度，点加减按钮缩放，点取景框复位。预览使用独立相机，支持桌面和手机。

[![相机模型的实时预览，右侧可调整自动旋转、光照与背景](docs/screenshots/Aster-Viewport.jpg)](docs/viewport.md)

## 手机布局

**1.6.0** 用主题色标出当前标签，放大分组标题，减淡辅助文字。手机默认使用紧凑布局。竖屏下相邻的短开关可以并排，横屏下两列会用足屏幕宽度。

[![横屏下窗口设置和快捷操作同屏显示](docs/screenshots/Aster-Phone-Landscape.jpg)](docs/compact.md)

同一页 17 项设置，在 Studio 的 iPhone 13 模拟器中，[竖屏](docs/screenshots/Aster-Phone-Portrait.jpg)首屏能完整看到 13 项，横屏能看到 12 项。需要更大的点按区域时，创建窗口时传入 `Density = "Comfortable"`。[查看布局规则](docs/compact.md)

## 控件预览

[Hotkeys 面板](docs/hud.md#快捷键面板) 会为长键名留出一列。滚动时，如果上方的项目被关闭，当前查看的行仍留在原位。给悬浮组件设置 `LayoutFlag`，即可随配置[保存横屏和竖屏布局](docs/hud.md#保存布局)。

[![Hotkeys 默认样式](docs/screenshots/Aster-Hotkeys.png)](docs/hud.md#快捷键面板) [![12 项快捷键中显示前五项](docs/screenshots/Aster-Hotkeys-List.png)](docs/hud.md#运行时调整)

用 `win:Hotkeys({Style = "Glass"})` 启用下图的磨砂样式。标题、控件、通知和输入框支持[富文本与颜色标签](docs/hud.md)。

[![Aster UI 悬浮组件](docs/screenshots/Aster-HUD.jpg)](docs/hud.md)

[![左侧保留完整的窗口设置，右侧依次排列快捷操作和通知样式](docs/screenshots/Aster-Density.jpg)](docs/compact.md)

从 **1.7.1** 起，每个分组始终保持完整。宽屏上，后续分组会整体放入较短的一列。只有一个分组时，控件按创建顺序纵向排列。[了解分组布局](docs/compact.md)

[![调色盘可输入 HEX 和 RGB，多选菜单支持搜索，三条通知各自计时](docs/screenshots/Aster-Components.png)](https://golt.gitbook.io/aster-ui/gallery)

- [颜色选择器](https://golt.gitbook.io/aster-ui/reference/colors)　拖动色板或输入 HEX 和 RGB，确认后应用主题。
- [多选下拉框](https://golt.gitbook.io/aster-ui/reference/choices)　搜索、批量勾选、限制选择数量，确认前可放弃修改。
- [通知队列](https://golt.gitbook.io/aster-ui/reference/notifications)　独立计时，支持成功、提示、提醒和错误四种状态。
- [配置管理](https://golt.gitbook.io/aster-ui/configuration)　导入 JSON 前逐项核对更改，应用后可以撤销或重做。

## 快速接入

### 文档

[文档](https://golt.gitbook.io/aster-ui)

### Roblox Studio

1. 下载 [AsterUI.rbxm](https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm)，在 Studio 中将整个模块导入 `ReplicatedStorage`。升级时替换旧模块，保留新模块下的 `Navigation` 和 `ViewportFrame` 子模块。
2. 在 `StarterPlayer → StarterPlayerScripts` 中创建 `LocalScript`，用 `require` 导入模块。

```luau
local ui = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
```

如需自行打包，在仓库根目录运行 `lune run tools/build.luau`。打包脚本会把单文件源码拆成符合 Studio 脚本长度限制的模块，并验证导出结果。

### Executor

```luau
local ui = loadstring(game:HttpGet("https://raw.githubusercontent.com/Zhoufuz/AsterUI/refs/heads/main/src/main.luau"))()
```

链接跟随 `main` 分支更新。直接加载需要仓库公开可读，并且运行环境支持 `loadstring` 和 `game:HttpGet`。

## 创建第一个窗口

将这段代码接在任一导入语句后。打开面板后，拖动滑块可以调整窗口的不透明度。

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

点击 **None** 再按键，绑定窗口显隐快捷键。监听时再次点击可取消，按 <kbd>Backspace</kbd> 或 <kbd>Delete</kbd> 清除绑定。

## 界面位置

默认将主界面和背景放在 `CoreGui/AsterUI/` 下。普通 Roblox 客户端无权写入 `CoreGui` 时，自动使用本地玩家的 `PlayerGui`。传入 `Parent` 可以[指定父级](https://golt.gitbook.io/aster-ui/window)。

---

<p align="center">
  <a href="https://golt.gitbook.io/aster-ui/reference">组件速查</a> · <a href="https://golt.gitbook.io/aster-ui/window/keybinds">按键绑定</a> · <a href="docs/SUMMARY.md">文档源码</a> · <a href="LICENSE">MIT</a>
</p>
