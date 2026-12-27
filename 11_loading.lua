local function loadingScreen(title, duration)
    local box, close = fullscreen(360, 280)
    local ring = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(100, 100)}, box)
    corner(ring, 50); spin(ring, 3)
    badgeIcon(box, "zap", 32)
    centered(box, title, 30, Theme.Text, 134, true)
    local status = centered(box, "", 13, Theme.Sub, 180)
    local track = new("Frame", {BackgroundColor3 = Theme.Card, Position = UDim2.fromOffset(40, 228), Size = UDim2.new(1, -80, 0, 5)}, box)
    corner(track, 3)
    local fill = new("Frame", {BackgroundColor3 = Theme.Accent, Size = UDim2.fromScale(0, 1)}, track)
    corner(fill, 3); paint(fill)
    slideIn(box)
    local start = os.clock()
    repeat
        local p = math.min((os.clock() - start) / duration, 1)
        local eased = 1 - (1 - p) ^ 2
        fill.Size = UDim2.fromScale(eased, 1)
        status.Text = (p < 0.4 and "Loading assets" or p < 0.8 and "Building interface" or "Almost ready") .. "  " .. math.floor(eased * 100) .. "%"
        task.wait()
    until p >= 1
    close()
end

