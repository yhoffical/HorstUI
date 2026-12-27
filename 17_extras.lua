    local Window, current = {}, nil

    local me_ = Players.LocalPlayer
    local profile = new("Frame", {BackgroundColor3 = Theme.Card, Position = UDim2.new(0, 12, 1, -58), Size = UDim2.fromOffset(142, 48)}, main)
    corner(profile, 12); stroke(profile, nil, 0.6)
    local avatar = new("ImageLabel", {BackgroundColor3 = Theme.Side, Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(32, 32)}, profile)
    corner(avatar, 16); stroke(avatar, Theme.Accent, 0.2)
    text(profile, me_.DisplayName, 12, Theme.Text, UDim2.fromOffset(48, 8), UDim2.new(1, -54, 0, 16), true)
    text(profile, "@" .. me_.Name, 10, Theme.Sub, UDim2.fromOffset(48, 25), UDim2.new(1, -54, 0, 14))
    task.spawn(function()
        local ok, img = pcall(Players.GetUserThumbnailAsync, Players, me_.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if ok then avatar.Image = img end
    end)

    local tags = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -88, 0, 17), Size = UDim2.fromOffset(200, 22)}, top)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6)}, tags)
    function Window:Tag(str, color)
        local t = new("Frame", {BackgroundColor3 = color or Theme.Accent, BackgroundTransparency = 0.8, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22)}, tags)
        corner(t, 11); stroke(t, color or Theme.Accent, 0.4)
        new("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, t)
        new("TextLabel", {BackgroundTransparency = 1, Text = str, TextSize = 11, Font = Enum.Font.GothamBold,
            TextColor3 = Theme.Text, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22)}, t)
    end

    local grip = button(main, UDim2.new(1, -20, 1, -20), UDim2.fromOffset(18, 18))
    grip.ZIndex = 5
    icon(grip, "move-diagonal-2", 12, Theme.Sub, UDim2.fromOffset(3, 3))
    onDrag(grip, function(from)
        local size, pos = main.Size, main.Position
        return function(p)
            local k = scale.Scale
            local w = math.clamp(size.X.Offset + (p.X - from.X) / k, 520, 820)
            local h = math.clamp(size.Y.Offset + (p.Y - from.Y) / k, 360, 560)
            main.Size = UDim2.fromOffset(w, h)
            main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + (w - size.X.Offset) * k / 2, pos.Y.Scale, pos.Y.Offset + (h - size.Y.Offset) * k / 2)
        end
    end)

    for _, t in ipairs(cfg.Tags or {}) do Window:Tag(t.Title, t.Color) end

    function Window:Dialog(o)
        local veil = new("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10}, main)
        tween(veil, 0.25, {BackgroundTransparency = 0.45})
        local box = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 170), BackgroundColor3 = Theme.Side}, veil)
        corner(box, 16); stroke(box, Theme.Accent, 0.4)
        popIn(box, 1)
        icon(box, o.Icon or "circle-help", 24, Theme.Accent, UDim2.fromOffset(18, 18))
        text(box, o.Title, 16, Theme.Text, UDim2.fromOffset(52, 18), UDim2.new(1, -66, 0, 24), true)
        local body = text(box, o.Content, 12, Theme.Sub, UDim2.fromOffset(18, 56), UDim2.new(1, -36, 0, 48))
        body.TextWrapped = true
        local list_ = o.Buttons or {{Title = "OK"}}
        for i, item in ipairs(list_) do
            local b = button(box, UDim2.new((i - 1) / #list_, 14 - (i - 1) * 4, 1, -52), UDim2.new(1 / #list_, -20, 0, 36),
                item.Primary and Theme.Accent or Theme.Card, 10)
            local l = text(b, item.Title, 13, Theme.Text, nil, UDim2.fromScale(1, 1), true)
            l.TextXAlignment = Enum.TextXAlignment.Center
            b.Activated:Connect(function()
                veil:Destroy()
                run(item.Callback)
            end)
        end
    end
    local function filter()
        if not current then return end
        local q = query.Text:lower()
        for _, item in ipairs(current.items) do
            item[1].Visible = q == "" or item[2]:lower():find(q, 1, true) ~= nil
        end
    end
    connect(query:GetPropertyChangedSignal("Text"), filter)

