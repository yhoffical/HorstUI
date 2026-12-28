-- HorstUI template, edit the settings and you are done
local HorstUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/yhoffical/HorstUI/main/dist/main.lua"))()

local Images = {
    Logo = "https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/logo.png",
    Banner = "https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/banner.png",
    Background = "https://raw.githubusercontent.com/yhoffical/HorstUI/main/assets/background.png",
}

local KeySettings = {
    Enabled = true,
    Keys = {"HORST-TEST"},
    Link = "https://example.com/key",
    SaveKey = true,
    SaveHours = 24,
    FileName = "MyScript",
}

local Tags = {
    {Title = "v1.0"},
    {Title = "FREE", Color = Color3.fromRGB(55, 205, 130)},
}

local Tabs = {
    {Name = "Main", Icon = "house"},
    {Name = "Player", Icon = "user"},
    {Name = "Settings", Icon = "settings"},
}

local Window = HorstUI:CreateWindow({
    Title = "My Script",
    SubTitle = "by me",
    Images = Images,
    Tags = Tags,
    KeySystem = KeySettings.Enabled and KeySettings or nil,
})
if not Window then return end

local Tab = {}
for _, info in ipairs(Tabs) do
    Tab[info.Name] = Window:Tab(info.Name, info.Icon)
end

Tab.Main:Banner({Image = Images.Banner, Title = "My Script", Desc = "Welcome"})
Tab.Main:Button({Title = "Hello", Icon = "bell", Callback = function()
    HorstUI:Notify({Title = "Hello", Content = "It works", Type = "success"})
end})
Tab.Main:Toggle({Title = "Toggle", Callback = print})
Tab.Main:Dropdown({Title = "Pick", Values = {"A", "B", "C"}, Default = "A", Callback = print})
Tab.Player:Slider({Title = "Value", Min = 0, Max = 100, Default = 50, Callback = print})
Tab.Player:Input({Title = "Name", Callback = print})
Tab.Player:Keybind({Title = "Keybind", Callback = function() print("pressed") end})
Tab.Settings:Dropdown({Title = "Theme", Values = {"Violet", "Ocean", "Rose", "Emerald", "Mono"}, Default = "Violet",
    Callback = function(v) HorstUI:SetTheme(v) end})
