-- lucide icons, the ui still works if this fails to load
local Icons
pcall(function()
    Icons = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))()
    Icons.SetIconsType("lucide")
end)

