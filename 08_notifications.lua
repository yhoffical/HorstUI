-- notifications
local Holder = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), ZIndex = 100,
    Position = UDim2.new(1, -14, 0, 56), Size = UDim2.new(0, 268, 1, -70)}, Gui)
new("UIListLayout", {Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}, Holder)

local kinds = {
    info = {"info", Color3.fromRGB(90, 150, 255)}, success = {"circle-check", Color3.fromRGB(55, 205, 130)},
    warning = {"triangle-alert", Color3.fromRGB(255, 180, 55)}, error = {"circle-x", Color3.fromRGB(255, 75, 95)},
}
function Library:Notify(o)
    if not Gui.Parent then return end
    local kind = kinds[o.Type] or kinds.info
    local color, life = kind[2], o.Duration or 4
    local slot = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true}, Holder)
    local card = new("Frame", {BackgroundColor3 = Theme.Side, Size = UDim2.new(1, -4, 0, 66), Position = UDim2.new(1.1, 0, 0, 2)}, slot)
    corner(card, 14); stroke(card, color, 0.55)
    local tint = new("Frame", {BackgroundColor3 = color, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1)}, card)
    corner(tint, 14)
    new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1)})}, tint)
    local badge = new("Frame", {BackgroundColor3 = color, BackgroundTransparency = 0.82, Position = UDim2.fromOffset(10, 13), Size = UDim2.fromOffset(36, 36)}, card)
    corner(badge, 12)
    icon(badge, o.Icon or kind[1], 22, color, UDim2.fromOffset(7, 7))
    text(card, o.Title or "HorstUI", 13, Theme.Text, UDim2.fromOffset(56, 9), UDim2.new(1, -86, 0, 16), true)
    local body = text(card, o.Content, 11, Theme.Sub, UDim2.fromOffset(56, 28), UDim2.new(1, -66, 0, 28))
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top
    local close = button(card, UDim2.new(1, -26, 0, 7), UDim2.fromOffset(20, 20))
    icon(close, "x", 14, Theme.Sub, UDim2.fromOffset(3, 3))
    local bar = new("Frame", {BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.new(0, 14, 1, -6), Size = UDim2.new(1, -28, 0, 2)}, card)
    corner(bar, 1)
    tween(slot, 0.3, {Size = UDim2.new(1, 0, 0, 70)})
    tween(card, 0.5, {Position = UDim2.fromOffset(2, 2)})
    local timer = TweenService:Create(bar, TweenInfo.new(life, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 2)})
    card.MouseEnter:Connect(function() timer:Pause() end)
    card.MouseLeave:Connect(function() timer:Play() end)
    timer:Play()
    local gone = false
    local function dismiss()
        if gone then return end
        gone = true
        tween(card, 0.3, {Position = UDim2.new(1.1, 0, 0, 2)})
        task.wait(0.25)
        tween(slot, 0.25, {Size = UDim2.new(1, 0, 0, 0)})
        task.wait(0.25)
        slot:Destroy()
    end
    close.Activated:Connect(dismiss)
    timer.Completed:Connect(function(state)
        if state == Enum.PlaybackState.Completed then dismiss() end
    end)
end

