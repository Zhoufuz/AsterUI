---
description: 为窗口、开关或单次操作分配键盘按键，并处理取消和冲突。
---

# 按键绑定

## 为开关绑定快捷键

以下代码接在[快速接入](guide.md)创建的设置面板后。窗口显隐使用 `WindowToggle`。下面给提示音开关再绑定一个独立的键，初始值为 `None`。

```luau
local sound = group:Toggle({
    Label = "提示音", Flag = "sound", Default = true,
    Changed = function(on)
        win:Notify(on and "提示音已开" or "提示音已关")
    end,
})
local bind = group:Keybind({
    Label = "切换提示音", Flag = "soundKey", Target = sound,
})
```

## 监听与取消

- `group:Keybind({Label="窗口",WindowToggle=true})` 控制窗口显隐。关闭窗口后仍然能按键重开。也可以点屏幕上方的浮动图标。
- `group:Keybind({Label="声音",Target=sound})` 切换已有布尔控件。用 `Activated=function(key) ... end` 接收独立动作。两种写法都能配合 `Changed` 监听绑定值的变更。
- 默认值是字符串 `"None"`。点键位开始监听，再点同一个键位取消，旧值保留。监听时按 Backspace 或 Delete 清空。切页、隐藏窗口、进入文本框或打开系统菜单会结束监听。
- 仅接收键盘键。触摸、鼠标按键、Esc 和左右方向键不录入。Esc 保留给 Roblox。输入框聚焦、显示模态层或监听按键期间不会触发已绑定操作。同一窗口不能重复占用同一个键。
- 可调用 `bind:Listen()`、`bind:Cancel()`、`bind:Clear()`、`bind:Set("K")`、`bind:Set(Enum.KeyCode.K)`、`bind:Get()`。不支持的键或冲突会返回 `false, 原因`。按键动作使用 InputContext，不拦截游戏自身的输入。尽量避开移动、跳跃等游戏已有按键。

![示例中用 F2 显示窗口，F3 打开搜索，未设置的键位显示 None](screenshots/Aster-Keys.jpg)

也可以在 `Toggle` 的参数表中加入 `Keybind = {Label = "提示音快捷键", Flag = "soundKey"}`，为它创建关联的按键控件。两种写法选其一。
