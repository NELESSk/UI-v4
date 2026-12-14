local UI_TITLE = "UI v4 Developer discord : @nelessk"

local function ShowUIv4Error(message)
    warn("[UI v4] " .. tostring(message))
    pcall(function()
        local players = game:GetService("Players")
        local user = players.LocalPlayer
        local playerGui = user and user:FindFirstChildOfClass("PlayerGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "UIv4_Error"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 10000
        if not playerGui then return end
        gui.Parent = playerGui
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(530, 190)
        f.Position = UDim2.new(.5, -265, .5, -95)
        f.BackgroundColor3 = Color3.fromRGB(18,18,18)
        f.BorderSizePixel = 1
        f.BorderColor3 = Color3.fromRGB(255,255,255)
        f.Parent = gui
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1,-24,0,32)
        title.Position = UDim2.fromOffset(12,6)
        title.Font = Enum.Font.Code
        title.TextSize = 19
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.new(1,1,1)
        title.BackgroundTransparency = 1
        title.Text = "UI v4 - ERROR"
        title.Parent = f
        local details = Instance.new("TextLabel")
        details.Size = UDim2.new(1,-24,1,-50)
        details.Position = UDim2.fromOffset(12,40)
        details.Font = Enum.Font.Code
        details.TextSize = 14
        details.TextXAlignment = Enum.TextXAlignment.Left
        details.TextYAlignment = Enum.TextYAlignment.Top
        details.TextColor3 = Color3.fromRGB(215,215,215)
        details.BackgroundTransparency = 1
        details.TextWrapped = true
        details.Text = string.sub(tostring(message),1,1100)
        details.Parent = f
    end)
end

local loaded, problem = xpcall(function()


local Env = _G
if Env.UIv4Library and type(Env.UIv4Library) == "table" and Env.UIv4Library.Exit then
    pcall(function() Env.UIv4Library:Exit() end)
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local MarketplaceService = game:GetService("MarketplaceService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Library = {
    Flags = { },
    SetFlags = { },
    MenuKeybind = tostring(Enum.KeyCode.RightShift),

    Directory = "UI-v4",
    Folders = {
        Configs = "/Configs"
    },

    Name = "UI v4",
    Version = "4.1.0",
    FontSize = 13,

    Animation = {
        Time = 0.30,
        Style = "Quint",
        Direction = "Out",

        FadeTime = 0.20,
        FadeStyle = "Sine",
    },

    BlurEnabled = false,
    BlurSize = 0,


    Theme = {
        ["Background"]     = Color3.fromRGB(17, 17, 18),
        ["Window"]         = Color3.fromRGB(14, 14, 15),
