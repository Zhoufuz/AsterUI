# 标签与查找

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

![12 个标签的总览](screenshots/Aster-Tabs.png)

## 标签页分组

用 `win:TabGroup()` 把相关页面放在一起。标签栏左侧显示当前组名，右侧只显示本组的页面。点组名打开总览，点具体页面直接跳转，点分组标题回到该组上次浏览的页面。第一次进入时打开组内第一页。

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
- 混用时，普通的 `win:Tab("设置")` 会列在“未分组”下。所有页面都未分组时保留原来的标签栏。`page:Group()` 仍用于组织页面里的控件。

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

- `win:OpenSearch("初始文字")` 打开查找弹窗，已有其他模态弹窗时不打开。`win:Find(query)` 返回包含 Page、Group、Frame、Label 和 Icon 的结果列表。对标签和页脚操作，Group 为空。
- 搜索范围包括标签组名、页面名称、页内分组标题、控件标签、Flag 和 Keywords，不检索文本框中的草稿或值。输入「界面 外观 阴影」可跨组找到上例中的开关。用 `Keywords` 传单个字符串或数组。控件、页脚动作或分组可设置 `Searchable=false`。已隐藏的控件会从结果中移除。

![搜索颜色时，结果包含标签、分组和控件名](screenshots/Aster-Find.png)
