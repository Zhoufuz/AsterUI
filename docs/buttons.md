---
description: 从一个主按钮开始，加入次操作、子菜单、输入弹窗和确认步骤。
---

# 按钮、菜单与弹窗

![主次按钮、分体菜单和同步中的加载按钮](screenshots/Aster-Buttons.jpg)

## 主次按钮

以下代码接在[快速接入](guide.md)创建的设置面板后。主操作直接显示通知，次操作打开输入弹窗。第二个按钮用 `Items` 生成多级菜单。

```luau
local tools = tab:Group("管理", "stack")
tools:Button({
    Label = "预览",
    Activated = function() win:Notify("已预览设置") end,
    Secondary = {Label = "另存为", Activated = function()
        win:Prompt({
            Title = "另存为", Message = "为这组设置取个名字。", Placeholder = "名称",
            Validate = function(s) return s:match("%S") ~= nil, "请输入名称" end,
            Confirmed = function(s) win:Notify("名称为 " .. s) end,
        })
    end},
})
local menu = {
    {Label = "窗口", Hint = "调整显示状态", Children = {
        {Label = "居中", Activated = function() win:Center() end},
        {Label = "最小化", Activated = function() win:SetMinimized(true) end},
    }},
    {Label = "重置", Danger = true, Activated = function()
        win:Confirm({
            Title = "恢复默认设置？", Message = "本窗口内带 Flag 的控件将恢复初始值。",
            Danger = true, ConfirmText = "重置", Confirmed = function() win:ResetConfig() end,
        })
    end},
}
tools:Button({Label = "更多操作", Variant = "Secondary", Items = menu})
```

- 主按钮加 `Secondary` 显示两个独立按钮。主按钮加 `Items` 显示独立箭头，主按钮没有指定回调时也会打开菜单。两种配置按需选一种。
- 样式为 `Primary`、`Secondary`、`Ghost`、`Danger`。支持 `button:SetLoading(true, "保存中…")` 和 `button:SetLoading(false)`。
- 菜单可直接用 `win:Menu({Title="操作",Items=menu})`，也可用 `group:Submenu(...)`。开关可用 `Settings=menu` 添加独立设置入口。子菜单点左上角箭头返回，点叶子项默认关闭整条菜单。设 `KeepOpen=true` 保留菜单。

![带返回操作的二级菜单](screenshots/Aster-Submenu.jpg)

## 确认、输入和自定义操作

- `win:Alert` 为单按钮提示，`win:Confirm` 为双按钮确认，`win:Prompt` 可输入。自定义 `win:Dialog` 支持 `Buttons` 列表，含 1 至 3 个 `{Id,Label,Variant,Activated}`。回调返回 false 保持弹窗，`Dismissible=false` 禁止点外侧关闭。返回的弹窗对象可调用 `:Close()`。自定义内容可传 `ContentHeight` 与 `Render=function(parent, dialog) ... end`。
- `win:Prompt` 可传 `AutoFocus=true` 自动定位到输入框。默认按钮的非危险操作可按回车提交，`SubmitOnEnter=false` 关闭此行为。自定义按钮请用弹窗的 `:Activate(id)` 触发。禁用、忙碌、隐藏或已关闭的弹窗操作会返回 false。

```luau
group:Button({
    Label = "切换主题",
    Activated = function()
        win:Dialog({
            Title = "选择主题", Message = "也可以保留当前配色。",
            Buttons = {
                {Id = "Cancel", Label = "取消", Variant = "Ghost"},
                {Id = "Violet", Label = "紫罗兰", Activated = function()
                    win:SetAccent(Color3.fromHex("7840E0"))
                end},
                {Id = "Blue", Label = "晴空", Variant = "Primary", Activated = function()
                    win:SetAccent(Color3.fromHex("2155F5"))
                end},
            },
        })
    end,
})
```

![带自定义按钮的三选项弹窗](screenshots/Aster-Dialog.jpg)
