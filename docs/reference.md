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
| [`page:SubTab(title, options?)`](navigation.md#三级标签) | 在主标签或二级标签上创建下一层。用 `SelectSubTab(id)` 切换，`GetActiveSubTab()` 读取当前选中的直接子页。 |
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
| [`Keybind`](keybinds.md) | 支持[屏幕快捷键](keybinds.md#屏幕快捷键)、键位搜索、按下切换、按住生效和单次触发。 |
| `Toggle`、`Checkbox` | 布尔值。Toggle 支持内联 Keybind 与 Settings。 |
| `Slider`、`Stepper` | 数值，支持 Min、Max、Step。均可精确输入。Slider 支持 Unit 和 Ticks，Stepper 支持长按。 |
| `RangeSlider` | 区间数组，支持 MinGap 和两个可编辑的端点。 |
| `Progress` | 通过 Set 更新 0 到 100 的完成度。 |
| [`Dropdown`、`Radio`、`Segmented`](choices.md) | Options 为非空字符串数组，返回选中项。Dropdown 传 Search=true 启用搜索。 |
| [`MultiSelect`](choices.md) | 默认值、返回值都是数组。带搜索，点击确定才提交。单选下拉和多选均支持 SetOptions。 |
| [`Input`](input.md) | 字符串，失焦提交。支持单行、多行、计数、清空、草稿与校验。 |
| [`Colors`、`ColorPicker`](colors.md) | 返回 Color3。前者提供一组色板，后者支持 HSV 拖动、RGB 和 HSV 数值输入、HEX、试色与最近用色。 |
| `Summary` | 带图标色块的摘要行。指定 Label、Text、Color、Icon，后续用 `:Set(title, description, color)` 更新。 |
| `Value`、`Paragraph`、`Divider` | Value 返回 TextLabel，直接更新 Text。Paragraph 用 Set 更新正文。Divider 直接传分隔文字。 |

## 徽章

用 `group:Badge` 单独显示状态，或在开关、按钮、下拉框和[子标签](navigation.md#子标签)上设置 `Badge`。主标签沿用文字或数字角标。更新徽章不会改变控件的值，也不会触发 `Changed`。

```luau
local status = group:Badge({
    Label = "服务器", Text = "在线", Icon = "check",
    Tone = "Success", Height = 22, Radius = 8,
})
local feature = group:Toggle({
    Label = "实验功能", Default = false,
    Badge = {Text = "Beta", Tone = "Purple", Style = "Outline"},
})
local inbox = tab:SubTab("消息", {
    Badge = {Text = 126, Max = 99, HideZero = true, Tone = "Danger", Style = "Solid"},
})

status:Update({Text = "维护中", Tone = "Warning", Icon = "clock"})
feature:UpdateBadge({Visible = false}) -- 暂时隐藏，保留样式
feature:UpdateBadge({Visible = true})
inbox:UpdateBadge({Text = 0}) -- 自动隐藏
inbox:UpdateBadge({Text = 128}) -- 恢复显示 99+
```

### 更新方式

- `SetBadge(value)` 替换整个徽章。传字符串或数字显示文字，传 `true` 显示圆点，传 `nil` 或 `false` 移除。
- `UpdateBadge({ ... })` 只改指定字段。用 `Icon = false` 清除图标，用 `Dot = false` 退出圆点模式。
- `GetBadge()` 返回当前设置。数字保留原值，表返回浅拷贝。独立徽章还提供简写 `Set`、`Update` 和 `Get`。

### 外观与布局

在创建窗口时传入 `BadgeDefaults = {Radius = 7, Gap = 8}` 即可统一样式。单个徽章的同名选项优先。尺寸单位为窗口缩放前的像素。

| 选项 | 用法 |
| --- | --- |
| `Text`、`Max`、`HideZero` | 数字超过上限时加上 `+`，例如 `Max = 99`。默认显示 0。计数请传数字。 |
| `Style`、`Tone` | 样式有 `Soft`（默认）、`Solid` 和 `Outline`。色调有 `Info`、`Success`、`Warning`、`Danger`、`Neutral`、`Purple`。未指定时跟随主题。兼容 `Solid = true`。 |
| `Color`、`Background`、`TextColor` | 分别指定主题色、底色和文字色，使用 `Color3`。可用 `Transparency` 调整背景透明度，范围为 0 到 1。 |
| `BorderColor`、`BorderWidth`、`Radius` | 描边颜色、粗细（0–3）和圆角半径。描边样式默认 1 像素。 |
| `Icon`、`IconSize` | 内置图标名或 Roblox 图片资源 ID。省略文字可只显示图标。图标默认 14 像素。 |
| `Font`、`TextSize`、`Height` | 默认使用 `Enum.Font.BuilderSansBold`、字号 13、高度 20。高度范围 14–26，字号和图标会限制在高度内。 |
| `Padding`、`Gap` | 左右内边距 2–20，默认 8。与标题的间距 0–20，默认 7。 |
| `MinWidth`、`MaxWidth` | 限制徽章宽度。默认最大宽度 98，可设为 24–180。 |
| `Dot`、`DotSize` | 圆点模式使用主题色。直径 4–16，默认 8。 |
| `Align`、`Overflow` | 控件标题旁可选 `Inline` 或 `Right`。空间不足时默认缩成圆点，也可选 `Hide` 或 `Truncate`。子标签随徽章宽度伸展，可横向滚动。 |
| `Visible`、`Animate` | 设为 `false` 可隐藏徽章或关闭更新动画。独立行顶层的 `Visible` 控制整行，只隐藏徽章请用 `UpdateBadge`。 |

## 控件提示

在创建控件时传入 `Tooltip`。鼠标悬停 0.38 秒或用手指长按 0.52 秒后显示。查看说明后松手，这次长按不会切换开关、打开下拉菜单或执行按钮。手机端松手后提示保留 2.6 秒，轻点其他位置、滚动页面或切换标签会提前关闭。

![桌面端悬停在不透明度滑块上，显示带标题、图标和富文本的说明](screenshots/Aster-Tooltip-Desktop.jpg)

把下面的例子接在[创建设置面板](guide.md#创建设置面板)之后。

```luau
local blur = group:Toggle({
    Label = "背景虚化",
    Tooltip = "柔化窗口背后的场景，方便阅读。",
})

local opacity = group:Slider({
    Label = "窗口透明度",
    Min = 0, Max = 65, Default = 10, Unit = "%",
    Tooltip = {
        Title = "窗口透明度", Icon = "eye",
        Text = '调高数值可以看清背景。建议使用 <font color="#92C4FF">5% 到 20%</font>。',
        Placement = "Top", MaxWidth = 260,
    },
    Changed = function(n) win:SetGlass(1 - n/100) end,
})
```

`Tooltip` 可以是字符串，或包含 `Text` 的表。标题 `Title` 和正文 `Text` 支持富文本。主按钮与 `Secondary` 可以分别填写 `Tooltip`。长按确认按钮会额外显示一个说明按钮，点击它可以单独查看提示。滑块轨道、输入区、开关滑钮和 3D 预览中的拖动手势保留原功能，在手机上长按控件名称查看提示。

{% tabs %}
{% tab title="更新控件" %}
```luau
blur:SetTooltip({Title = "背景", Text = "关闭后恢复清晰画面。", Theme = "Light"})
local spec = blur:GetTooltip()
blur:ShowTooltip()
-- 需要关闭时调用 blur:HideTooltip()
-- 要移除说明，调用 blur:SetTooltip(nil)
```

`GetTooltip()` 返回控件设置的副本，未设置时返回 `nil`。`ShowTooltip()` 在目标可见时立即显示。对于直接返回实例的控件，可以用 `win:SetTooltip(guiObject, "说明")` 绑定到窗口内的对象，例如 `Value` 返回的文字标签。自定义按钮的点击逻辑由你的脚本处理。
{% endtab %}
{% tab title="窗口默认值" %}
```luau
win:SetTooltips({
    Delay = 0.3, TouchDelay = 0.55, TouchDuration = 3,
    Theme = "Dark", Placement = "Auto", MaxWidth = 300, TextSize = 15,
})
-- 关闭或恢复所有控件提示
win:SetTooltips(false)
win:SetTooltips(true)
```

也可以在 `ui.new` 中传入 `Tooltips` 表或布尔值。单独给控件设置的样式优先。图标侧栏的标签名称由 `Navigation.Tooltips` 独立控制。
{% endtab %}
{% tab title="手机长按" %}
![长按主题色标签，浅色提示卡在上方显示](screenshots/Aster-Tooltip-Phone.jpg)
{% endtab %}
{% endtabs %}

| 选项 | 默认值 | 说明 |
| --- | --- | --- |
| `Theme`、`Accent` | `Dark`、跟随窗口 | 浅色可选 `Light`。强调色传入 `Color3` |
| `Icon` | 带标题时显示信息图标 | 内置图标名、图片 ID 或 `false` |
| `Placement` | `Auto` | 支持 `Top`、`Bottom`、`Left`、`Right`。空间不足时自动换边 |
| `MaxWidth`、`TextSize` | 292、15 | 宽度上限 120 到 600，正文字号 12 到 22 |
| `Delay`、`TouchDelay` | 0.38、0.52 | 单位为秒。悬停允许 0 到 5，长按允许 0.25 到 3 |
| `TouchDuration` | 2.6 | 松手后保留 0 到 15 秒。设为 0 则立即关闭 |

## 读取和更新控件

表中的值类型指调用 `:Get()` 后读到的值。除特别说明外，组件挂在 Group 上，传入包含 `Label` 的参数表。值控件用 `Default` 初始化，用 `Changed=function(value, previous) ... end` 接收变化。支持 `:Get()`、`:Set(v)`、`:Set(v,true)` 静默设置、`:Reset()`、`:SetVisible(bool)`、`:SetEnabled(bool)`。初始值不会触发 Changed。

窗口控制见[窗口与挂载](window.md)，通知、确认和输入弹窗分别见[通知队列](notifications.md)和[按钮、菜单与弹窗](buttons.md)。
