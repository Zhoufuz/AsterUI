-- Run "lune run tools/build.luau" from the repository root.
-- The standalone source stays self-contained. Studio enforces a 200,000 byte
-- limit on .Source, so tagged sections become child modules in the model.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local function module(name, source)
    assert(#source < 200000, name .. " exceeds Studio's Source limit")
    luau.compile(source)
    local m = roblox.Instance.new("ModuleScript")
    m.Name, m.Source = name, source
    print(name, #source)
    return m
end

local source = fs.readFile("src/main.luau"):gsub("\r\n", "\n")
luau.compile(source)
local children = {}
local main = source:gsub("%-%- @studio (%w+) ([^\n]+)\n(.-)\n%-%- @endstudio", function(name, args, body)
    local code = "return function(" .. args .. ")\n" .. body .. "\nend\n"
    table.insert(children, module(name, code))
    return 'require(script:WaitForChild("' .. name .. '"))(' .. args .. ')'
end)
assert(#children > 0 and not main:find("@studio"), "Invalid Studio module boundaries")
local root = module("AsterUI", main)
for _, child in children do child.Parent = root end
local bytes = roblox.serializeModel({root})
local copy = roblox.deserializeModel(bytes)[1]
assert(copy.Source == root.Source)
for _, child in children do assert(copy[child.Name].Source == child.Source) end
fs.writeFile("AsterUI.rbxm", bytes)
