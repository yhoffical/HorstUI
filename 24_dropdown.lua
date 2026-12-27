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

