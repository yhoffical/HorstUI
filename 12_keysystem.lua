local function keyScreen(title, cfg)
    local file = "HorstUI_key_" .. tostring(cfg.FileName or title):gsub("[^%w_%-]", "_") .. ".json"
    Library.KeyFile = file
    local function valid(k)
        if cfg.Check then
            local ok, res = pcall(cfg.Check, k)
            return ok and res == true
        end
        return table.find(cfg.Keys or {}, k) ~= nil
    end
    if cfg.SaveKey then
        local ok, saved = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
        if ok and type(saved) == "table" then
            local hours = cfg.SaveHours or 0
            local fresh = hours <= 0 or os.time() - (saved.time or 0) < hours * 3600
            if fresh and valid(saved.key) then return true end
        end
    end
    local box, finish = fullscreen(360, 300)
    badgeIcon(box, "key-round", 24)
    centered(box, title, 20, Theme.Text, 90, true)
    local status = centered(box, cfg.Note or "Enter your key to continue", 12, Theme.Sub, 118)
    local field = new("Frame", {BackgroundColor3 = Theme.Card, Position = UDim2.fromOffset(28, 154), Size = UDim2.new(1, -56, 0, 44)}, box)
    corner(field, 12)
    local edge = stroke(field)
    icon(field, "lock", 18, Theme.Sub, UDim2.fromOffset(14, 13))
    local input = new("TextBox", {BackgroundTransparency = 1, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -52, 1, 0),
        Text = "", PlaceholderText = "Paste your key", TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, field)
    input.Focused:Connect(function() tween(edge, 0.2, {Color = Theme.Accent, Transparency = 0}) end)
    input.FocusLost:Connect(function() tween(edge, 0.2, {Color = Theme.Stroke, Transparency = 0.35}) end)

    local function action(label, ic, pos, color)
        local b = button(box, pos, UDim2.new(0.5, -33, 0, 42), color, 12)
        if color == Theme.Accent then paint(b, 20) end
        icon(b, ic, 17, Theme.Text, UDim2.new(0.5, -46, 0.5, -8))
        text(b, label, 13, Theme.Text, UDim2.new(0.5, -22, 0, 0), UDim2.new(0.5, 22, 1, 0), true)
        return b
    end
    local verify = action("Verify", "shield-check", UDim2.fromOffset(28, 214), Theme.Accent)
    local get = action("Get Key", "link", UDim2.new(0.5, 5, 0, 214), Theme.Card)
    local close = button(box, UDim2.new(1, -38, 0, 12), UDim2.fromOffset(26, 26))
    icon(close, "x", 18, Theme.Sub, UDim2.fromOffset(4, 4))

    local remember = cfg.SaveKey == true
    if cfg.SaveKey then
        local check = button(box, UDim2.fromOffset(28, 270), UDim2.fromOffset(20, 20), Theme.Card, 6)
        stroke(check, Theme.Accent, 0.3)
        local mark = icon(check, "check", 14, Theme.Text, UDim2.fromOffset(3, 3))
        local g = paint(check, 45)
        text(box, "Remember my key", 12, Theme.Sub, UDim2.fromOffset(56, 270), UDim2.new(1, -80, 0, 20))
        check.Activated:Connect(function()
            remember = not remember
            mark.Visible, g.Enabled = remember, remember
            check.BackgroundColor3 = remember and Color3.new(1, 1, 1) or Theme.Card
        end)
    end
    local result, busy
    close.Activated:Connect(function() result = false end)
    get.Activated:Connect(function()
        local ok = setclipboard and pcall(setclipboard, cfg.Link or "")
        status.Text = ok and "Link copied to clipboard" or (cfg.Link or "No link set")
    end)
    verify.Activated:Connect(function()
        if busy then return end
        busy = true
        status.Text = "Checking..."
        local key = (input.Text:gsub("%s", ""))
        if valid(key) then
            status.Text, status.TextColor3 = "Access granted", kinds.success[2]
            if remember and writefile then
                pcall(writefile, file, HttpService:JSONEncode({key = key, time = os.time()}))
            end
            task.wait(0.6)
            result = true
        else
            status.Text, status.TextColor3 = "Invalid key", kinds.error[2]
            tween(edge, 0.1, {Color = kinds.error[2], Transparency = 0})
            for _, x in ipairs({-14, 12, -8, 6, 0}) do
                tween(box, 0.05, {Position = UDim2.new(0.5, x, 0.5, 0)})
                task.wait(0.05)
            end
            busy = false
        end
    end)
    slideIn(box)
    repeat task.wait() until result ~= nil or not box.Parent
    finish()
    return result == true
end

