-- HorstUI v1.0
local cloneref = cloneref or function(o) return o end
local function service(n) return cloneref(game:GetService(n)) end
local Players = service("Players")
local TweenService = service("TweenService")
local UIS = service("UserInputService")
local HttpService = service("HttpService")
local RunService = service("RunService")

local Library = {Flags = {}, Setters = {}, Connections = {}}
local Theme = {
    Bg = Color3.fromRGB(16, 16, 20), Side = Color3.fromRGB(22, 22, 28),
    Card = Color3.fromRGB(30, 30, 38), Hover = Color3.fromRGB(40, 40, 50),
    Stroke = Color3.fromRGB(52, 52, 66), Text = Color3.fromRGB(245, 245, 250),
    Sub = Color3.fromRGB(150, 150, 168), Accent = Color3.fromRGB(124, 92, 255), Accent2 = Color3.fromRGB(0, 200, 255),
}

-- lucide icons, the ui still works if this fails to load
local Icons
pcall(function()
    Icons = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))()
    Icons.SetIconsType("lucide")
end)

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

local function icon(parent, name, size, color, pos)
    local img = new("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size),
        Position = pos or UDim2.new(), ImageColor3 = color or Theme.Text}, parent)
    pcall(function()
        local r = Icons.GetIcon(name)
        if type(r) == "string" then
            img.Image = r
        else
            img.Image = r[1]
            img.ImageRectSize = r[2].ImageRectSize
            img.ImageRectOffset = r[2].ImageRectPosition
        end
    end)
    return img
end

local function text(parent, str, size, color, pos, dim, bold)
    return new("TextLabel", {BackgroundTransparency = 1, Text = str or "", TextSize = size, TextColor3 = color or Theme.Text,
        Position = pos, Size = dim, Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, parent)
end

local function button(parent, pos, dim, color, radius)
    local b = new("TextButton", {Text = "", AutoButtonColor = false, BorderSizePixel = 0, Position = pos, Size = dim,
        BackgroundColor3 = color or Theme.Card, BackgroundTransparency = color and 0 or 1}, parent)
    corner(b, radius)
    return b
end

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

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local dragging, dragInput
connect(UIS.InputChanged, function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i == dragInput) then dragging(i.Position) end
end)
connect(UIS.InputEnded, function(i) if isPress(i) then dragging = nil end end)
local function onDrag(handle, start)
    connect(handle.InputBegan, function(i)
        if isPress(i) then
            dragInput = i
            dragging = start(i.Position)
            dragging(i.Position)
        end
    end)
end
local function movable(handle, frame)
    onDrag(handle, function(from)
        local o = frame.Position
        return function(p)
            frame.Position = UDim2.new(o.X.Scale, o.X.Offset + p.X - from.X, o.Y.Scale, o.Y.Offset + p.Y - from.Y)
        end
    end)
end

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

-- notifications
local Holder = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), ZIndex = 100,
    Position = UDim2.new(1, -14, 0, 56), Size = UDim2.new(0, 268, 1, -70)}, Gui)
new("UIListLayout", {Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}, Holder)

