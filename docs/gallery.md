# Aster UI 界面图集

[项目首页](../README.md) · [打开示例工程](../examples/AsterDemo.rbxl) · [开发手册](guide.md)

[布局](#窗口布局) · [导航](#标签与查找) · [操作](#按键与按钮) · [表单](#输入与选择) · [调色](#调色与数值) · [通知](#通知队列) · [预设](#配置与预设)

在 Roblox Studio 中运行示例，点窗口顶部的 **12** 切换页面。点击截图可查看原图。

## 窗口布局

手机竖屏时，「外观」页改为单列。桌面和手机横屏使用双列。手机截图来自 Studio 的 iPhone 17 Pro 模拟器。

<table>
  <tr>
    <td width="33%" align="center"><a href="screenshots/Aster-Mobile.png"><img src="screenshots/Aster-Mobile.png" alt="手机竖屏，窗口样式和背景效果上下排列" width="100%"></a></td>
    <td width="67%" align="center">
      <p><a href="screenshots/Aster.png"><img src="screenshots/Aster.png" alt="桌面双列外观设置和标签导航" width="100%"></a></p>
      <a href="screenshots/Aster-Landscape.png"><img src="screenshots/Aster-Landscape.png" alt="手机横屏，双列紧凑布局" width="100%"></a>
    </td>
  </tr>
</table>

## 标签与查找

点数字查看全部 12 个标签。点放大镜，输入「颜色」，用方向键选中结果，按 <kbd>Enter</kbd> 定位到控件。[查找接口](guide.md#快速查找)

<p align="center">
  <a href="screenshots/Aster-Tabs.png"><img src="screenshots/Aster-Tabs.png" alt="12 个标签的网格总览" width="49%"></a>
  <a href="screenshots/Aster-Find.png"><img src="screenshots/Aster-Find.png" alt="输入颜色后出现四个匹配结果" width="49%"></a>
</p>

## 按键与按钮

在「按键」页给窗口和查找功能分别绑定按键。图中演示了 <kbd>K</kbd> 和 <kbd>P</kbd>，初次运行时所有键位均为 `None`。在「按钮」页可以试用主次按钮、分体按钮和加载状态。[按键规则](guide.md#按键)

<p align="center">
  <a href="screenshots/Aster-Keys.png"><img src="screenshots/Aster-Keys.png" alt="窗口绑定 K，快速查找绑定 P" width="49%"></a>
  <a href="screenshots/Aster-Buttons.png"><img src="screenshots/Aster-Buttons.png" alt="保存与另存为并列，查看预设为带菜单的分体按钮" width="49%"></a>
</p>

在「弹窗」页点「三按钮弹窗」，可以直接保存或先给预设命名。点「打开二级菜单」再选「预设管理」，左上角箭头可返回上一级。[弹窗与二级菜单](guide.md#主按钮次要按钮和二级菜单)

<p align="center">
  <a href="screenshots/Aster-Dialog.png"><img src="screenshots/Aster-Dialog.png" alt="取消、命名保存和保存三个操作" width="49%"></a>
  <a href="screenshots/Aster-Submenu.png"><img src="screenshots/Aster-Submenu.png" alt="预设管理子菜单及返回按钮" width="49%"></a>
</p>

## 输入与选择

在「输入」页编写通知，标题和正文分别计数。清空标题后点「预览通知」可查看校验提示。点「通知类型」可以切换消息样式。[输入框接口](guide.md#输入框)

<p align="center">
  <a href="screenshots/Aster-Input.png"><img src="screenshots/Aster-Input.png" alt="正在编辑通知正文的多行输入框" width="49%"></a>
  <a href="screenshots/Aster-Dropdown.png"><img src="screenshots/Aster-Dropdown.png" alt="单选菜单用图标和颜色区分四种消息类型" width="49%"></a>
</p>

在「选择」页勾选多个通知类型，点「确定」提交。展开「直达标签」后，可以输入页码或名称筛选目标。[单选和多选](guide.md#下拉菜单与多选)

<p align="center">
  <a href="screenshots/Aster-MultiSelect.png"><img src="screenshots/Aster-MultiSelect.png" alt="多选菜单中已勾选成功和提示" width="49%"></a>
  <a href="screenshots/Aster-Search.png"><img src="screenshots/Aster-Search.png" alt="直达标签菜单及搜索框" width="49%"></a>
</p>

## 调色与数值

在「调色」页点「自定义色」打开色板。可以拖动色相条、输入 HEX 色值，或回到页内分别调节 RGB 三个通道。[调色盘接口](guide.md#调色盘)

<p align="center">
  <a href="screenshots/Aster-ColorPicker.png"><img src="screenshots/Aster-ColorPicker.png" alt="色板、色相、HEX、RGB 和预设颜色" width="49%"></a>
  <a href="screenshots/Aster-RGB.png"><img src="screenshots/Aster-RGB.png" alt="用红绿蓝三条滑块微调主题色" width="49%"></a>
</p>

在「数值」页拖动区间滑块的两端，限制「当前进度」的可调范围。点数值框可精确输入，长按加减按钮可连续修改增量。[数值控件](guide.md#数值与开关)

![区间为 10% 到 90%，进度为 70%，增量为 5](screenshots/Aster-Range.png)

## 通知队列

在「队列」页点「批量发送」。图中六条消息有三条正在显示，另三条排队等待。每条通知在出现后才开始倒计时。[通知接口](guide.md#通知)

![批量发送六条消息，右上角同时显示成功、提示与提醒](screenshots/Aster-Notifications.png)

## 配置与预设

在「预设」页给当前外观命名并保存。三个位置只在本次运行期间有效。跨会话使用时，导出 JSON 并自行保存，下次导入时可逐项核对更改。[配置与撤销](guide.md#配置预设与清理)

<p align="center">
  <a href="screenshots/Aster-Profiles.png"><img src="screenshots/Aster-Profiles.png" alt="已保存名为湖畔晨雾的外观预设" width="49%"></a>
  <a href="screenshots/Aster-Review.png"><img src="screenshots/Aster-Review.png" alt="导入前逐项对比五个设置的变化" width="49%"></a>
</p>

---

以上画面在 Roblox Studio 中拍摄。山湖背景和首页的控件并排展示仅用于预览，示例工程保留原有的树林场景。

[返回首页](../README.md) · [查看完整示例代码](../examples/AsterDemo.client.luau)
