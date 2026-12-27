local function spin(o, width)
    local st = stroke(o, Color3.new(1, 1, 1), 0)
    st.Thickness = width
    local g = new("UIGradient", {Color = ColorSequence.new(Theme.Accent, Theme.Accent2),
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1)})}, st)
    TweenService:Create(g, TweenInfo.new(1.6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
end

local function fullscreen(w, h)
    local veil = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 6, 10),
        BackgroundTransparency = 1, Active = true, ZIndex = 50}, Gui)
    tween(veil, 0.4, {BackgroundTransparency = 0.04})
    addCubes(veil, 14, 0.65)
    local box = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1}, veil)
    local sc = popIn(box, fit())
    local function close()
        tween(sc, 0.3, {Scale = 0.01})
        local view = veil:FindFirstChildOfClass("ViewportFrame")
        if view then tween(view, 0.3, {ImageTransparency = 1}) end
        task.wait(0.25)
        tween(veil, 0.35, {BackgroundTransparency = 1})
        task.wait(0.35)
        veil:Destroy()
    end
    return box, close
end

local function slideIn(box)
    local i = 0
    for _, o in ipairs(box:GetChildren()) do
        if o:IsA("GuiObject") then
            i = i + 1
            local goal = o.Position
            o.Position = goal + UDim2.fromOffset(0, 60)
            task.delay(i * 0.05, function() tween(o, 0.6, {Position = goal}, Enum.EasingStyle.Back) end)
        end
    end
end

