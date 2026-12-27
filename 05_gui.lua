local Gui = new("ScreenGui", {Name = HttpService:GenerateGUID(false), ResetOnSpawn = false,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999})
local parented = pcall(function() Gui.Parent = (gethui and gethui()) or service("CoreGui") end)
if not parented or not Gui.Parent then Gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

local function fit()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    return math.clamp(math.min(vp.X / 640, vp.Y / 430), 0.55, 1)
end
local function popIn(o, goal)
    local s = o:FindFirstChildOfClass("UIScale") or new("UIScale", {}, o)
    s.Scale = goal * 0.75
    tween(s, 0.45, {Scale = goal}, Enum.EasingStyle.Back)
    return s
end

