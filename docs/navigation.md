---
description: 用分组、置顶和搜索管理大量页面，让每位玩家都能调整自己的标签栏。
---

# 标签与查找

![可调整导航位置、选中样式、图标大小和角标](screenshots/Aster-Navigation.jpg)

## 添加标签

第一个标签创建后自动选中。主题色标出当前标签，切页时高亮块随文字宽度调整。长短标题混排时，短标题会让出多余空间。放不下时可以滑动标签栏、点击翻页箭头或打开带总数的入口。以下代码接在[快速接入](guide.md)创建的设置面板后。

```luau
for i = 2, 12 do
    local page = win:Tab("页面 " .. i)
    page:Group("内容", "stack"):Value({Label = "页码", Text = tostring(i)})
end

win:SelectTab(12)
-- 调用 win:ShowTabs() 可以打开标签总览
```

![12 个标签的总览](screenshots/Aster-Tabs.jpg)

## 子标签

一个页面里有多组设置时，用 `SubTab` 在内容区顶部添加一行子标签。列表过长时可横向滑动。每个子页单独保留滚动位置，切换主标签再回来仍停在上次选中的子页。

```luau
local video = win:Tab("画面", {Id = "video", Icon = "window"})
local basic = video:SubTab("基础", {Id = "basic", Icon = "sliders"})
local effects = video:SubTab({Title = "特效", Id = "effects", Icon = "palette"})

basic:Group("显示"):Toggle({Label = "全屏", Default = false})
effects:Group("光照"):Toggle({Label = "动态阴影", Default = true})

video:SelectSubTab("effects") -- 按 Id 定位
basic:Select() -- 同时切到所属主标签
```

- 子页支持 `Group`、`Custom`、`Actions`，最多支持三级标签（包含主标签）。同一父页下的子页 Id 必须唯一，省略时使用序号字符串。
- 主标签没有控件时默认选中第一个子页。直接加在主标签上的内容显示在“概览”，可在创建主标签时用 `OverviewTitle` 改名。
- `SelectSubTab(1)` 选中第一个子页，`SelectSubTab(0)` 返回概览。找不到目标时返回 `false`。
- `GetActiveSubTab()` 返回当前子页对象，概览或没有子页时返回 `nil`。搜索支持同时输入主标签名、子标签名和控件名。

