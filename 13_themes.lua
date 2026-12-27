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

