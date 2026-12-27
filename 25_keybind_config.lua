        function Tab:Keybind(t)
            local f = card(t, nil, 110)
            local b = button(f, UDim2.new(1, -96, 0.5, -15), UDim2.fromOffset(82, 30), Theme.Bg, 8)
            stroke(b)
            local shownKey = text(b, "", 12, Theme.Text, nil, UDim2.fromScale(1, 1), true)
            shownKey.TextXAlignment = Enum.TextXAlignment.Center
            local bind, waiting = t.Default or Enum.KeyCode.F, false
            local function set(v)
                if type(v) == "string" then v = Enum.KeyCode[v] end
                bind = v
                shownKey.Text = v.Name
                save(t.Flag, v.Name)
            end
            connect(b.Activated, function() waiting = true; shownKey.Text = "..." end)
            connect(UIS.InputBegan, function(i, gp)
                if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if waiting then
                    waiting = false
                    set(i.KeyCode)
                elseif not gp and i.KeyCode == bind then
                    run(t.Callback)
                end
            end)
            set(bind)
            register(t.Flag, set)
        end

        return Tab
    end

    return Window
end

function Library:ResetKey()
    if self.KeyFile and delfile then return (pcall(delfile, self.KeyFile)) end
    return false
end

function Library:SaveConfig(n)
    if not writefile then return false end
    return (pcall(writefile, "HorstUI_" .. n .. ".json", HttpService:JSONEncode(self.Flags)))
end

function Library:LoadConfig(n)
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile("HorstUI_" .. n .. ".json")) end)
    if not ok then return false end
    for flag, v in pairs(data) do
        if self.Setters[flag] then pcall(self.Setters[flag], v) end
    end
    return true
end

function Library:Destroy()
    for _, c in ipairs(self.Connections) do c:Disconnect() end
    self.Connections = {}
    dragging = nil
    Gui:Destroy()
end

return Library
