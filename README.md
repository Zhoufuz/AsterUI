# Aster UI

Roblox 客户端 UI 库，使用 Luau 编写。浅色磨砂窗口可以拖动、收起和切换主题。示例包含 12 个标签，窄屏会把双栏切换为单栏。

![通知编辑器与自定义下拉菜单](Aster-Dropdown.png)

## 运行示例

用 Roblox Studio 打开 [AsterDemo.rbxl](AsterDemo.rbxl)，点击 Play。默认进入“输入”页，编辑标题和正文后点击“预览通知”。在“选择”页可以搜索标签、勾选多个通知类型。顶部数字按钮列出全部页面。

| 功能 | 示例 |
| --- | --- |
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
local tone = group:Dropdown({Label = "色调", Options = {"晨雾", "暖沙", "暮蓝"}})
group:Button({Label = "预览", Activated = function()
    if not name:Commit() then name:Focus() return end
    win:Notify({Title = name:Get(), Message = tone:Get()})
end})
group:Keybind({Label = "显示或隐藏", WindowToggle = true})
```

快捷键默认未绑定。示例中的背景虚化、聊天和移动控件管理由 [AsterDemo.client.luau](AsterDemo.client.luau) 负责。预设只在本次运行有效。自定义控件使用 Roblox 原生图形和文本对象，图标由代码绘制。

[中文使用手册](AsterUI-使用手册.md) 包含组件参数、配置导入导出和回调说明。

## 测试

在示例工程的 Play 模式下，从 Studio 客户端命令栏运行以下代码。[AsterTests](AsterTests.luau) 会创建临时窗口，依次测试导航、通知、表单、按键绑定、弹窗和配置，结束后销毁这些窗口。v1.1.0 预期返回 285。

```lua
local r = game:GetService("ReplicatedStorage")
print(require(r.AsterTests)(require(r.AsterUI)))
```

采用 [MIT 许可证](LICENSE)。
