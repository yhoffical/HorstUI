local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local dragging, dragInput
connect(UIS.InputChanged, function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i == dragInput) then dragging(i.Position) end
end)
connect(UIS.InputEnded, function(i) if isPress(i) then dragging = nil end end)
local function onDrag(handle, start)
    connect(handle.InputBegan, function(i)
        if isPress(i) then
            dragInput = i
            dragging = start(i.Position)
            dragging(i.Position)
        end
    end)
end
local function movable(handle, frame)
    onDrag(handle, function(from)
        local o = frame.Position
        return function(p)
            frame.Position = UDim2.new(o.X.Scale, o.X.Offset + p.X - from.X, o.Y.Scale, o.Y.Offset + p.Y - from.Y)
        end
    end)
end

