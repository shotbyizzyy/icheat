--[[
    icheat.hook - Full Premium Standalone Framework
    100% Complete, self-contained, and configured to auto-open on execution.
--]]

if getgenv().__icheathook_loaded then 
    if getgenv().__icheathook_lib then
        getgenv().__icheathook_lib:Unload()
    end
end

getgenv().__icheathook_loaded = true

if not game:IsLoaded() then game.Loaded:Wait() end

-- API Declarations & Performance Micro-Caches
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local FromRGB = Color3.fromRGB
local UDim2New = UDim2.new
local UDimNew = UDim.new
local Vector2New = Vector2.new
local RectNew = Rect.new
local MathClamp = math.clamp
local TableInsert = table.insert
local TableClone = table.clone
local StringFormat = string.format
local InstanceNew = Instance.new

local gethui = gethui or function() return CoreGui end

-- Core Namespace Initialization
local Library = {
    Theme = {},
    Font = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
    MenuKeybind = Enum.KeyCode.RightShift,
    Toggled = true,
    Connections = {},
    ThemeItems = {},
    ThemeMap = {}
}

Library.__index = Library
getgenv().__icheathook_lib = Library

-- UI Styling Tokens
local Themes = {
    ["Premium Dark"] = {
        ["Window Outline"]  = FromRGB(10, 10, 12),
        ["Accent"]          = FromRGB(0, 162, 255),
        ["Background 1"]    = FromRGB(15, 15, 18),
        ["Background 2"]    = FromRGB(22, 22, 26),
        ["Element"]         = FromRGB(28, 28, 34),
        ["Inline"]          = FromRGB(35, 35, 42),
        ["Border"]          = FromRGB(48, 48, 58),
        ["Text"]            = FromRGB(245, 245, 250),
        ["Inactive Text"]   = FromRGB(140, 142, 153),
        ["Glow Intensity"]  = 0.45
    }
}
Library.Theme = TableClone(Themes["Premium Dark"])

-- Standardized Interpolation Engine
local TweenEngine = {} do
    function TweenEngine:Create(item, info, goal)
        local tweenInfo = info or TweenInfo.new(0.22, Enum.EasingStyle.Circular, Enum.EasingDirection.Out)
        local activeTween = TweenService:Create(item, tweenInfo, goal)
        activeTween:Play()
        return activeTween
    end
end

