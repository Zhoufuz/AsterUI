<p align="center">
  <picture>
    <source media="(max-width: 640px)" srcset="assets/readme/aster-mobile.png">
    <img src="assets/readme/aster.png" width="100%" alt="Aster UI · Roblox 的 Luau 界面库，桌面使用分组侧栏，手机使用紧凑标签栏">
  </picture>
</p>

<p align="center">
  <a href="https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm"><strong>下载模块</strong></a>&ensp;·&ensp;<a href="#快速接入">快速接入</a>&ensp;·&ensp;<a href="https://golt.gitbook.io/aster-ui/">GitBook</a>&ensp;·&ensp;<a href="docs/gallery.md">图集</a>
</p>

**Aster UI 1.17.1** 用一份脚本适配桌面和手机。用[快捷键](docs/keybinds.md)切换开关或按住临时启用。手机上点键帽即可添加[屏幕快捷键](docs/keybinds.md#屏幕快捷键)，长按半秒拖动。用[三级标签](docs/navigation.md#三级标签)拆分长页面，切换时保留各自的滚动位置。用[通知](docs/notifications.md)显示任务进度或提供快捷操作。用[徽章](docs/reference.md#徽章)显示状态和未读数。给控件加上 [Tooltip](docs/reference.md#控件提示)，鼠标悬停或手机长按就能查看说明。

## 快速接入

1. 在 Roblox Studio 中将 [AsterUI.rbxm](https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm) 整体导入 `ReplicatedStorage`，保留 `Navigation`、`ViewportFrame`、`Watermark`、`Tooltips` 四个子模块。
2. 在 `StarterPlayer` 下找到 `StarterPlayerScripts`，新建一个 `LocalScript`。粘贴以下代码后点击 **Play**。

```luau
local rs = game.ReplicatedStorage
local ui = require(
    rs:WaitForChild("AsterUI")
)

local win = ui.new()
local tab = win:Tab("外观", {
    Icon = "palette",
})
local group = tab:Group("窗口")

group:Slider({
    Label = "不透明度",
    Tooltip = "调低数值可以看清窗口背后的场景。",
    Min = 35, Max = 100,
    Default = 87, Unit = "%",
    Flag = "opacity",
    Changed = function(n)
        win:SetGlass(n / 100)
    end,
})

group:ColorPicker({
    Label = "主题色",
    Flag = "accent",
    Changed = function(color)
        win:SetAccent(color)
    end,
})

group:Keybind({
    Label = "窗口显隐",
    Flag = "windowKey",
    WindowToggle = true,
})
```

拖动滑块调整不透明度，点色块更换主题色。点 **None** 后按一个键，即可用它显示或隐藏窗口。再点一次可取消监听，按 <kbd>Backspace</kbd> 或 <kbd>Delete</kbd> 可清除绑定。

<details>
<summary><strong>Executor 接入</strong></summary>

运行环境需支持 `loadstring` 和 `game:HttpGet`。用下面这行加载 `main` 分支的[单文件源码](src/main.luau)，再接上示例中从 `local win = ui.new()` 开始的代码。

```luau
local ui = loadstring(game:HttpGet("https://raw.githubusercontent.com/Zhoufuz/AsterUI/refs/heads/main/src/main.luau"))()
```

</details>

<details>
<summary><strong>挂载位置与本地打包</strong></summary>

默认使用 `CoreGui/AsterUI/`。普通客户端无权写入时，窗口和背景会挂到本地玩家的 `PlayerGui`。可以通过 [`Parent`](docs/window.md) 指定父级。

在仓库根目录运行 `lune run tools/build.luau`，从 [main.luau](src/main.luau) 生成并校验 Studio 模块。升级时替换整个 `AsterUI` 模块。

</details>

## 自定义导航

<p align="center">
  <picture>
    <source media="(max-width: 640px)" srcset="assets/readme/editor-mobile.png">
    <img src="assets/readme/navigation.png" width="100%" alt="标签导航实拍。展开和收起侧栏、编辑名称与图标、在手机上长按标签打开菜单">
  </picture>
</p>

- **[整理标签](docs/navigation.md#自定义导航)**　桌面拖动排序，右键打开菜单。手机长按后拖动排序，直接松开则打开菜单。常用页可跨组置顶。
- **[查找控件](docs/navigation.md#定位到控件)**　点放大镜，搜索页面、控件或关键词。选中结果后，窗口会切页、展开分组并滚动到目标。
- **[保存布局](docs/navigation.md#保存和恢复布局)**　设置页面 `Id` 和 `Navigation.LayoutFlag`。下次创建好页面后，导入配置即可恢复布局。

## 组件速查

**窗口**　[窗口挂载](docs/window.md) · [分组](docs/navigation.md#标签页分组) · [手机布局](docs/compact.md) · [配置](docs/configuration.md)

**输入**　[文本框](docs/input.md) · [滑块](docs/numeric.md) · [多选菜单](docs/choices.md) · [调色盘](docs/colors.md)

**操作**　[按钮与弹窗](docs/buttons.md) · [按键绑定](docs/keybinds.md) · [通知队列](docs/notifications.md)

**展示**　[3D 预览](docs/viewport.md) · [水印](docs/watermark.md) · [Hotkeys](docs/hud.md) · [表格](docs/compact.md)

---

[API 速查](docs/reference.md) · [文档目录](docs/SUMMARY.md) · [源码](src/main.luau) · [MIT 许可](LICENSE)
