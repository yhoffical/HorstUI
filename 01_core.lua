-- HorstUI v1.0
local cloneref = cloneref or function(o) return o end
local function service(n) return cloneref(game:GetService(n)) end
local Players = service("Players")
local TweenService = service("TweenService")
local UIS = service("UserInputService")
local HttpService = service("HttpService")
local RunService = service("RunService")

local Library = {Flags = {}, Setters = {}, Connections = {}}
local Theme = {
    Bg = Color3.fromRGB(16, 16, 20), Side = Color3.fromRGB(22, 22, 28),
    Card = Color3.fromRGB(30, 30, 38), Hover = Color3.fromRGB(40, 40, 50),
    Stroke = Color3.fromRGB(52, 52, 66), Text = Color3.fromRGB(245, 245, 250),
    Sub = Color3.fromRGB(150, 150, 168), Accent = Color3.fromRGB(124, 92, 255), Accent2 = Color3.fromRGB(0, 200, 255),
}

