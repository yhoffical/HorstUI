function Library:CreateWindow(cfg)
    credit()
    Theme.Accent = cfg.Accent or Theme.Accent
    local name = cfg.Title or "HorstUI"
    local images = cfg.Images or {}
    Library.Logo = asset(images.Logo) or asset("https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/logo.png")
    if cfg.Loading ~= false then loadingScreen(name, cfg.LoadingTime or 2) end
    if cfg.KeySystem and not keyScreen(name, cfg.KeySystem) then
        Library:Destroy()
        return nil
    end

    local main = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(590, 390), BackgroundColor3 = Theme.Bg, ClipsDescendants = true, Active = true}, Gui)
    corner(main, 18)
    local border = stroke(main, Color3.new(1, 1, 1), 0.15)
    border.Thickness = 1.6
    local shine = new("UIGradient", {Color = colors()}, border)
    table.insert(paints, shine)
    TweenService:Create(shine, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
    local back = asset(images.Background)
    if back then
        local bg = picture(main, back, UDim2.new(), UDim2.fromScale(1, 1), 18)
        bg.ImageTransparency, bg.ZIndex = 0.82, 0
    end
    addCubes(main, 6, 0.86)
    local scale = popIn(main, fit())

    local top = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), Active = true}, main)
    movable(top, main)
    local logo = new("Frame", {BackgroundColor3 = Theme.Accent, Position = UDim2.fromOffset(14, 11), Size = UDim2.fromOffset(34, 34)}, top)
    corner(logo); paint(logo, 45)
    if Library.Logo then
        picture(logo, Library.Logo, UDim2.new(), UDim2.fromScale(1, 1), 10)
    else
        icon(logo, cfg.Icon or "box", 20, Theme.Text, UDim2.fromOffset(7, 7))
    end
    local heading = text(top, name, 15, Theme.Text, UDim2.fromOffset(58, 5), UDim2.new(1, -150, 0, 18), true)
    heading.TextColor3 = Color3.new(1, 1, 1)
    table.insert(paints, new("UIGradient", {Color = colors()}, heading))
    text(top, cfg.SubTitle, 11, Theme.Sub, UDim2.fromOffset(58, 23), UDim2.new(1, -150, 0, 14))
    protect(text(top, credit(), 10, Theme.Sub, UDim2.fromOffset(58, 38), UDim2.new(1, -150, 0, 12), true))

