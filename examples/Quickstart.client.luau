local ui = require(game:GetService("ReplicatedStorage"):WaitForChild("AsterUI"))

local window = ui.new({Name = "AsterQuickstart", Title = "Aster", Opacity = 0.8})
local page = window:Tab("设置")
local group = page:Group("窗口", "sliders")

group:Toggle({
    Label = "显示投影", Default = true,
    Changed = function(on) window:SetShadow(on) end,
})

group:Slider({
    Label = "不透明度", Min = 35, Max = 100, Default = 80, Unit = "%",
    Changed = function(value) window:SetGlass(value / 100) end,
})

group:Keybind({Label = "显示或隐藏窗口", WindowToggle = true})
