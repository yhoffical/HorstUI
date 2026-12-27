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