local kinds = {
    info = {"info", Color3.fromRGB(90, 150, 255)}, success = {"circle-check", Color3.fromRGB(55, 205, 130)},
    warning = {"triangle-alert", Color3.fromRGB(255, 180, 55)}, error = {"circle-x", Color3.fromRGB(255, 75, 95)},
}
function Library:Notify(o)
    if not Gui.Parent then return end
    local kind = kinds[o.Type] or kinds.info
    local color, life = kind[2], o.Duration or 4
    local slot = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true}, Holder)
    local card = new("Frame", {BackgroundColor3 = Theme.Side, Size = UDim2.new(1, -4, 0, 66), Position = UDim2.new(1.1, 0, 0, 2)}, slot)
    corner(card, 14); stroke(card, color, 0.55)
    local tint = new("Frame", {BackgroundColor3 = color, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1)}, card)
    corner(tint, 14)
    new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1)})}, tint)
    local badge = new("Frame", {BackgroundColor3 = color, BackgroundTransparency = 0.82, Position = UDim2.fromOffset(10, 13), Size = UDim2.fromOffset(36, 36)}, card)
    corner(badge, 12)
    icon(badge, o.Icon or kind[1], 22, color, UDim2.fromOffset(7, 7))
    text(card, o.Title or "HorstUI", 13, Theme.Text, UDim2.fromOffset(56, 9), UDim2.new(1, -86, 0, 16), true)
    local body = text(card, o.Content, 11, Theme.Sub, UDim2.fromOffset(56, 28), UDim2.new(1, -66, 0, 28))
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top
    local close = button(card, UDim2.new(1, -26, 0, 7), UDim2.fromOffset(20, 20))
    icon(close, "x", 14, Theme.Sub, UDim2.fromOffset(3, 3))
    local bar = new("Frame", {BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.new(0, 14, 1, -6), Size = UDim2.new(1, -28, 0, 2)}, card)
    corner(bar, 1)
    tween(slot, 0.3, {Size = UDim2.new(1, 0, 0, 70)})
    tween(card, 0.5, {Position = UDim2.fromOffset(2, 2)})
    local timer = TweenService:Create(bar, TweenInfo.new(life, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 2)})
    card.MouseEnter:Connect(function() timer:Pause() end)
    card.MouseLeave:Connect(function() timer:Play() end)
    timer:Play()
    local gone = false
    local function dismiss()
        if gone then return end
        gone = true
        tween(card, 0.3, {Position = UDim2.new(1.1, 0, 0, 2)})
        task.wait(0.25)
        tween(slot, 0.25, {Size = UDim2.new(1, 0, 0, 0)})
        task.wait(0.25)
        slot:Destroy()
    end
    close.Activated:Connect(dismiss)
    timer.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed then dismiss() end
    end)
end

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

local function asset(v)
    if type(v) == "number" or (type(v) == "string" and v:match("^%d+$")) then
        return "rbxthumb://type=Asset&id=" .. v .. "&w=420&h=420"
    end
    if type(v) ~= "string" or v == "" then return nil end
    if v:match("^rbx") then return v end
    local ok, res = pcall(function()
        local hash = 0
        for i = 1, #v do hash = (hash * 31 + v:byte(i)) % 2147483647 end
        local path = "HorstUI_img_" .. hash .. (v:lower():find(".jp", 1, true) and ".jpg" or ".png")
        if not (isfile and isfile(path)) then writefile(path, game:HttpGet(v)) end
        return getcustomasset(path)
    end)
    return ok and res or nil
end

local function picture(parent, image, pos, dim, radius)
    local img = new("ImageLabel", {BackgroundTransparency = 1, Image = image, Position = pos, Size = dim, ScaleType = Enum.ScaleType.Crop}, parent)
    corner(img, radius)
    return img
end

local function badgeIcon(parent, name, y)
    local b = new("Frame", {BackgroundColor3 = Theme.Accent, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.fromOffset(56, 56)}, parent)
    corner(b, 16); paint(b, 45)
    if Library.Logo then
        picture(b, Library.Logo, UDim2.new(), UDim2.fromScale(1, 1), 16)
    else
        icon(b, name, 30, Theme.Text, UDim2.fromOffset(13, 13))
    end
end

local function centered(parent, str, size, color, y, bold)
    local l = text(parent, str, size, color, UDim2.fromOffset(20, y), UDim2.new(1, -40, 0, size + 8), bold)
    l.TextXAlignment = Enum.TextXAlignment.Center
    return l
end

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

local function theme(bg, side, card, hover, line, accent, second)
    local c = Color3.fromRGB
    return {Bg = c(table.unpack(bg)), Side = c(table.unpack(side)), Card = c(table.unpack(card)),
        Hover = c(table.unpack(hover)), Stroke = c(table.unpack(line)), Accent = c(table.unpack(accent)), Accent2 = c(table.unpack(second))}
