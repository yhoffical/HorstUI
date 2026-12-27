    local pill = button(Gui, UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(220, 58), Color3.new(1, 1, 1), 29)
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Visible = false
    pill.ClipsDescendants = true
    new("UIGradient", {Rotation = 20, Color = ColorSequence.new(Color3.fromRGB(8, 8, 12), Color3.fromRGB(34, 26, 62))}, pill)
    local edge = stroke(pill, Color3.new(1, 1, 1), 0)
    edge.Thickness = 1.5
    local light = new("UIGradient", {Color = ColorSequence.new(Theme.Accent, Theme.Accent2),
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.85), NumberSequenceKeypoint.new(1, 0)})}, edge)
    TweenService:Create(light, TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
    local orb = new("Frame", {BackgroundColor3 = Theme.Accent, Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(42, 42)}, pill)
    corner(orb, 21); spin(orb, 2)
    if Library.Logo then
        picture(orb, Library.Logo, UDim2.new(), UDim2.fromScale(1, 1), 21)
    else
        icon(orb, cfg.Icon or "box", 22, Theme.Text, UDim2.fromOffset(10, 10))
    end
    text(pill, name, 14, Theme.Text, UDim2.fromOffset(62, 11), UDim2.fromOffset(104, 18), true)
    text(pill, "Tap to open", 11, Theme.Sub, UDim2.fromOffset(62, 31), UDim2.fromOffset(104, 14))
    for i = 1, 4 do
        local bar = new("Frame", {BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromOffset(172 + i * 7, 29), Size = UDim2.fromOffset(3, 6)}, pill)
        corner(bar, 2)
        TweenService:Create(bar, TweenInfo.new(0.35 + i * 0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            {Size = UDim2.fromOffset(3, 24 - i * 2)}):Play()
    end
    movable(pill, pill)

    local function showPill()
        pill.Size = UDim2.fromOffset(58, 58)
        pill.Visible = true
        popIn(pill, 1)
        task.delay(0.2, function() tween(pill, 0.5, {Size = UDim2.fromOffset(220, 58)}, Enum.EasingStyle.Back) end)
    end

    local busy = false
    local function toggleWindow()
        if busy then return end
        busy = true
        if main.Visible then
            tween(scale, 0.22, {Scale = 0.01})
            task.delay(0.22, function()
                main.Visible = false
                showPill()
                busy = false
            end)
        else
            pill.Visible = false
            main.Visible = true
            popIn(main, fit())
            task.delay(0.3, function() busy = false end)
        end
    end
    local pressedAt
    connect(pill.InputBegan, function(i) if isPress(i) then pressedAt = pill.Position end end)
    connect(pill.Activated, function() if pill.Position == pressedAt then toggleWindow() end end)
    local function topButton(ic, x, fn)
        local b = button(top, UDim2.new(1, x, 0, 13), UDim2.fromOffset(30, 30), Theme.Card, 9)
        icon(b, ic, 16, Theme.Sub, UDim2.fromOffset(7, 7))
        connect(b.Activated, fn)
    end
    topButton("minus", -78, toggleWindow)
    topButton("x", -42, function()
        Window:Dialog({Title = "Close window", Content = "Are you sure you want to close the script?", Icon = "triangle-alert",
            Buttons = {{Title = "Cancel"}, {Title = "Close", Primary = true, Callback = function() Library:Destroy() end}}})
    end)
    connect(UIS.InputBegan, function(i, gp)
        if not gp and i.KeyCode == (cfg.ToggleKey or Enum.KeyCode.RightShift) then toggleWindow() end
    end)

    local function scroller(parent, pos, dim)
        local s = new("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, Position = pos, Size = dim,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y}, parent)
        new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, s)
        new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6)}, s)
        return s
    end

    local find = new("Frame", {BackgroundColor3 = Theme.Card, Position = UDim2.fromOffset(12, 58), Size = UDim2.fromOffset(142, 32)}, main)
    corner(find)
    icon(find, "search", 15, Theme.Sub, UDim2.fromOffset(10, 9))
    local query = new("TextBox", {BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0),
        Text = "", PlaceholderText = "Search", TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, find)
    local side = scroller(main, UDim2.fromOffset(10, 98), UDim2.new(0, 150, 1, -164))

