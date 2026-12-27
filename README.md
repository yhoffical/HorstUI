# HorstUI
<p align="center"><img src="assets/banner.png" alt="HorstUI"></p>

HorstUI

A Roblox UI library with animations gradients 3D cubes and a built-in key system.

Documentation: https://yhoffical.github.io/HorstUI/

local HorstUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/yhoffical/HorstUI/main/dist/main.lua"))()

A full ready template is in examples/template.lua.

Features

• Loading screen and key system (saved key with expiry)
• Tabs tags search themes resizable window animated open button
• Banner button toggle slider input dropdown keybind
• Notifications dialogs config saving

API

Call What it does
HorstUI:CreateWindow{Title SubTitle Images Tags KeySystem} Creates the window (returns nil if the key screen is closed)
Window:Tab(name icon) / Window:Tag(title color) Adds a tab or a tag
Tab:Section(title) / Tab:Banner{Image Title Desc} / Tab:Paragraph{Title Content} Layout
Tab:Button/Toggle/Slider/Input/Dropdown/Keybind{...} Elements (Title Icon Flag Callback)
HorstUI:Notify{Title Content Type Duration} Types: info success warning error
HorstUI:SetTheme(name) Violet Ocean Rose Emerald Mono
HorstUI:SaveConfig(name) / LoadConfig(name) / ResetKey() Files (needs executor support)

Build

Edit the files in src/ then run python build.py.

Notes

• Keys written inside a script can be read. Use KeySystem.Check with your own server for real protection.
• The "UI by HorstUI" credit must stay. The UI closes if it is changed.
• Icons: Lucide through Footagesus/Icons.
