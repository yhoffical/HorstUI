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

