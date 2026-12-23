---
description: 通过独立相机展示模型，并让玩家旋转、缩放和切换预览对象。
---

# 3D 模型预览

`group:ViewportFrame()` 在分组里创建一个带独立相机的 3D 预览区。用鼠标或手指拖动可以转动视角，加减按钮每次调整 25 个百分点，取景框按钮恢复初始角度和缩放。

![左侧预览相机，右侧切换模型、光照和背景](screenshots/Aster-Viewport.jpg)

## 创建预览

接在[快速接入](guide.md)的导入语句后。这个示例只使用 Roblox 内置零件，可以直接运行。

```luau
local win = ui.new({Title = "Aster"})
local tab = win:Tab("预览")
local group = tab:Group("模型预览", "cube")

local part = Instance.new("Part")
part.Size = Vector3.new(4, 2, 3)
part.Color = Color3.fromHex("2155F5")

local preview = group:ViewportFrame({
    Label = "样品",
    Model = part,
    Height = 260,
    Yaw = -25,
    Pitch = 16,
    Zoom = 1,
    AutoRotate = true,
    RotationSpeed = 24,
})
part:Destroy()

group:Toggle({
    Label = "自动旋转",
    Default = true,
    Changed = function(on) preview:SetAutoRotate(on) end,
})
```

控件会复制传入的对象，原件可以继续留在场景中。示例销毁的是临时创建的零件。传入已有的场景物体时，保留原件即可。

## 替换与清空

```luau
local model = workspace:FindFirstChild("DisplayModel")
if model then
    preview:SetModel(model):SetLabel(model.Name)
    preview:SetView(35, 20, 1.25)
else
    preview:Clear():SetLabel("等待选择")
end
```

- `Model` 接受含有可见零件的 `Model`、`BasePart`、`Tool` 或 `Folder`。未传入模型时显示 `EmptyText`，默认是「暂无模型」。
- 预览使用快照。原件发生变化后再次调用 `SetModel` 可更新副本。传入不支持的类型或没有可见零件的对象时，方法会抛出错误并保留已有预览。
- 复制时会移除副本中的脚本和 `Sound`。如果根对象的 `Archivable` 为 `false`，复制期间会临时开启并还原。不可复制的子对象不会出现在副本里。

## 参数与方法

| 参数 | 用法 |
| --- | --- |
| `Height` | 整行高度，最小 140。紧凑布局默认 242，宽松布局默认 278 |
| `Yaw`、`Pitch`、`Zoom` | 初始水平角、俯仰角和缩放倍数，默认 -26°、16° 和 1。俯仰限制在 -85° 到 85°，缩放限制在 0.5 到 3 倍 |
| `FieldOfView` | 相机垂直视场角，默认 35°，范围 10° 到 100° |
| `Interactive` | 默认开启。设置为 `false` 可隐藏工具栏并关闭手动旋转 |
| `AutoRotate`、`RotationSpeed` | 默认关闭自动旋转，速度为每秒 24°。负数反向旋转。关闭窗口动效或离开预览页会暂停自动旋转 |
| `BackgroundColor3` | 预览区渐变底色，省略时跟随窗口主题色 |
| `Ambient`、`LightColor`、`LightDirection` | 预览独立的环境光颜色、方向光颜色和光照方向 |

| 方法 | 效果 |
| --- | --- |
| `preview:SetModel(object)` | 换入副本，销毁上一个副本并恢复初始视角 |
| `preview:Clear()` | 清空模型，保留控件和相机 |
| `preview:GetModel()` | 获取当前预览副本。没有模型时返回 `nil` |
| `preview:Refresh()` | 调整副本的尺寸或位置后，重新计算取景范围 |
| `preview:GetView()` | 依次返回水平角、俯仰角和缩放倍数 |
| `preview:SetView(yaw, pitch, zoom)` | 调整视角，省略第三个参数会保留当前缩放 |
| `preview:SetZoom(1.5)`、`preview:ResetView()` | 单独调整缩放或恢复初始视角 |
| `preview:SetAutoRotate(true, 30)` | 开关自动旋转，可同时设置每秒旋转角度 |
| `preview:SetBackground(color)` | 调整背景色，传入 `nil` 恢复跟随主题 |

`group:Viewport()` 是简写。控件也支持 `SetLabel`、`SetVisible` 和 `SetEnabled`。需要自定义光照时可以访问 `preview.ViewportFrame`，相机和场景分别是 `preview.Camera` 和 `preview.WorldModel`。

![手机竖屏上方为收音机模型，下方为预览设置](screenshots/Aster-Viewport-Phone.jpg)
