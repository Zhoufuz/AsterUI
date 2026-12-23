---
description: 从窗口到控件，按用途查找创建方法、返回值和更新接口。
---

# 组件速查

在[快速接入](guide.md)中，`win` 来自 `ui.new`，`tab` 来自 `win:Tab`，`group` 来自 `tab:Group`。表中的 `page` 指任意标签页。

## 找到合适的接口

| 目标 | 接口 |
| --- | --- |
| 创建窗口并缩放布局 | [窗口选项](window.md) · [手机布局](compact.md) |
| 找到一个标签或控件 | [标签导航与搜索](navigation.md) |
| 收起窗口后保留操作 | [水印](watermark.md) · [快捷按钮与 Hotkeys](hud.md) |
| 切换主题并保存 | [颜色选择器](colors.md) · [配置管理](configuration.md) |

## 窗口与页面

| 接口 | 主要参数与返回值 |
| --- | --- |
| [`win:Tab(title, options?)`](navigation.md#自定义导航) | 返回页面。可传 `Id`、`Icon`、`Badge`、`Pinned` 和 `Accent` 等选项。第二个参数也可传组名或标签组。 |
| `page:Select()`、`win:SelectTab(n)`、`win:ShowTabs()` | 切换到指定页、按创建序号切页、打开总览。 |
| `win:SetNavigation(opts)`、`win:SetSidebarCollapsed(bool)`、`win:IsSidebarCollapsed()` | 更新导航设置、设置或读取折叠偏好。 |
| `page:SetPinned(bool)`、`page:IsPinned()`、`page:MoveTo(n)`、`page:Edit()` | 设置或读取置顶状态、调整顺序、打开编辑器。 |
| [`win:GetTabLayout()`、`win:SetTabLayout(layout)`、`win:ResetTabLayout()`](navigation.md#保存和恢复布局) | 读取、应用或重置标签布局。 |
| [`win:TabGroup(name)`](navigation.md#标签页分组) | `tabs:Tab(title, options?)` 创建组内页面，`tabs:Select()` 回到上次浏览的页面。用 `page:SetTabGroup(tabs)` 移动已有页面，传 `nil` 取消分组。 |
| [`win:Watermark(opts)`](watermark.md) | 返回可拖动的水印。用 `Configure` 更新样式，`SetOrder` 调整顺序，`SetField` 更新单个值，`SetMotion` 控制动画。 |
| [`win:Hotkeys`、`win:QuickButton`](hud.md) | 快捷键面板和快捷按钮，支持独立显隐和位置调整。 |
| `page:Group(title, icon, opts)` | 宽屏双列，窄屏纵向排列。短开关可并排，详见[紧凑布局](compact.md)。支持 `Collapsible`、`Collapsed`、`group:Collapse(bool)`。 |
| `page:Custom(height)` | 返回可放置自定义内容的 Frame。 |
| `page:Actions(list)` | 页脚左右两个操作，右侧按钮设置 `Primary=true`。 |

## 交互与展示

| 组件 | 用法 |
| --- | --- |
| [`ViewportFrame`](viewport.md) | 用独立相机预览模型。支持拖动旋转、缩放、自动旋转、复位和运行时更换模型。 |
| [`Tags`、`ListBox`](compact.md) | 自由输入标签、常驻单选或多选列表。支持数量限制、筛选和配置保存。 |
| [`Rating`、`HoldButton`](compact.md) | 五星评分和长按确认。提前松开、移出或切页会取消长按。 |
| [`Banner`、`Table`](compact.md) | 可关闭的行内提示和支持排序、分页的表格。 |
| [`Button`、`Submenu`](buttons.md) | 配置 Activated、Secondary 或 Items。支持子菜单和加载状态。 |
| [`Keybind`](keybinds.md) | WindowToggle 用于显隐窗口，Target 用于切换布尔控件。 |
| `Toggle`、`Checkbox` | 布尔值。Toggle 支持内联 Keybind 与 Settings。 |
| `Slider`、`Stepper` | 数值，支持 Min、Max、Step。均可精确输入。Slider 支持 Unit 和 Ticks，Stepper 支持长按。 |
| `RangeSlider` | 区间数组，支持 MinGap 和两个可编辑的端点。 |
| `Progress` | 通过 Set 更新 0 到 100 的完成度。 |
| [`Dropdown`、`Radio`、`Segmented`](choices.md) | Options 为非空字符串数组，返回选中项。Dropdown 传 Search=true 启用搜索。 |
| [`MultiSelect`](choices.md) | 默认值、返回值都是数组。带搜索，点击确定才提交。单选下拉和多选均支持 SetOptions。 |
| [`Input`](input.md) | 字符串，失焦提交。支持单行、多行、计数、清空、草稿与校验。 |
| [`Colors`、`ColorPicker`](colors.md) | 返回 Color3。前者提供一组色板，后者支持 HSV 拖动、RGB、HEX、试色与最近用色。 |
| `Summary` | 带图标色块的摘要行。指定 Label、Text、Color、Icon，后续用 `:Set(title, description, color)` 更新。 |
| `Value`、`Paragraph`、`Divider` | Value 返回 TextLabel，直接更新 Text。Paragraph 用 Set 更新正文。Divider 直接传分隔文字。 |

## 读取和更新控件

表中的值类型指调用 `:Get()` 后读到的值。除特别说明外，组件挂在 Group 上，传入包含 `Label` 的参数表。值控件用 `Default` 初始化，用 `Changed=function(value, previous) ... end` 接收变化。支持 `:Get()`、`:Set(v)`、`:Set(v,true)` 静默设置、`:Reset()`、`:SetVisible(bool)`、`:SetEnabled(bool)`。初始值不会触发 Changed。

窗口控制见[窗口与挂载](window.md)，通知、确认和输入弹窗分别见[通知队列](notifications.md)和[按钮、菜单与弹窗](buttons.md)。
