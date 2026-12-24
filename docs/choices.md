---
description: 在长列表中搜索，选择一项或勾选多项后一起提交。
---

# 下拉菜单与多选

以下代码接在[快速接入](guide.md)创建的设置面板后。用 `:Get()` 读取值时，`Dropdown` 返回单个选项，`MultiSelect` 返回已选项数组。

```luau
local kind = group:Dropdown({
    Label = "通知类型", Options = {"成功", "提示", "提醒", "错误"},
    Icons = {["成功"]="check", ["提示"]="info", ["错误"]="close"},
    Colors = {["成功"]=Color3.fromHex("367A65"), ["错误"]=Color3.fromHex("A85756")},
})
local channels = group:MultiSelect({
    Label = "接收范围", Options = {"队伍", "好友", "公会", "小组", "大厅", "观众"},
    Default = {"队伍", "好友"}, SearchPlaceholder = "查找接收范围",
    Changed = function(values) print(table.concat(values, "、")) end,
})
-- 更新候选项时可调用下面的方法
-- channels:SetOptions({"队伍", "公会", "全部"})
```

## 选项与搜索

![四种通知类型，单击一项立即应用](screenshots/Aster-Dropdown.jpg)

![选择主题时输入「山」缩小候选范围](screenshots/Aster-Search.jpg)

- `Options` 是非空字符串数组，名称需唯一。可按名称提供 `Icons` 或 `Colors`。只有颜色时渲染色点。单选点击即提交，多选点击“确定”才提交。“清空”只清除本次勾选。取消、关闭菜单或切页都会丢弃未确认的选择。
- 单选达到 7 项时自动显示搜索框。多选默认带搜索。用 `Search=true` 强制开启或 `Search=false` 关闭。搜索匹配文字片段，忽略首尾空格及英文字母大小写。
- 手机上可以在键盘展开时直接点选结果。点键盘的“完成”或轻点一次菜单外部，只会收起键盘，搜索词和未确认的勾选都会保留。再次点搜索框可继续输入，点菜单外部可关闭菜单。
- 手指滑出列表、划过底部按钮或沿菜单外缘滑动时，松手不会提交或取消选择。切换横竖屏或更新主题色时，菜单保持打开，已勾选的项目会保留。
- 电脑上用上下方向键移动，回车选择当前项，Esc 收起菜单。Roblox 也可能响应 Esc 打开系统菜单。
- `:Open()` 返回能否展开，`:IsOpen()` 查询状态，`:Close()` 收起并放弃草稿。控件隐藏、禁用、窗口最小化、切到别的页面或显示弹窗时无法展开。
- `:SetOptions(list)` 会关闭当前菜单，保留仍有效的值和默认值。已删除的单选项回退到首项，多选移除失效项。菜单依据安全区向上或向下展开，空间不足时居中，长列表可滚动。

## 多选草稿

- `group:Dropdown({Multi=true, ...})` 和 `group:MultiSelect({...})` 都可创建多选下拉框。设置 `MaxSelected` 限制最多选中几项。搜索后“全选”和“取消全选”只操作当前匹配项。达到上限时停止添加。“清空”作用于整个草稿，点击“确定”才提交。
- 收起时最多显示两个标签，剩余数量显示在标签后。点击标签文字展开菜单，点击叉号立即移除这一项。调用 `:ToggleOption(name)` 可切换单项，成功返回 true，达到上限或名称无效时返回 false。`:Clear()` 立即清空已提交的选项。

超过 32 项的下拉列表会复用可见行及附近几行。可用方向键逐项移动，PageUp、PageDown 逐屏移动。搜索、全选和已选项仍按完整数据处理。自定义脚本请调用控件的公共方法，不要依赖某个选项的 GUI 实例一直存在。

![勾选后点确定提交草稿](screenshots/Aster-MultiSelect.jpg)
