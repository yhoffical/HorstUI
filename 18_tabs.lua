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

