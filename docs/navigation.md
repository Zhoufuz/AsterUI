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
- 搜索范围包括标签名称、分组标题、控件标签、Flag 和 Keywords，不检索文本框中的草稿或值。用 `Keywords` 传单个字符串或数组。控件、页脚动作或分组可设置 `Searchable=false`。已隐藏的控件会从结果中移除。

![搜索颜色时，结果包含标签、分组和控件名](screenshots/Aster-Find.png)
