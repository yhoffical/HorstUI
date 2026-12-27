local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 10)}, o) end
local function stroke(o, c, t) return new("UIStroke", {Color = c or Theme.Stroke, Transparency = t or 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
local function shade(o, rot) new("UIGradient", {Rotation = rot or 25, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 155, 215))}, o) end
-- two color gradient, follows the theme
local paints = {}
local function colors()
    return ColorSequence.new(Theme.Accent, Theme.Accent2)
end
local function paint(o, rot)
    o.BackgroundColor3 = Color3.new(1, 1, 1)
    local g = new("UIGradient", {Rotation = rot or 0, Color = colors()}, o)
    table.insert(paints, g)
    return g
end

local function tween(o, t, props, style)
    TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint), props):Play()
end
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Library.Connections, c)
    return c
end
local function run(fn, ...)
    if not fn then return end
    task.spawn(function(...)
        local ok, err = pcall(fn, ...)
        if not ok then Library:Notify({Title = "Script error", Content = tostring(err), Type = "error"}) end
    end, ...)
end

