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

