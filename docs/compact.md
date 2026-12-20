# 紧凑布局与交互控件

从 Aster UI 1.4 起，桌面默认使用紧凑布局，支持触摸的设备默认保留较大的点击区域。下面的示例沿用快速接入中的 `ui`。

## 让短列用上空白区域

![窗口设置有十个控件，快捷操作只有一个。右下角接着显示窗口设置的最后四项。](screenshots/Aster-Density.jpg)

宽屏下，后续分组会排在较短的一列。两列仍相差较大时，末尾的长分组可以把完整的控件移到另一列，用原分组名和「续」标示。折叠原分组会同时收起两处内容。切换到窄屏后，所有控件按创建顺序回到单列。

只有一个分组且至少有四个可见控件时，宽屏下可以在分组内部分两列。`page:Custom()` 和页脚始终从两列下方开始。

```luau
local win = ui.new({
    Title = "Aster",
    Density = "Compact",
    Balance = true,
    TransitionTime = 0.28,
})
local tab = win:Tab("偏好")
local left = tab:Group("操作", "controls", {Collapsible = true})
local right = tab:Group("主题", "bookmark")
```

- `Density = "Comfortable"` 保留宽松的行高和分组间距。省略参数会随设备选择。
- `Balance = false` 让控件留在原分组内。后续分组仍优先放进短列。也可以在 `Group` 的第三个参数中只为一个分组关闭续排。
- `FullWidth = true` 让一个分组独占整行，适用于长文或较宽的表格。
- `TransitionTime` 范围为 0 到 1 秒。设为 0 可直接切页。快速切换标签时保留每页的滚动位置。调用 `win:SetMotion(false)` 会结束正在进行的切页和折叠。

## 评分、长按确认与提示条

![提示条、星级评分、长按清空和自定义标签输入](screenshots/Aster-Feedback.jpg)

```luau
local tip = left:Banner({
    Label = "体验反馈", Type = "info",
    Text = "点星星评分，再点一次可取消。",
})
local score = left:Rating({Label = "体验评分", Flag = "rating", Default = 4})
local clear = left:HoldButton({
    Label = "长按清空评分", Danger = true, Duration = 0.9,
    Activated = function()
        score:Set(0)
        tip:Set("评分已清空", "可以重新点选星星。", "success"):SetVisible(true)
    end,
})
```

`Rating` 使用 0 到 5 的整数，0 表示未评分。`Banner` 支持 `info`、`success`、`warning`、`error`。设置 `Dismissible = false` 可隐藏关闭按钮，点击关闭时调用 `Dismissed`。

`HoldButton` 默认需要按住 1 秒，允许 0.25 到 30 秒。提前松开、移出按钮、失去焦点、切页或禁用都会取消，也可以调用 `clear:Cancel()`。关闭动画不会缩短确认时间。

## 标签和常驻列表

```luau
local tags = right:Tags({
    Label = "标签", Flag = "tags", Default = {"森林", "晨雾"},
    MaxTags = 6, MaxLength = 12,
})
local ok, reason = tags:Add("溪流")
if not ok then warn(reason) end
tags:Remove("森林")

local favorites = right:ListBox({
    Label = "收藏主题", Flag = "themes", Multi = true,
    Options = {"晨雾", "松林", "月光", "青空", "湖泊", "暖砂"},
    Default = {"晨雾"}, Rows = 4, MaxSelected = 3,
    Changed = function(values) print(table.concat(values, "、")) end,
})
favorites:Choose("湖泊")
favorites:Search("湖")
```

标签输入支持回车或点击加号提交，点击已有标签删除。空白、重复、超长和超出上限的内容会被拒绝。默认最多 8 个标签，每个最多 20 个字符。

`ListBox` 默认单选，返回字符串。多选返回数组，选择立即生效。`Rows` 可设置 2 到 12 行，长列表滚动时复用可见行。默认显示筛选框，可设置 `Search = false` 隐藏。`:Search("")` 清除筛选，`:SetOptions(list)` 更新选项并保留仍有效的选择。

以上评分、标签和常驻列表都支持 `:Get()`、`:Set()`、`:Reset()`、`Changed` 和使用 `Flag` 保存配置。

## 排序与分页

```luau
local page = win:Tab("数据")
local library = page:Group("主题库", "table", {FullWidth = true})
local grid = library:Table({
    Label = "主题使用情况", Columns = {"名称", "版本", "使用次数"},
    Rows = {{"晨雾", 2, 37}, {"松林", 1, 125}, {"湖泊", 3, 9}},
    PageSize = 2,
    Activated = function(row, index) print(index, row[1]) end,
})
grid:Sort(3, true)
grid:SetPage(2)
local current, total = grid:GetPage()
```

表格支持 2 到 4 列，每页可显示 1 到 12 行。点击列名切换升降序，数字按数值比较。相同值保留原始顺序。`:Sort()` 恢复输入顺序，`:SetRows(rows)` 替换数据并回到第一页。行回调收到数据副本和原始行号。表格数据不写入窗口配置。
