---
description: 为 Roblox 客户端创建可拖动的设置面板。本文档对应 Aster UI 1.17.1。
---

# Aster UI

![标签栏设置，可在窗口中切换导航位置、调整宽度和图标大小](screenshots/Aster-Navigation.jpg)

[下载 Studio 模块](https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm) · [快速接入](guide.md) · [组件速查](reference.md) · [界面图集](gallery.md)

## 第一次使用

在 Roblox Studio 中把 `AsterUI.rbxm` 放入 `ReplicatedStorage`。打开[快速接入](guide.md)，把导入语句和窗口示例粘贴到同一个 `LocalScript`。点击 **Play**，试着拖动不透明度滑块。

## 按任务查找

| 你想做什么 | 从这里开始 |
| --- | --- |
| 让玩家在大量设置里快速找到一项 | [把标签分组、置顶或收成图标](navigation.md) · [搜索控件](navigation.md#定位到控件) |
| 在手机上放下更多控件 | [按屏幕方向安排分组](compact.md) · [搜索和多选](choices.md) |
| 给场景加常驻信息 | [水印](watermark.md) · [快捷键面板与浮动按钮](hud.md) |
| 在面板上旋转和缩放模型 | [ViewportFrame 预览](viewport.md) |
| 让用户保存自己的布局 | [导出、检查与恢复配置](configuration.md) |

## 窗口收起后

水印可以显示玩家名称、帧率、网络延迟、本地时间和自定义字段。支持换序动画和数值滚动，窄屏优先保留你指定的信息。手机上点键帽就能创建[屏幕快捷键](keybinds.md#屏幕快捷键)，长按半秒即可移动。

![主窗口隐藏后的紧凑水印、Hotkeys 和屏幕快捷键](screenshots/Aster-PocketHUD.jpg)

[设置水印](watermark.md) · [绑定显隐键](keybinds.md) · [查看 Luau 源码](https://github.com/Zhoufuz/AsterUI/blob/main/src/main.luau)