给子标签传入 `Badge`，或调用 `effects:SetBadge({Text = "新", Tone = "Success"})` 动态更新。用 `effects:UpdateBadge({Text = 3})` 只改文字并保留样式，用 `effects:SetBadge(nil)` 移除。样式见[徽章](reference.md#徽章)。

## 三级标签

在二级标签上再次调用 `SubTab`，就能把“画面 / 特效”拆成“光照”和“阴影”。第三级使用下划线标记选中项，只有进入对应的二级标签时才显示。

![画面下的特效标签，当前选中光照，旁边有阴影、泛光和雾效](screenshots/Aster-ThirdTabs.jpg)

接在上面的子标签示例之后运行。`effects` 原来的“动态阴影”开关保留在“概览”中。

```luau
local light = effects:SubTab("光照", {Id = "light", Icon = "spark"})
local shadow = effects:SubTab("阴影", {Id = "shadow", Badge = "新"})
light:Group("环境光"):Toggle({Label = "自动曝光", Default = true})
shadow:Group("投影"):Toggle({Label = "柔和阴影", Default = true})

shadow:Select() -- 从其他页面也可以直达画面 / 特效 / 阴影
assert(video:GetActiveSubTab() == effects)
assert(effects:GetActiveSubTab() == shadow)
```

- `effects:SelectSubTab("light")` 进入光照，`effects:SelectSubTab(0)` 返回特效的概览。没有直接添加的控件时，概览隐藏，默认打开第一个三级标签。
- 各分支分别记住选中的子页和滚动位置。切回“特效”会恢复离开前的三级页。
- 不同父页可以各自使用相同的 Id。搜索框输入“画面 特效 阴影 柔和阴影”可以直接定位到开关。
- 创建三级标签后仍可添加 `Group`、`Custom` 和 `Actions`，不能再创建第四级标签。

## 标签页分组

用 `win:TabGroup()` 把相关页面放在一起。横向标签栏显示置顶页和当前组的页面，点组名打开总览。侧栏按组显示所有页面，点组名可折叠或展开。总览里点页面可以直接跳转，点分组标题回到该组上次浏览的页面。第一次进入时打开组内第一页。

下面的示例接在[导入模块](guide.md#导入模块)之后，单独创建一个窗口。

```luau
local win = ui.new({Name = "GroupedSettings", Title = "Aster"})
local appearance = win:TabGroup("界面")
local components = win:TabGroup("组件")

local preview = appearance:Tab("预览")
local theme = appearance:Tab("外观")
local hud = appearance:Tab("悬浮")
local controls = components:Tab("控件")
local list = components:Tab("列表")
local data = components:Tab("数据")

theme:Group("窗口", "window"):Toggle({Label = "显示阴影"})
theme:Select()
```

![点击组名打开分组总览，当前页面以主题色高亮](screenshots/Aster-TabGroups.jpg)

- `win:Tab("外观", "界面")` 和 `win:Tab("外观", appearance)` 都能往组里添加页面。同一窗口内重复调用 `win:TabGroup("界面")` 返回同一个组。
- `theme:SetTabGroup(components)` 把已有页面移入“组件”，保留控件和状态。传组名也可以。调用 `theme:SetTabGroup(nil)` 取消分组。
- `appearance:Select()` 返回切换到的页面。空组返回 `nil`，总览也会隐藏空组。组内可以横滑或用翻页箭头切换，`win:SelectTab(3)` 始终按整个窗口的创建顺序定位。
- 混用时，普通的 `win:Tab("设置")` 会列在“未分组”下。`page:Group()` 仍用于组织页面里的控件。

## 自定义导航

| 操作 | 桌面 | 触屏 |
| --- | --- | --- |
| 切换页面 | 单击标签 | 轻点标签 |
| 调整顺序 | 按住标签拖到插入线 | 长按约 0.4 秒，出现浮动标签后拖动 |
| 编辑、置顶、移动分组 | 右键标签 | 长按后松开 |
| 查看全部标签 | 点顶部的页面路径或组名 | 点组名或当前页名称 |

- 在宽屏下，点 Aster 旁边的按钮就能收起或展开侧栏。收起后悬停可以看到名称。没有专属图标的标签使用窗口图标。
- 拖到导航边缘可自动滚动。拖出导航区域再松手可取消。普通滑动只滚动列表。
- 置顶区跨组共用。取消置顶会回到所属组。要换到屏幕外的组，可以选「移至分组」。
- 右键或长按选择「编辑名称、图标和颜色」。可用内置图标或填入当前体验有权限使用的图片 ID。HEX 接受六位色值，清空色值后跟随主题色。

{% tabs %}
{% tab title="置顶" %}
![跨分组置顶的模型预览页](screenshots/Aster-Tabs-Pinned.jpg)
{% endtab %}
{% tab title="图标侧栏" %}
![折叠后的图标侧栏](screenshots/Aster-Tabs-Icons.jpg)
{% endtab %}
{% tab title="标签编辑器" %}
![设置显示名、角标、图标和强调色](screenshots/Aster-Tabs-Editor.jpg)
{% endtab %}
{% tab title="手机" %}
![长按页签后可以换组、移动或取消置顶](screenshots/Aster-Tabs-MobileMenu.jpg)
{% endtab %}
{% endtabs %}

### 设置位置和样式

| `Navigation.Position` | 标签位置 |
| --- | --- |
| `Auto`（默认） | 至少有 14 个标签，且可用宽度达到 880、高度达到 320 时显示左侧栏。其他情况使用顶部标签栏 |
| `Left`、`Right` | 始终使用指定的一侧。即使只有一个标签或在手机竖屏下，也会保留侧栏 |
| `Top`、`Bottom` | 始终使用顶部或底部横向标签栏 |

侧栏展开后如果控件区过窄，或可用高度不足，侧栏会临时缩成图标栏。此时顶部保留当前页入口和搜索。可用空间恢复后，侧栏回到上次手动选择的状态。拖动、置顶和当前页面都不受影响。

{% tabs %}
{% tab title="左侧 · 手机" %}
![竖屏左侧图标栏，右侧显示单列控件](screenshots/Aster-Side-Left.jpg)
{% endtab %}
{% tab title="右侧 · 手机" %}
![竖屏右侧图标栏，左侧显示单列控件](screenshots/Aster-Side-Right.jpg)
{% endtab %}
{% endtabs %}

```luau
win:SetNavigation({Position = "Right", Width = 184, CompactWidth = 52})
local compactNow = win:IsIconRail()
local userChoice = win:IsSidebarCollapsed()
```

`Style` 支持 `Solid`、`Soft` 和 `Line`。以下示例启用左侧栏，允许用户拖动、置顶和编辑标签。在 Studio 中将完整的 [AsterUI.rbxm](https://raw.githubusercontent.com/Zhoufuz/AsterUI/main/AsterUI.rbxm) 导入 `ReplicatedStorage`，保留 `Navigation`、`ViewportFrame`、`Watermark`、`Tooltips` 四个子模块。

```luau
local ui = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))
local win = ui.new({
    Title = "Aster",
    Navigation = {
        Position = "Left", Style = "Solid",
        Collapsed = false, Width = 177, CompactWidth = 56,
        Height = 40, Gap = 4, Radius = 11, IconSize = 19, FontSize = 18,
        Icons = true, Badges = true, Tooltips = true,
        Reorderable = true, Pinnable = true, Editable = true,
        LayoutFlag = "tabLayout",
    },
})
local uiPages = win:TabGroup("界面")
local theme = uiPages:Tab("外观", {Id = "theme", Icon = "palette", Pinned = true})
local preview = uiPages:Tab("预览", {Id = "preview", Icon = "cube", Badge = "3D"})
theme:Group("窗口", "window"):Toggle({Label = "显示阴影", Flag = "shadow"})
preview:Group("模型", "cube"):Value({Label = "显示模式", Text = "预览"})
```

使用稳定且唯一的字符串 `Id` 关联页面和导出的布局。省略时按创建序号生成。保留原有 `win:Tab("首页")` 写法。调整位置或样式时可以直接调用 `win:SetNavigation({Position = "Right", Style = "Line"})`。

### 内置图标

在标签或屏幕快捷键选项中填入 `Icon = "sun"` 即可使用。下图按行列出常用图标，名称从左到右排列。

![36 个内置图标实拍](screenshots/Aster-Icons.jpg)

1. `window`、`panel`、`grid`、`keyboard`、`home`、`settings`、`sun`、`moon`、`shield`
2. `lock`、`save`、`trash`、`palette`、`drop`、`edit`、`heart`、`eye`、`sound`
3. `bell`、`message`、`star`、`spark`、`bolt`、`layers`、`person`、`phone`、`camera`
4. `sliders`、`compass`、`clock`、`info`、`alert`、`search`、`check`、`close`、`reset`

### 保存和恢复布局

示例中的 `LayoutFlag = "tabLayout"` 将布局写入[导出的配置](configuration.md)。需要跨会话使用时，请保存导出的 JSON，下次创建好页面和分组后再导入。省略 `LayoutFlag` 时可单独读取和恢复布局。

| 接口 | 作用 |
| --- | --- |
| `win:SetSidebarCollapsed(true)`、`win:IsSidebarCollapsed()` | 切换或读取手动折叠偏好，临时收起不改变此值 |
| `win:IsIconRail()` | 当前是否显示图标栏。横向导航、展开的侧栏和最小化状态都返回 `false` |
| `preview:SetPinned(true)`、`preview:IsPinned()` | 设置或查询置顶 |
| `preview:MoveTo(1)` | 在当前组或置顶区移动到第一个位置 |
| `preview:SetTabGroup("工具")` | 更换所属组。传 `nil` 取消分组 |
| `preview:Edit()` | 在客户端打开编辑器 |
| `win:SelectTab(2)` | 始终选中第 2 个创建的页面 |
| `win:GetTabLayout()`、`win:SetTabLayout(layout)` | 读取或恢复折叠状态、置顶、顺序、分组、名称、图标、角标和强调色 |
| `win:ResetTabLayout()` | 恢复上述项目的初始值 |
| `win:ExportConfig(true)`、`win:ImportConfig(json)` | 设置 LayoutFlag 后，配置会包含标签布局。导入前应先创建对应的页面和分组 |

## 定位到控件

点标题栏的放大镜。输入多个关键词时，结果需同时包含每个词。例如，输入「背景 景深」可以找到下方示例里的「背景虚化」。按上下键移动，按回车或点击一行定位到目标。定位会展开折叠分组并滚动到该控件，不会执行查到的按钮操作。空白查询优先显示最近访问的 5 个目标，记录只保留在当前窗口。

```luau
group:Toggle({
    Label = "背景虚化", Flag = "blur",
    Keywords = {"模糊", "景深", "blur"},
})
group:Keybind({
    Label = "快速查找", Flag = "searchKey",
    Activated = function() win:OpenSearch() end,
})
local hits = win:Find("景深")
if hits[1] then win:Reveal(hits[1]) end
```

输入多个词时用空格分隔，例如「画面 背景」。完整名称优先，其次是名称前缀、名称中包含关键词的项目，再到别名和路径匹配。用上下键选择，回车定位，Esc 关闭。选择控件后会展开折叠的分组并短暂高亮目标。

```luau
local search = win:OpenSearch("背景", "Controls")
if search then
    search:SetScope("All")
    print(search:GetScope())
end
local recent = win:Find("", "Recent")
```

- `OpenSearch(query, scope)` 和 `Find(query, scope)` 默认搜索全部（`All`），也可以限定标签（`Pages`）、控件及页面操作（`Controls`）或最近定位过的五项（`Recent`）。最近记录仅保留在当前窗口。
- 已有其他弹窗时，`OpenSearch` 不会打开新面板。`Find` 返回包含 Page、Group、Frame、Label、Icon 和 Kind 的列表。Kind 为 Page 或 Control。对标签和页脚操作，Group 为空。
- 搜索范围包括标签组名、页面名称、页内分组标题、控件标签、Flag 和 Keywords，不检索文本框中的草稿或值。输入「界面 外观 阴影」可跨组找到上例中的开关。用 `Keywords` 传单个字符串或数组。控件、页脚动作或分组可设置 `Searchable=false`。已隐藏的控件会从结果中移除。

![搜索「背景」后按页面和分组定位到匹配控件](screenshots/Aster-Find.jpg)
