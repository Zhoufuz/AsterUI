# Aster UI 1.3

Roblox 客户端 UI 库，使用 Luau 编写。浅色磨砂窗口可以拖动、收起和切换主题。示例包含 12 个标签，窄屏会把双栏切换为单栏。

![带刻度的滑块、精确数值输入与拖动开关](Aster.png)

## 运行示例

用 Roblox Studio 打开 [AsterDemo.rbxl](AsterDemo.rbxl)，点击 Play。默认进入“外观”页。点主题色打开调色盘，拖动开关或直接输入滑块数值。点击顶部数字按钮可以直达全部 12 页。

- 点标题栏的放大镜搜索标签、控件和页脚动作。可输入“颜色”试试，上下键选择、回车定位。第 3 页能绑定查找快捷键。
- 第 6 页演示多选下拉框。输入关键字后可以选中匹配项，点“确定”保留更改。收起后点击标签上的叉号可单独移除。
- 第 7 页编辑通知并预览。第 8 页用 RGB 滑块微调主题色，支持 HEX 输入、原色还原和最近用色。
- 第 9 页演示双滑块。调整上下限会同步改变进度滑块的可用范围。长按加减按钮可以连续调整步长。
- 第 10 页管理会话预设和配置文本。导入前可检查差异，导入后可撤销和重做。第 12 页可以试用长列表选择透明度。

| 功能 | 示例 |
| --- | --- |
| 查找与配置 | [快速查找](Aster-Find.png) · [预设管理](Aster-Profiles.png) · [导入预览](Aster-Review.png) |
| 调色和数值 | [调色盘](Aster-ColorPicker.png) · [RGB 微调](Aster-RGB.png) · [区间滑块](Aster-Range.png) |
| 输入 | [单行与多行编辑](Aster-Input.png) · [搜索下拉](Aster-Search.png) · [多选](Aster-MultiSelect.png) |
| 操作 | [主次按钮](Aster-Buttons.png) · [二级菜单](Aster-Submenu.png) · [弹窗](Aster-Dialog.png) |
| 窗口 | [按键绑定](Aster-Keys.png) · [标签导航](Aster-Tabs.png) · [通知队列](Aster-Notifications.png) |
| 手机模拟 | [竖屏](Aster-Mobile.png) · [横屏](Aster-Landscape.png) |

## 接入项目

把 [AsterUI.luau](AsterUI.luau) 放入 ReplicatedStorage，创建名为 `AsterUI` 的 ModuleScript。在 StarterPlayerScripts 新建 LocalScript，加入以下代码。

```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
local win = UI.new({Title = "Aster", Opacity = 0.78})
local page = win:Tab("设置")
local group = page:Group("个人设置", "sliders")
local name = group:Input({
    Label = "预设名称", Style = "Stacked", Icon = "type",
    MaxLength = 16, Placeholder = "填写名称",
    Validate = function(s) return s:match("%S") ~= nil, "请输入名称" end,
})
local tone = group:MultiSelect({
    Label = "效果", Options = {"投影", "虚化", "动画"}, Default = {"投影", "虚化"},
})
group:Button({Label = "预览", Activated = function()
    if not name:Commit() then name:Focus() return end
    win:Notify({Title = name:Get(), Message = table.concat(tone:Get(), "、")})
end})
group:Keybind({Label = "显示或隐藏", WindowToggle = true})
```

快捷键默认未绑定。示例中的背景虚化、聊天和移动控件管理由 [AsterDemo.client.luau](AsterDemo.client.luau) 负责。预设只在本次运行有效。自定义控件使用 Roblox 原生图形和文本对象，图标由代码绘制。

[中文使用手册](AsterUI-使用手册.md) 包含组件参数、配置导入导出和回调说明。

## 测试

在示例工程的 Play 模式下，从 Studio 客户端命令栏运行以下代码。[AsterTests](AsterTests.luau) 会创建临时窗口，依次测试导航、通知、表单、按键绑定、弹窗和配置，结束后销毁这些窗口。v1.3.0 预期返回 380。

```lua
local r = game:GetService("ReplicatedStorage")
print(require(r.AsterTests)(require(r.AsterUI)))
```

采用 [MIT 许可证](LICENSE)。
