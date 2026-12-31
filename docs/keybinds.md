---
description: 设置窗口显隐、开关和按住动作。可以直接录入按键，也可以搜索键位、检查冲突或恢复默认键。
---

# 按键绑定

![快捷键面板，左侧是窗口与单次操作，右侧是按住补光和切换参考线](screenshots/Aster-Keys.jpg)

## 创建快捷键

接在[快速接入](guide.md)的设置面板之后。每个键位默认是 `"None"`。下例用 F2 显隐窗口，用 K 临时开启补光。

```luau
local open = group:Keybind({
    Label = "显示或隐藏", Default = "F2", WindowToggle = true,
})
local light = group:Toggle({Label = "补光", Default = false})
local bind = group:Keybind({
    Label = "临时补光", Flag = "lightKey",
    Target = light, Default = "K", Mode = "Hold",
    Released = function(key) print(key, "已松开") end,
})
```

| 模式 | 行为 |
| --- | --- |
| `Toggle` | 指定 `Target` 或 `WindowToggle` 时的默认值。每按一次切换状态。窗口显隐键只支持此模式，窗口关闭后仍可重开。 |
| `Hold` | 按住时临时开启开关，松开恢复原值。原本开启的开关会保持开启。也支持不指定目标，分别在 `Activated` 和 `Released` 中处理按下与释放。 |
| `Press` | 不指定目标时的默认值。每次按下调用一次 `Activated(key)`，例如打开搜索。 |

`Target` 接受同一窗口的布尔控件。也可以给 `Toggle` 传 `Keybind = {Label = "临时补光", Mode = "Hold", Default = "K"}`，从返回的开关对象读取 `toggle.Keybind`。两种创建方式选其一。

## 屏幕快捷键

手机上点一下键帽就能添加悬浮按钮，再点同一个键帽移除。即使键位为 `None`，按钮也能使用。旁边的网格按钮仍可选键。主窗口挡住快捷键时，收起窗口就能看到它。

![两个键帽已添加屏幕快捷键](screenshots/Aster-Shortcuts.jpg)

短按触发，长按 0.5 秒后拖动，松手只保存位置。在进入拖动前滑开会取消点击。同一窗口内分别记住横屏和竖屏位置。对于 `Hold`，屏幕按钮点一次保持，再点一次释放。实体键盘仍需按住，移除按钮会结束它保持的操作。

```luau
local lamp = group:Toggle({Label = "补光"})
local key = group:Keybind({
    Label = "切换补光", Target = lamp,
    TouchShortcut = {
        Icon = "sun", Size = 48, DragDelay = 0.5,
        Color = Color3.fromHex("2155F5"), Opacity = 0.78,
    },
    ShortcutChanged = function(visible, button) print(visible, button) end,
})
key:SetShortcut(true)  -- 主动创建
key:GetShortcut():Configure({Theme = "Light", Radius = 14})
key:SetShortcut(false) -- 移除，保留键盘绑定
```

窗口的 `ShortcutDefaults` 接受同一组选项，单个绑定的 `TouchShortcut` 优先。传 `TouchShortcut = false` 让键帽只用于录入。

| 选项 | 用法 |
| --- | --- |
| `Enabled`、`Desktop` | 前者在创建时显示，后者让桌面点击也能增删屏幕按钮。默认均关闭 |
| `Icon`、`Label` | 图标优先，设 `Icon = false` 显示文字。未指定文字时显示键名或操作名 |
| `Size`、`Radius` | 边长 36 到 84，默认 46。默认圆形 |
| `Color`、`Background`、`TextColor`、`Theme` | 激活色、底色、文字色与明暗主题。自定义底色优先 |
| `Opacity`、`Animate` | 空闲不透明度 0.15 到 1，默认 0.78。设 `Animate = false` 关闭按钮动效 |
| `DragDelay`、`Draggable` | 长按时间 0.15 到 2 秒，传 `Draggable = false` 固定位置 |
| `Position`、`AutoHide` | 用 UDim2 指定位置。设 `AutoHide = false` 允许与窗口重叠 |

`key:ToggleShortcut()` 切换显示，`key:GetShortcut()` 在未创建时返回 nil。已创建的按钮支持 `SetPosition`、`ResetPosition` 和 `SetVisible`。

## 录入和选键

- 桌面端点击键帽开始监听，再点一次取消。按 Backspace 或 Delete 清空。Esc 取消监听，保留给 Roblox。触摸、鼠标键、左右方向键不能录入。
- 监听默认持续 10 秒。`ListenTimeout = 0` 关闭超时。切换页面、隐藏窗口、文本框获得焦点或打开系统菜单也会结束监听。
- 同一窗口不能重复分配同一个键。遇到冲突时会提示占用者，保留旧键并继续监听。
- 点击键帽旁的网格按钮可以搜索并点选键位。红点代表已占用。“恢复默认”只恢复创建时的键位，默认键已被占用时保留当前绑定。
- 绑定到布尔控件时，可直接点击选键面板右侧的模式按钮切换 `Hold` 和 `Toggle`。修改立即生效。`AllowModeChange = false` 隐藏此入口，`Picker = false` 隐藏整个选键入口。
- `Hint` 可以替换键位下方的模式说明，`Color` 指定键帽强调色。输入框聚焦、弹窗打开或正在录入时，不会触发已分配的快捷键。

![在选键面板搜索 Shift，可选左侧或右侧 Shift](screenshots/Aster-KeyPicker.jpg)

## 运行时控制

```luau
bind:Set(Enum.KeyCode.H)
bind:SetMode("Toggle")
bind:SetShowInHotkeys(true)
print(bind:Get(), bind:GetMode())
```

| 方法 | 用途 |
| --- | --- |
| `Listen()`、`IsListening()`、`Cancel()` | 开始或取消监听、查询监听状态。 |
| `OpenPicker()` | 在当前可见页面打开选键面板。 |
| `Set(key)`、`Get()`、`Clear()`、`Reset()` | 设置、读取、清除和恢复默认键位。支持键名或 `Enum.KeyCode`，冲突或无效键返回 `false, 原因`。 |
| `GetMode()`、`SetMode(mode)` | 查询或切换模式。切换前释放正在按住的动作，不支持的组合返回 `false, 原因`。 |
| `Press()`、`Release()`、`Trigger()` | 模拟按下、松开或完成一次点击。模拟持续按住时要配对调用前两个方法。 |
| `SetShowInHotkeys(bool)` | 控制此项是否出现在[悬浮面板](hud.md#快捷键面板)。 |

`Changed(newKey, oldKey)` 监听键位修改，`ModeChanged(mode)` 监听模式修改。`Flag` 仍然只保存键名。需要跨会话保留模式时，可用 `ModeChanged` 记录模式，下次创建时传入 `Mode`。

按键通过 InputContext 触发，不拦截游戏自身输入。尽量避开游戏已经在使用的按键。
