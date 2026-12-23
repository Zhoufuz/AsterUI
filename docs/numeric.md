---
description: 按需要选择开关、滑块、区间、步进器和进度条。
---

# 开关与数值控件

以下代码接在[快速接入](guide.md)创建的设置面板后。区间滑块约束单滑块的取值，步进器允许逐次加减。

```luau
local opacity = group:Slider({
    Label = "透明度", Min = 0, Max = 100, Step = 0.5,
    Default = 60, Unit = "%", Ticks = 5,
    Changed = function(value) print(value) end,
    DragEnded = function(value, previous) print(previous, value) end,
})
local range = group:RangeSlider({
    Label = "可调范围", Min = 0, Max = 100,
    MinGap = 1, Default = {10, 90}, Flag = "bounds",
    Changed = function(pair) opacity:SetRange(pair[1], pair[2]) end,
})
local pair = range:Get()
opacity:SetRange(pair[1], pair[2])
local step = group:Stepper({Label="数量", Min=1, Max=20, Step=1, Default=5})
local shadow = group:Toggle({
    Label = "窗口投影", Default = true,
    Changed = function(on) win:SetShadow(on) end,
})
```

## 拖动与输入

选择单个值用 `Slider`，选择一段范围用 `RangeSlider`。数量变化有固定步长时，`Stepper` 的加减按钮更方便精确调整。

- [紧凑布局](compact.md)下，单滑块会根据名称、可用宽度和步长选择同行显示或独占一条轨道。用 `:SetLabel()` 改名、用 `:SetRange()` 改变范围或旋转屏幕都会重新排版。区间滑块始终保留独立轨道。
- 单滑块、区间滑块和步进器支持 `:SetRange(min, max, step)`。省略 step 会保留原步长。点数值框可精确输入，回车或失焦时提交。数值会对齐步长并限制在范围内，无法解析的文本会恢复成当前值。
- 调用 `:Get()` 时，单滑块返回数字，区间滑块返回按从小到大排列的两个数字组成的数组。可以拖动任一端点，也能分别输入数值。`MinGap` 设置两端最小间距，默认 0。`Ticks` 指定等分刻度数量，最多 24 段。`Color` 允许单独设置轨道强调色。
- `Changed` 在值变化时执行，`DragEnded` 只在拖动结束后执行。调用 `range:Increment(delta, 2)` 调整上限，索引为 1 时调整下限。`opacity:Increment()` 和 `step:Increment()` 默认增加一个步长。长按步进器的加减按钮可连续调整，设置 `Repeat=false` 关闭长按。
- 开关支持点按整行、拖动滑钮和调用 `shadow:Toggle()`。关闭过渡动画可调用 `win:SetMotion(false)`，恢复使用 `win:SetMotion(true)`。

![进度、滑块、区间滑块和步进器](screenshots/Aster-Range.jpg)
