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

