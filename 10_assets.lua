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