end
Library.Themes = {
    Violet = theme({16,16,20}, {22,22,28}, {30,30,38}, {40,40,50}, {52,52,66}, {124,92,255}, {0,200,255}),
    Ocean = theme({10,17,28}, {15,25,40}, {22,36,56}, {30,48,72}, {44,66,96}, {45,145,255}, {30,230,200}),
    Rose = theme({23,13,18}, {33,19,26}, {47,27,37}, {61,35,48}, {84,50,66}, {240,70,120}, {255,150,60}),
    Emerald = theme({10,20,17}, {15,29,24}, {22,42,34}, {30,55,45}, {44,78,64}, {30,185,125}, {170,230,60}),
    Mono = theme({8,8,8}, {14,14,14}, {24,24,24}, {36,36,36}, {58,58,58}, {110,110,120}, {200,200,210}),
}
function Library:SetTheme(name)
    local new_ = self.Themes[name]
    if not new_ then return end
    local old = {}
    for k in pairs(new_) do old[k] = Theme[k] end
    local function swap(o, prop)
        for k, v in pairs(old) do
            if o[prop] == v then o[prop] = new_[k] return end
        end
    end
    for _, o in ipairs(Gui:GetDescendants()) do
        if o:IsA("BasePart") then o.Color = new_.Accent
        elseif o:IsA("UIStroke") then swap(o, "Color")
        elseif o:IsA("GuiObject") then
            swap(o, "BackgroundColor3")
            if o:IsA("ImageLabel") then swap(o, "ImageColor3") end
        end
    end
    for k, v in pairs(new_) do Theme[k] = v end
    for _, g in ipairs(paints) do g.Color = colors() end
end

local function credit()
    local out = {}
    for _, n in ipairs({92, 80, 39, 105, 128, 39, 79, 118, 121, 122, 123, 92, 80}) do table.insert(out, string.char(n - 7)) end
    local str, sum = table.concat(out), 0
    for i = 1, #str do sum = sum + str:byte(i) end
    if sum ~= 1127 then error("HorstUI: credit was modified", 0) end
    return str
end

local function protect(label)
    local str = credit()
    task.spawn(function()
        while Gui.Parent do
            local ok = pcall(function()
                assert(label.Parent and label.Visible and label.Text == str and label.TextTransparency < 0.3 and label.TextSize >= 9)
            end)
            if not ok and Gui.Parent then
                warn("HorstUI: credit was modified, UI closed")
                Library:Destroy()
                break
            end
            task.wait(1)
        end
    end)
