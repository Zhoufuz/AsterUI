---
description: 适用于 Roblox 客户端的单文件 Luau 界面库。
---

# Aster UI

![Aster UI 的桌面窗口，常用页面置顶，其他标签按组排列](screenshots/Aster-Tabs-Pinned.jpg)

用一个 Luau 模块创建可拖动的磨砂窗口。宽屏下分组并排显示，窄屏下分组纵向排列，短开关可以两两并排。窗口、按键、通知和配置都在客户端运行。

## 从这里开始

| 你想做什么 | 阅读 |
| --- | --- |
| 创建带开关、滑块和快捷键的窗口 | [快速接入](guide.md) |
| 预览模型和工具，控制旋转与缩放 | [3D 模型预览](viewport.md) |
| 选择挂载位置，控制窗口显隐 | [窗口与挂载](window.md) |
| 设置图标侧栏、置顶和拖动排序 | [自定义导航](navigation.md#自定义导航) |
| 在多个标签中快速定位控件 | [标签与查找](navigation.md) |
| 找一个控件的参数和返回值 | [组件速查](reference.md) |
| 比较桌面和手机布局 | [界面图集](gallery.md) |

## 常用控件

![调色盘、多选下拉框和通知队列](screenshots/Aster-Components.png)

[颜色选择器](colors.md) 可以拖动试色或直接输入 HEX。[多选菜单](choices.md) 把勾选保留在草稿中，确认后才提交。[通知](notifications.md) 从实际显示时开始倒计时。

需要把设置带到下次运行时，给控件添加 `Flag`，再[导出和导入配置](configuration.md)。
