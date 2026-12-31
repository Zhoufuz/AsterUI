---
description: 在桌面和手机上比较同一组件的布局与交互状态。
---

# 界面图集

所有图像均来自 Roblox Studio。手机画面在 iPhone 17 Pro 模拟器中拍摄。背景、预设名称和示例键位由演示脚本提供。

## 窗口布局

同一套外观设置在桌面上并排显示，竖屏时按组向下排列。[手机布局](compact.md)

{% tabs %}
{% tab title="桌面" %}
![窗口设置与快捷操作](screenshots/Aster-Desktop.jpg)
{% endtab %}
{% tab title="手机竖屏" %}
![相邻开关并排，长控件独占一行](screenshots/Aster-Phone-Portrait.jpg)
{% endtab %}
{% tab title="手机横屏" %}
![顶部标签和两组设置同屏](screenshots/Aster-Phone-Landscape.jpg)
{% endtab %}
{% endtabs %}

## 自定义标签

[导航设置](navigation.md)可以让用户自己选择侧栏位置、显示名、图标和颜色。

{% tabs %}
{% tab title="置顶" %}
![跨组置顶的模型预览](screenshots/Aster-Tabs-Pinned.jpg)
{% endtab %}
{% tab title="折叠" %}
![只显示图标的侧栏](screenshots/Aster-Tabs-Icons.jpg)
{% endtab %}
{% tab title="编辑" %}
![名称、图标与强调色编辑器](screenshots/Aster-Tabs-Editor.jpg)
{% endtab %}
{% tab title="手机菜单" %}
![长按标签后打开菜单](screenshots/Aster-Tabs-MobileMenu.jpg)
{% endtab %}
{% endtabs %}

## 标签与查找

点组名打开总览，或用[快速查找](navigation.md#定位到控件)直接定位到具体控件。

{% tabs %}
{% tab title="全部标签" %}
![12 个标签的网格总览](screenshots/Aster-Tabs.jpg)
{% endtab %}
{% tab title="分组" %}
![按组列出 20 个标签](screenshots/Aster-TabGroups.jpg)
{% endtab %}
{% tab title="搜索" %}
![在控件范围搜索背景并查看所属页面和分组](screenshots/Aster-Find.jpg)
{% endtab %}
{% endtabs %}

## 水印和快捷操作

[调整水印](watermark.md)或[配置悬浮面板](hud.md)，主窗口隐藏后也能看到状态。

{% tabs %}
{% tab title="水印" %}
![浅色、深色与紧凑样式](screenshots/Aster-Watermark.jpg)
{% endtab %}
{% tab title="桌面" %}
![水印、磨砂快捷键面板和浮动按钮](screenshots/Aster-HUD.jpg)
{% endtab %}
{% tab title="手机" %}
![窄屏水印与快捷操作](screenshots/Aster-HUD-Phone.jpg)
{% endtab %}
{% tab title="侧边对齐" %}
![右侧键名和数值](screenshots/Aster-Hotkeys-Right.jpg)
{% endtab %}
{% endtabs %}

## 模型预览

[ViewportFrame](viewport.md) 使用独立相机，支持旋转、缩放和复位。

{% tabs %}
{% tab title="相机" %}
![桌面预览即时相机](screenshots/Aster-Viewport.jpg)
{% endtab %}
{% tab title="收音机" %}
![手机竖屏上的收音机模型](screenshots/Aster-Viewport-Phone.jpg)
{% endtab %}
{% endtabs %}

## 按键与按钮

图中按键由演示脚本指定，默认值是 `None`。[按键绑定](keybinds.md) · [菜单与弹窗](buttons.md)

{% tabs %}
{% tab title="按键" %}
![窗口显隐、补光与参考线的按键绑定](screenshots/Aster-Keys.jpg)
{% endtab %}
{% tab title="按钮" %}
![主次按钮和加载状态](screenshots/Aster-Buttons.jpg)
{% endtab %}
{% tab title="二级菜单" %}
![窗口子菜单和返回键](screenshots/Aster-Submenu.jpg)
{% endtab %}
{% tab title="弹窗" %}
![取消、另存为和保存](screenshots/Aster-Dialog.jpg)
{% endtab %}
{% endtabs %}

## 输入与选择

[输入框](input.md)支持多行正文。[多选下拉框](choices.md)在确认前保留选择草稿。

{% tabs %}
{% tab title="文本" %}
![带计数的标题与正文](screenshots/Aster-Input.jpg)
{% endtab %}
{% tab title="单选" %}
![四种通知类型](screenshots/Aster-Dropdown.jpg)
{% endtab %}
{% tab title="筛选" %}
![用山字匹配主题](screenshots/Aster-Search.jpg)
{% endtab %}
{% tab title="多选" %}
![已选中队伍和好友](screenshots/Aster-MultiSelect.jpg)
{% endtab %}
{% endtabs %}

## 调色与数值

[颜色选择器](colors.md)支持 HEX、RGB 和 HSV。[数值控件](numeric.md)适合设定范围、进度和数量。

{% tabs %}
{% tab title="色板" %}
![原色与试色对照、HSV 通道和常用色](screenshots/Aster-ColorPicker.jpg)
{% endtab %}
{% tab title="RGB" %}
![手动设置红绿蓝通道](screenshots/Aster-RGB.jpg)
{% endtab %}
{% tab title="区间" %}
![区间滑块、步进器和进度条](screenshots/Aster-Range.jpg)
{% endtab %}
{% tab title="反馈" %}
![星级评分、长按按钮与标签](screenshots/Aster-Feedback.jpg)
{% endtab %}
{% endtabs %}

## 通知与配置

[通知队列](notifications.md)只为可见消息计时。导入带有 `Flag` 的[配置](configuration.md)前，可以先核对每项变更。

{% tabs %}
{% tab title="通知" %}
![浅色和深色通知，包含任务进度与操作按钮](screenshots/Aster-Notifications.jpg)
{% endtab %}
{% tab title="另存为" %}
![使用输入弹窗命名预设](screenshots/Aster-Profiles.jpg)
{% endtab %}
{% tab title="检查更改" %}
![确认导入前逐项比较旧值与新值](screenshots/Aster-Review.jpg)
{% endtab %}
{% endtabs %}