end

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

    function Window:Tab(tabName, tabIcon)
        local Tab, items = {}, {}
        local tb = button(side, nil, UDim2.new(1, 0, 0, 36), Theme.Card)
        tb.BackgroundTransparency = 1
        local mark = new("Frame", {BackgroundColor3 = Theme.Accent, Position = UDim2.fromOffset(0, 18), Size = UDim2.fromOffset(3, 0)}, tb)
        corner(mark, 2); paint(mark, 90)
        paint(tb).Transparency = NumberSequence.new(0, 0.9)
        local ti = icon(tb, tabIcon or "circle", 17, Theme.Sub, UDim2.fromOffset(12, 10))
        local tl = text(tb, tabName, 13, Theme.Sub, UDim2.fromOffset(38, 0), UDim2.new(1, -42, 1, 0))
        local page = scroller(main, UDim2.fromOffset(166, 58), UDim2.new(1, -174, 1, -68))
        page.Visible = false
        local me = {page = page, items = items}
        function me.off()
            page.Visible = false
            tween(tb, 0.2, {BackgroundTransparency = 1})
            tween(mark, 0.2, {Position = UDim2.fromOffset(0, 18), Size = UDim2.fromOffset(3, 0)})
            ti.ImageColor3, tl.TextColor3 = Theme.Sub, Theme.Sub
        end
        local function select()
            if current == me then return end
            if current then current.off() end
            current = me
            page.Visible = true
            page.Position = UDim2.fromOffset(166, 82)
            tween(page, 0.35, {Position = UDim2.fromOffset(166, 58)})
            tween(tb, 0.25, {BackgroundTransparency = 0.7})
            tween(mark, 0.3, {Position = UDim2.fromOffset(0, 9), Size = UDim2.fromOffset(3, 18)}, Enum.EasingStyle.Back)
            ti.ImageColor3, tl.TextColor3 = Theme.Accent, Theme.Text
            filter()
        end
        connect(tb.Activated, select)
        if not current then select() end

        local function card(t, height, right)
            height = height or (t.Desc and 56 or 44)
            local f = new("Frame", {BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.1, Size = UDim2.new(1, 0, 0, height), ClipsDescendants = true}, page)
            corner(f, 12); stroke(f, nil, 0.6)
            f.MouseEnter:Connect(function() tween(f, 0.2, {BackgroundColor3 = Theme.Hover}) end)
            f.MouseLeave:Connect(function() tween(f, 0.3, {BackgroundColor3 = Theme.Card}) end)
            local x = t.Icon and 42 or 14
            if t.Icon then icon(f, t.Icon, 18, Theme.Accent, UDim2.fromOffset(14, 13)) end
            local head = text(f, t.Title, 13, Theme.Text, UDim2.fromOffset(x, t.Desc and 10 or 0), UDim2.new(1, -x - (right or 14), 0, t.Desc and 18 or 44), true)
            if t.Desc then text(f, t.Desc, 11, Theme.Sub, UDim2.fromOffset(x, 30), UDim2.new(1, -x - (right or 14), 0, 16)) end
            table.insert(items, {f, t.Title or ""})
            return f, head
        end
        local function save(flag, v) if flag then Library.Flags[flag] = v end end
        local function register(flag, set) if flag then Library.Setters[flag] = set end end

        function Tab:Section(title)
            local l = text(page, title, 12, Theme.Sub, nil, UDim2.new(1, 0, 0, 22), true)
            local line = new("Frame", {BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -2), Size = UDim2.fromOffset(34, 2)}, l)
            paint(line)
            table.insert(items, {l, title})
        end

        function Tab:Banner(t)
            local image = asset(t.Image) or asset("https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/banner.png")
            local f = new("Frame", {BackgroundColor3 = Theme.Card, Size = UDim2.new(1, 0, 0, 130)}, page)
            corner(f, 14); stroke(f, Theme.Accent, 0.5)
            if image then
                picture(f, image, UDim2.new(), UDim2.fromScale(1, 1), 14)
            else
                shade(f, 30)
            end
            local dark = new("Frame", {BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1)}, f)
            corner(dark, 14)
            new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0.25)}, dark)
            text(f, t.Title, 20, Theme.Text, UDim2.new(0, 16, 1, -52), UDim2.new(1, -32, 0, 24), true)
            text(f, t.Desc, 12, Theme.Text, UDim2.new(0, 16, 1, -27), UDim2.new(1, -32, 0, 16))
            table.insert(items, {f, t.Title or ""})
        end

        function Tab:Paragraph(t)
            card({Title = t.Title, Desc = t.Content, Icon = t.Icon})
        end

        function Tab:Button(t)
            local f = card(t, nil, 44)
            icon(f, "mouse-pointer-click", 17, Theme.Sub, UDim2.new(1, -32, 0.5, -8))
            local hit = button(f, nil, UDim2.fromScale(1, 1))
            local press = new("UIScale", {}, f)
            local point = Vector2.new()
            hit.InputBegan:Connect(function(i)
                if not isPress(i) then return end
                point = Vector2.new(i.Position.X, i.Position.Y)
                tween(press, 0.12, {Scale = 0.96})
            end)
            hit.InputEnded:Connect(function(i)
                if isPress(i) then tween(press, 0.4, {Scale = 1}, Enum.EasingStyle.Back) end
            end)
            connect(hit.Activated, function()
                local x = (point.X - f.AbsolutePosition.X) / math.max(f.AbsoluteSize.X, 1)
                local wave = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(math.clamp(x, 0, 1), 0.5),
                    Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.45}, f)
                corner(wave, 999)
                local g = paint(wave, 30)
                tween(wave, 0.6, {Size = UDim2.fromOffset(1100, 1100), BackgroundTransparency = 1})
                task.delay(0.6, function()
                    table.remove(paints, table.find(paints, g))
                    wave:Destroy()
                end)
                run(t.Callback)
            end)
        end

        function Tab:Toggle(t)
            local f = card(t, nil, 70)
            local sw = button(f, UDim2.new(1, -58, 0.5, -12), UDim2.fromOffset(44, 24), Theme.Stroke, 12)
            local dot = new("Frame", {BackgroundColor3 = Theme.Text, Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(18, 18)}, sw)
            corner(dot, 9)
            local glowing = paint(sw)
            sw.BackgroundColor3 = Theme.Stroke
            glowing.Enabled = false
            local value = false
            local function set(v, silent)
                value = v == true
                save(t.Flag, value)
                glowing.Enabled = value
                tween(sw, 0.2, {BackgroundColor3 = value and Color3.new(1, 1, 1) or Theme.Stroke})
                tween(dot, 0.35, {Position = UDim2.fromOffset(value and 23 or 3, 3)}, Enum.EasingStyle.Back)
                if not silent then run(t.Callback, value) end
            end
            connect(sw.Activated, function() set(not value) end)
            set(t.Default == true, not t.Default)
            register(t.Flag, set)
            return {Set = function(_, v) set(v) end}
        end

        function Tab:Slider(t)
            local min, max, step = t.Min or 0, t.Max or 100, t.Step or 1
            local f, head = card({Title = t.Title, Icon = t.Icon}, 62, 70)
            head.Size = UDim2.new(1, -110, 0, 36)
            local num = text(f, "", 12, Theme.Sub, UDim2.new(1, -74, 0, 8), UDim2.fromOffset(60, 20), true)
            num.TextXAlignment = Enum.TextXAlignment.Right
            local hit = button(f, UDim2.fromOffset(16, 36), UDim2.new(1, -32, 0, 20))
            local track = new("Frame", {BackgroundColor3 = Theme.Stroke, Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 6)}, hit)
            corner(track, 3)
            local fill = new("Frame", {BackgroundColor3 = Theme.Accent}, track)
            corner(fill, 3); paint(fill)
            local knob = new("Frame", {BackgroundColor3 = Theme.Text, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(13, 13)}, fill)
            corner(knob, 7)
            local value
            local function set(v)
                v = math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max)
                if v == value then return end
                value = v
                save(t.Flag, v)
                num.Text = tostring(math.floor(v * 1000 + 0.5) / 1000)
                tween(fill, 0.12, {Size = UDim2.fromScale((v - min) / (max - min), 1)})
                run(t.Callback, v)
            end
            onDrag(hit, function()
                return function(p)
                    set(min + (max - min) * math.clamp((p.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))
                end
            end)
            set(t.Default or min)
            register(t.Flag, set)
            return {Set = function(_, v) set(v) end}
        end

        function Tab:Input(t)
            local f = card(t, nil, 180)
            local box = new("TextBox", {BackgroundColor3 = Theme.Bg, Position = UDim2.new(1, -164, 0.5, -15), Size = UDim2.fromOffset(150, 30),
                Text = t.Default or "", PlaceholderText = t.Placeholder or "Type here", TextColor3 = Theme.Text,
                Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, ClipsDescendants = true}, f)
            corner(box, 8); stroke(box)
            local function set(v)
                box.Text = tostring(v)
                save(t.Flag, box.Text)
                run(t.Callback, box.Text)
            end
            connect(box.FocusLost, function() set(box.Text) end)
            save(t.Flag, box.Text)
            register(t.Flag, set)
        end

        function Tab:Dropdown(t)
            local values = t.Values or {}
            local f = card({Title = t.Title, Icon = t.Icon}, 44, 200)
            local shownValue = text(f, "", 12, Theme.Sub, UDim2.new(1, -190, 0, 0), UDim2.fromOffset(152, 44))
            shownValue.TextXAlignment = Enum.TextXAlignment.Right
            local arrow = icon(f, "chevron-down", 16, Theme.Sub, UDim2.new(1, -30, 0, 14))
            local head = button(f, nil, UDim2.new(1, 0, 0, 44))
            local selected, buttons, glows, open = {}, {}, {}, false
            local function refresh(silent)
                local out = {}
                for _, v in ipairs(values) do
                    if selected[v] then table.insert(out, v) end
                    if buttons[v] then
                        glows[v].Enabled = selected[v] == true
                        buttons[v].BackgroundColor3 = selected[v] and Color3.new(1, 1, 1) or Theme.Bg
                    end
                end
                shownValue.Text = #out > 0 and table.concat(out, ", ") or "None"
                local r = t.Multi and out or out[1]
                save(t.Flag, r)
                if not silent then run(t.Callback, r) end
            end
            local function resize()
                tween(f, 0.3, {Size = UDim2.new(1, 0, 0, open and 48 + #values * 32 or 44)})
                tween(arrow, 0.3, {Rotation = open and 180 or 0})
            end
            for i, v in ipairs(values) do
                local b = button(f, UDim2.fromOffset(8, 46 + (i - 1) * 32), UDim2.new(1, -16, 0, 28), Theme.Bg, 8)
                text(b, tostring(v), 12, Theme.Text, UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0))
                buttons[v] = b
                glows[v] = paint(b)
                glows[v].Enabled = false
                b.BackgroundColor3 = Theme.Bg
                b.Activated:Connect(function()
                    if t.Multi then
                        selected[v] = not selected[v] or nil
                    else
                        selected = {[v] = true}
                        open = false
                        resize()
                    end
                    refresh()
                end)
            end
            local function set(v, silent)
                selected = {}
                for _, x in ipairs(type(v) == "table" and v or {v}) do selected[x] = true end
                refresh(silent)
            end
            connect(head.Activated, function() open = not open; resize() end)
            set(t.Default, true)
            register(t.Flag, set)
        end

        function Tab:Keybind(t)
            local f = card(t, nil, 110)
            local b = button(f, UDim2.new(1, -96, 0.5, -15), UDim2.fromOffset(82, 30), Theme.Bg, 8)
            stroke(b)
            local shownKey = text(b, "", 12, Theme.Text, nil, UDim2.fromScale(1, 1), true)
            shownKey.TextXAlignment = Enum.TextXAlignment.Center
            local bind, waiting = t.Default or Enum.KeyCode.F, false
            local function set(v)
                if type(v) == "string" then v = Enum.KeyCode[v] end
                bind = v
                shownKey.Text = v.Name
                save(t.Flag, v.Name)
            end
            connect(b.Activated, function() waiting = true; shownKey.Text = "..." end)
            connect(UIS.InputBegan, function(i, gp)
                if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if waiting then
                    waiting = false
                    set(i.KeyCode)
                elseif not gp and i.KeyCode == bind then
                    run(t.Callback)
                end
            end)
            set(bind)
            register(t.Flag, set)
        end

        return Tab
    end

    return Window
end

function Library:ResetKey()
    if self.KeyFile and delfile then return (pcall(delfile, self.KeyFile)) end
    return false
end

function Library:SaveConfig(n)
    if not writefile then return false end
    return (pcall(writefile, "HorstUI_" .. n .. ".json", HttpService:JSONEncode(self.Flags)))
end

function Library:LoadConfig(n)
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile("HorstUI_" .. n .. ".json")) end)
    if not ok then return false end
    for flag, v in pairs(data) do
        if self.Setters[flag] then pcall(self.Setters[flag], v) end
    end
    return true
end

function Library:Destroy()
    for _, c in ipairs(self.Connections) do c:Disconnect() end
    self.Connections = {}
    dragging = nil
    Gui:Destroy()
end

local HorstUI = Library

local Images = {
    Logo = "https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/logo.png",
    Banner = "https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/banner.png",
    Background = "https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/background.png",
}

local KeySettings = {
    Enabled = true,
    Keys = {"HORST-TEST"},
    Link = "https://example.com/key",
    SaveKey = true,
    SaveHours = 24,
    FileName = "MyScript",
}

local Tags = {
    {Title = "v1.0"},
    {Title = "FREE", Color = Color3.fromRGB(55, 205, 130)},
}

local Tabs = {
    {Name = "Main", Icon = "house"},
    {Name = "Player", Icon = "user"},
    {Name = "Settings", Icon = "settings"},
}

local Window = HorstUI:CreateWindow({
    Title = "My Script",
    SubTitle = "by me",
    Images = Images,
    Tags = Tags,
    KeySystem = KeySettings.Enabled and KeySettings or nil,
})
if not Window then return end

local Tab = {}
for _, info in ipairs(Tabs) do
    Tab[info.Name] = Window:Tab(info.Name, info.Icon)
end

Tab.Main:Banner({Image = Images.Banner, Title = "My Script", Desc = "Welcome"})
Tab.Main:Button({Title = "Hello", Icon = "bell", Callback = function()
    HorstUI:Notify({Title = "Hello", Content = "It works", Type = "success"})
end})
Tab.Main:Toggle({Title = "Toggle", Callback = print})
Tab.Main:Dropdown({Title = "Pick", Values = {"A", "B", "C"}, Default = "A", Callback = print})
Tab.Player:Slider({Title = "Value", Min = 0, Max = 100, Default = 50, Callback = print})
Tab.Player:Input({Title = "Name", Callback = print})
Tab.Player:Keybind({Title = "Keybind", Callback = function() print("pressed") end})
Tab.Settings:Dropdown({Title = "Theme", Values = {"Violet", "Ocean", "Rose", "Emerald", "Mono"}, Default = "Violet",
    Callback = function(v) HorstUI:SetTheme(v) end})
