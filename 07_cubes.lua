-- 3d cubes in the background
local cubes = {}
local function addCubes(parent, count, fade)
    local view = new("ViewportFrame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0,
        ImageTransparency = fade, Ambient = Color3.fromRGB(100, 100, 130), LightDirection = Vector3.new(-1, -2, -1)}, parent)
    local cam = new("Camera", {CFrame = CFrame.new(0, 0, 26), FieldOfView = 50}, view)
    view.CurrentCamera = cam
    local rng = Random.new()
    for i = 1, count do
        local s = rng:NextNumber(1, 2.6)
        local part = new("Part", {Anchored = true, Size = Vector3.new(s, s, s), Color = Theme.Accent, Material = Enum.Material.SmoothPlastic}, view)
        table.insert(cubes, {part = part, view = view, phase = rng:NextNumber(0, 6), speed = rng:NextNumber(0.25, 0.7),
            pos = Vector3.new(-14 + 28 * (i - 0.5) / count, rng:NextNumber(-8, 8), rng:NextNumber(-6, 0))})
    end
end
connect(RunService.Heartbeat, function()
    local t = os.clock()
    for i = #cubes, 1, -1 do
        local c = cubes[i]
        if not c.view.Parent then
            table.remove(cubes, i)
        elseif c.view.Parent.Visible then
            local a = t * c.speed + c.phase
            c.part.CFrame = CFrame.new(c.pos + Vector3.new(0, math.sin(a) * 1.2, 0)) * CFrame.Angles(a, a * 1.3, 0)
        end
    end
end)