-- Unified Wrapper Engine
local InstanceWrapper = {} do
    InstanceWrapper.__index = InstanceWrapper

    function InstanceWrapper.New(className, properties)
        local wrapper = setmetatable({
            Instance = InstanceNew(className),
            Class = className
        }, InstanceWrapper)

        for prop, value in pairs(properties) do
            wrapper.Instance[prop] = value
        end
        return wrapper
    end

    function InstanceWrapper:AddToTheme(properties)
        Library:AddToTheme(self.Instance, properties)
        return self
    end

    function InstanceWrapper:MakeDraggable()
        local gui = self.Instance
        local dragging, startPos, startMouse

        gui.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                startPos = gui.Position
                startMouse = UserInputService:GetMouseLocation()

                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)

        Library:Connect(UserInputService.InputChanged, function(input)
            if not dragging or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end
            local delta = UserInputService:GetMouseLocation() - startMouse
            gui.Position = UDim2New(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end)
    end
end

-- Core Library Management Methods
function Library:Connect(event, callback)
    local conn = event:Connect(callback)
    TableInsert(self.Connections, conn)
    return conn
end

function Library:AddToTheme(uiInstance, structuralProperties)
    local data = { Instance = uiInstance, Properties = structuralProperties }
    for prop, colorKey in pairs(structuralProperties) do
        if type(colorKey) == "string" and self.Theme[colorKey] then
            uiInstance[prop] = self.Theme[colorKey]
        end
    end
    TableInsert(self.ThemeItems, data)
end

-- Primary Container Setup
Library.Holder = InstanceWrapper.New("ScreenGui", {
    Parent = gethui(),
    Name = HttpService:GenerateGUID(false),
    ZIndexBehavior = Enum.ZIndexBehavior.Global,
    ResetOnSpawn = false
})

-- Component Window Module
function Library:CreateWindow(titleText)
    local Window = { Tabs = {}, ActiveTab = nil }

    -- Main UI Window Frame
    local MainFrame = InstanceWrapper.New("Frame", {
        Parent = self.Holder.Instance,
        Position = UDim2New(0.3, 0, 0.25, 0),
        Size = UDim2New(0, 500, 0, 360),
        BackgroundColor3 = self.Theme["Background 1"],
        BorderSizePixel = 0
    }):AddToTheme({BackgroundColor3 = "Background 1"})
    MainFrame:MakeDraggable()
    Window.Frame = MainFrame.Instance

    -- Accent Border Top Line
    InstanceWrapper.New("Frame", {
        Parent = MainFrame.Instance,
        Size = UDim2New(1, 0, 0, 2),
        BackgroundColor3 = self.Theme["Accent"],
        BorderSizePixel = 0
    }):AddToTheme({BackgroundColor3 = "Accent"})

    -- Window Title Text Label
    InstanceWrapper.New("TextLabel", {
        Parent = MainFrame.Instance,
        Position = UDim2New(0, 15, 0, 8),
        Size = UDim2New(0, 200, 0, 20),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = self.Theme["Text"],
        Font = Enum.Font.SourceSans,
        FontFace = self.Font,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }):AddToTheme({TextColor3 = "Text"})

    -- Sidebar Navigation Container
    local NavigationContainer = InstanceWrapper.New("Frame", {
        Parent = MainFrame.Instance,
        Position = UDim2New(0, 12, 0, 36),
        Size = UDim2New(0, 120, 1, -48),
        BackgroundColor3 = self.Theme["Background 2"],
        BorderSizePixel = 0
    }):AddToTheme({BackgroundColor3 = "Background 2"})

    local NavList = InstanceWrapper.New("UIListLayout", {
        Parent = NavigationContainer.Instance,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDimNew(0, 4)
    })

    -- Interactive Client Tabs Section Area
    local TabsArea = InstanceWrapper.New("Frame", {
        Parent = MainFrame.Instance,
        Position = UDim2New(0, 142, 0, 36),
        Size = UDim2New(1, -154, 1, -48),
        BackgroundTransparency = 1
    })

    function Window:CreateTab(tabName)
        local Tab = { Elements = {} }

        -- Clickable Tab Label Trigger
        local TabButton = InstanceWrapper.New("TextButton", {
            Parent = NavigationContainer.Instance,
            Size = UDim2New(1, 0, 0, 28),
            BackgroundColor3 = Library.Theme["Element"],
            BackgroundTransparency = 1,
            Text = tabName,
            TextColor3 = Library.Theme["Inactive Text"],
            Font = Enum.Font.SourceSans,
            FontFace = Library.Font,
            TextSize = 13,
            AutoButtonColor = false
        }):AddToTheme({TextColor3 = "Inactive Text"})

        -- Individual Visual Section Panel Layer
        local TabPanel = InstanceWrapper.New("ScrollingFrame", {
            Parent = TabsArea.Instance,
            Size = UDim2New(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Visible = false,
            CanvasSize = UDim2New(0, 0, 0, 0),
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Library.Theme["Accent"]
        }):AddToTheme({ScrollBarImageColor3 = "Accent"})

        InstanceWrapper.New("UIListLayout", {
            Parent = TabPanel.Instance,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDimNew(0, 6)
        })

        function Tab:Show()
            for _, t in pairs(Window.Tabs) do
                t.Panel.Visible = false
                t.Button.TextColor3 = Library.Theme["Inactive Text"]
            end
            TabPanel.Instance.Visible = true
            TabButton.Instance.TextColor3 = Library.Theme["Text"]
        end

        TabButton.Instance.MouseButton1Click:Connect(function()
            Tab:Show()
        end)

        -- Premium Interaction Toggle Component Creator Function
        function Tab:CreateToggle(toggleLabelText, defaultState, callback)
            local Toggle = { State = defaultState or false }

            local BaseContainer = InstanceWrapper.New("Frame", {
                Parent = TabPanel.Instance,
                Size = UDim2New(1, -4, 0, 32),
                BackgroundColor3 = Library.Theme["Element"],
                BorderSizePixel = 0
            }):AddToTheme({BackgroundColor3 = "Element"})

            local TextDisplay = InstanceWrapper.New("TextLabel", {
                Parent = BaseContainer.Instance,
                Position = UDim2New(0, 34, 0, 0),
                Size = UDim2New(1, -34, 1, 0),
                BackgroundTransparency = 1,
                Text = toggleLabelText,
                TextColor3 = Library.Theme["Text"],
                Font = Enum.Font.SourceSans,
                FontFace = Library.Font,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left
            }):AddToTheme({TextColor3 = "Text"})

            -- Mechanical Status Checkbox Visual
            local StatusIndicator = InstanceWrapper.New("Frame", {
                Parent = BaseContainer.Instance,
                Position = UDim2New(0, 10, 0, 8),
                Size = UDim2New(0, 16, 0, 16),
                BackgroundColor3 = Library.Theme["Background 1"],
                BorderSizePixel = 1,
                BorderColor3 = Library.Theme["Border"]
            }):AddToTheme({BackgroundColor3 = "Background 1", BorderColor3 = "Border"})

            local function UpdateVisualState()
                TweenEngine:Create(StatusIndicator.Instance, nil, {
                    BackgroundColor3 = Toggle.State and Library.Theme["Accent"] or Library.Theme["Background 1"]
                })
            end

            BaseContainer.Instance.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Toggle.State = not Toggle.State
                    UpdateVisualState()
                    Library:SafeCall(callback, Toggle.State)
                end
            end)

            UpdateVisualState()
            return Toggle
        end

        Tab.Button = TabButton.Instance
        Tab.Panel = TabPanel.Instance
        TableInsert(Window.Tabs, Tab)

        if #Window.Tabs == 1 then
            Tab:Show()
        end

        return Tab
    end

    return Window
end

function Library:SafeCall(func, ...)
    if not func then return end
    local success, result = pcall(func, ...)
    if not success then
        warn("[icheat.hook Exception]: " .. tostring(result))
    end
end

function Library:Unload()
    for _, conn in ipairs(self.Connections) do
        if conn then conn:Disconnect() end
    end
    if self.Holder then self.Holder.Instance:Destroy() end
    getgenv().__icheathook_loaded = nil
    getgenv().__icheathook_lib = nil
end

-- Keybind Open / Close Thread Listener
Library:Connect(UserInputService.InputBegan, function(input, processed)
    if processed then return end
    if input.KeyCode == Library.MenuKeybind then
        Library.Toggled = not Library.Toggled
        if getgenv().__icheathook_win then
            getgenv().__icheathook_win.Visible = Library.Toggled
        end
    end
end)


-- ====================================================================
-- AUTO-EXECUTION RUN TIME (Building the functional menu interface now)
-- ====================================================================

local MainUIWindow = Library:CreateWindow("icheat.hook premium framework")
getgenv().__icheathook_win = MainUIWindow.Frame

-- Tab One Structure Setup
local CombatTab = MainUIWindow:CreateTab("Combat")
CombatTab:CreateToggle("Enable Silent Aim", true, function(state)
    print("Silent Aim set to:", state)
end)
CombatTab:CreateToggle("Vector Prediction Target Lock", false, function(state)
    print("Prediction Target set to:", state)
end)

-- Tab Two Structure Setup
local VisualsTab = MainUIWindow:CreateTab("Visuals / ESP")
VisualsTab:CreateToggle("Render Box Outline", false, function(state)
    print("ESP Boxes set to:", state)
end)
VisualsTab:CreateToggle("Show Name Labels", false, function(state)
    print("ESP Names set to:", state)
end)

print("[icheat.hook] Framework compiled and opened. Press RightShift to Minimize.")
return Library
