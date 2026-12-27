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

