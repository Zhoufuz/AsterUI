---
description: 选择挂载位置，设置主题、窗口密度和悬浮组件，按需释放资源。
---

# 窗口与挂载

在[快速接入](guide.md)的导入语句后调用 `ui.new`。每个窗口有一层主界面和一层独立背景。通知和弹窗都位于主界面内。

```luau
local win = ui.new({
    Name = "Settings",
    Title = "设置",
    Accent = Color3.fromHex("2155F5"),
    Opacity = 0.8,
    DisplayOrder = 40,
    Duration = 3,
    MaxNotifications = 3,
})
```

## 默认位置

允许写入 `CoreGui` 时，各个窗口共用 `CoreGui/AsterUI/` 文件夹。上面的窗口会生成以下结构。

```text
CoreGui
└── AsterUI
    ├── Settings
    └── SettingsBackdrop
```

普通 Roblox 客户端的 `LocalScript` 无权写入 `CoreGui` 时，两层界面直接挂到本地玩家的 `PlayerGui`。如果 `CoreGui` 中已存在名为 `AsterUI` 的非文件夹实例，库也会使用 `PlayerGui`，保留原实例。

## 指定父级

传入 `Parent` 时，两个 ScreenGui 直接使用该父级。下面的代码替代前面的 `ui.new` 调用。

```luau
local player = game:GetService("Players").LocalPlayer
local win = ui.new({
    Name = "Settings",
    Parent = player:WaitForChild("PlayerGui"),
})
```

## 窗口参数

| 参数 | 默认值 | 作用 |
| --- | --- | --- |
| `Name` | `"AsterUI"` | 主 ScreenGui 的名称。背景名称追加 `Backdrop` |
| `Title` | `"Aster"` | 标题栏文字 |
| [`Watermark`](watermark.md) | 关闭 | 传 `true` 打开默认水印，或传入标题、主题和字段选项 |
| [`Hotkeys`](hud.md) | 关闭 | 传 `true` 打开快捷键面板，也可以传入选项表 |
| `Accent` | `#2155F5` | 接受 Color3，用于选中项和主按钮 |
| [`Navigation`](navigation.md#自定义导航) | `Position = "Auto"` | 调整标签栏位置、样式、折叠宽度、拖动和置顶等选项 |
| `Opacity` | `0.87` | 不透明度，范围 0.35 到 1 |
| `DisplayOrder` | `40` | 主界面显示顺序，背景比它低一层 |
| `Duration` | `3` | 默认通知停留秒数 |
| `MaxNotifications` | `3` | 同屏通知上限，取值 1 到 6 |
| [`Notifications`](notifications.md) | `{}` | 设置通知的主题、位置、尺寸、计时和操作按钮 |
| `Density` | `"Compact"` | 桌面和手机默认使用[紧凑布局](compact.md)。设为 `"Comfortable"` 可加大行高，窄屏开关每行一个 |
| `Balance` | `true` | 允许紧凑布局下相邻的短开关在窄屏并排显示。所有分组始终保持完整。[布局规则](compact.md) |
| `TransitionTime` | `0.28` | 切页时长，单位为秒，可取 0 到 1。设为 0 只关闭切页过渡 |
| [`Tooltips`](reference.md#控件提示) | `true` | 为控件设置统一的提示样式、悬停和长按延迟。传 `false` 暂停所有控件提示 |
| `Motion` | `true` | 初始动效开关，运行时可用 `win:SetMotion(false)` 关闭 |

## 控制与清理

| 方法 | 行为 |
| --- | --- |
| `win:SetVisible(false)` | 隐藏窗口和整屏背景，保留可拖动的浮标和显隐快捷键 |
| `win:Toggle()` | 切换显隐，最小化时恢复窗口 |
| `win:SetMinimized(true)` | 收起内容，关闭整屏背景，保留可拖动的标题栏 |
| `win:ResetHUD()` | 恢复浮标、水印、快捷键面板和快捷按钮的默认位置，详见[悬浮组件](hud.md) |
| `win:Center()` | 将窗口移回屏幕中央 |
| `win:SetAccent(color)` | 更换强调色 |
| `win:SetGlass(0.8)` | 设置窗口不透明度 |
| `win:SetShadow(false)` | 关闭窗口投影 |
| `win:SetMotion(false)` | 关闭过渡动画 |
| `win:Destroy()` | 销毁当前窗口、背景、通知和相关连接 |

多个窗口共用同一文件夹时，销毁其中一个不会关闭其他窗口。最后一个窗口销毁后，库会移除自己创建且已清空的文件夹。原先就存在的文件夹和你传入的父级会保留。
