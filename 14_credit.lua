local function credit()
    local out = {}
    for _, n in ipairs({92, 80, 39, 105, 128, 39, 79, 118, 121, 122, 123, 92, 80}) do table.insert(out, string.char(n - 7)) end
    local str, sum = table.concat(out), 0
    for i = 1, #str do sum = sum + str:byte(i) end
    if sum ~= 1127 then error("HorstUI: credit was modified", 0) end
    return str
end

local function protect(label)
    local str = credit()
    task.spawn(function()
        while Gui.Parent do
            local ok = pcall(function()
                assert(label.Parent and label.Visible and label.Text == str and label.TextTransparency < 0.3 and label.TextSize >= 9)
            end)
            if not ok and Gui.Parent then
                warn("HorstUI: credit was modified, UI closed")
                Library:Destroy()
                break
            end
            task.wait(1)
        end
    end)
end

