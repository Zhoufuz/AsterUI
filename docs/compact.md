# 紧凑布局与交互控件

从 1.6 起，手机和桌面默认使用 `Density = "Compact"`。当前标签用主题色标出，分组标题比选项名更醒目，数值和说明文字使用较小字号。下面的示例沿用[快速接入](guide.md)中的 `ui`。

## 手机布局

![横屏中，窗口设置和快捷操作分列显示](screenshots/Aster-Phone-Landscape.jpg)

同一页有 17 项设置。在 Studio 的 iPhone 13 模拟器中，从页面顶部开始计数，只统计完整显示的控件行。竖屏从 8 项增加到 13 项，横屏从 8 项增加到 12 项。屏幕尺寸、名称长度和控件类型都会影响结果。

- 窄屏按顺序堆叠分组。两个相邻的短开关放得下时并排，各自都能点按。带设置菜单或附加按键的开关独占一行。
- 单滑块在空间充足时与名称、数值同行。精细步进、长名称和区间滑块保留独立轨道。指定 `Height` 可固定滑块行高。
- 标签按文字宽度分配空间。放不下时可以横向滑动，或点右侧的数字打开[全部标签](navigation.md)。

![竖屏中同时显示五个标签、十项窗口设置和三项快捷操作](screenshots/Aster-Phone-Portrait.jpg)

## 让短列用上空白区域

![窗口设置有十个控件，快捷操作只有一个。右下角接着显示窗口设置的最后四项。](screenshots/Aster-Density.jpg)

宽屏下，后续分组会排在较短的一列。两列仍相差较大时，末尾的长分组可以把完整的控件移到另一列，用原分组名和「续」标示。折叠原分组会同时收起两处内容。转到窄屏后，续排的控件回到原分组。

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

- `Density = "Comfortable"` 保留较大的点按区域和分组间距，窄屏开关每行一个。
- `Balance = false` 关闭续排、分组内双列和窄屏开关并排。后续分组仍优先放进短列。也可以在 `Group` 的第三个参数中只为一个分组关闭这些行为。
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
