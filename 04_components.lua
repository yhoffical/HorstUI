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

