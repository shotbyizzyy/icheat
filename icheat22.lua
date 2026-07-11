--[[
    icheat.hook - Premium Framework Client Core
    Architected for high efficiency, complete type safety, and clean UI mechanics.
--]]

local LPH_JIT_MAX      = function(f) return f end
local LPH_NO_VIRTUALIZE = function(f) return f end

getgenv().__icheathook_loaded = nil

task.spawn(function()
    if getgenv().__icheathook_loaded then return end
    getgenv().__icheathook_loaded = true
    
    if not game:IsLoaded() then game.Loaded:Wait() end
    task.wait(1)

    -- API Declarations & Performance Micro-Caches
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")
    local CoreGui = game:GetService("CoreGui")

    local LocalPlayer = Players.LocalPlayer
    local Mouse = LocalPlayer:GetMouse()

    local FromRGB = Color3.fromRGB
    local FromHSV = Color3.fromHSV
    local FromHex = Color3.fromHex
    local UDim2New = UDim2.new
    local UDimNew = UDim.new
    local Vector2New = Vector2.new
    local RectNew = Rect.new
    local MathClamp = math.clamp
    local MathFloor = math.floor
    local TableInsert = table.insert
    local TableFind = table.find
    local TableClone = table.clone
    local StringFormat = string.format
    local StringFind = string.find
    local StringGSub = string.gsub
    local InstanceNew = Instance.new

    local gethui = gethui or function() return CoreGui end

    -- Core Namespace Initialization
    local icheat = { hook = {} }
    local Library = {
        Theme = {},
        Fonts = {},
        Font = nil,
        EspFont = nil,
        MenuKeybind = tostring(Enum.KeyCode.RightShift),
        Flags = {},
        TweenSettings = {
            Time = 0.22,
            Style = Enum.EasingStyle.Circular,
            Direction = Enum.EasingDirection.Out
        },
        FadeSpeed = 0.18,
        _activeSlider = nil,
        _activeColorpicker = nil,
        Folders = {
            Directory = "icheat.hook",
            Configs   = "icheat.hook/Configs",
            Assets    = "icheat.hook/Assets",
            Sounds    = "icheat.hook/Sounds",
        },
        Connections = {},
        Threads = {},
        ThemeItems = {},
        ThemeMap = {},
        OpenFrames = {},
        SetFlags = {},
        UnnamedConnections = 0,
        UnnamedFlags = 0,
        CopiedColor = nil,
        KeyList = nil
    }
    
    Library.__index = Library
    icheat.hook = Library
    getgenv().__icheathook_lib = Library

    -- Premium UI Styling Tokens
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

    -- System Folder Virtualization
    for _, path in pairs(Library.Folders) do 
        if not isfolder(path) then makefolder(path) end
    end

    -- Global Functional Translation Maps
    local KeyTranslationMap = {
        ["Unknown"] = "Unbound", ["LeftShift"] = "LShift", ["RightShift"] = "RShift",
        ["LeftControl"] = "LCtrl", ["RightControl"] = "RCtrl", ["LeftAlt"] = "LAlt",
        ["RightAlt"] = "RAlt", ["Backspace"] = "Back", ["Return"] = "Enter"
    }

    -- Standardized Interpolation & Animation Engine
    local TweenEngine = {} do
        function TweenEngine:Create(item, info, goal, rawInstance)
            local targetInstance = rawInstance and item or item.Instance
            local tweenInfo = info or TweenInfo.new(Library.TweenSettings.Time, Library.TweenSettings.Style, Library.TweenSettings.Direction)
            local activeTween = TweenService:Create(targetInstance, tweenInfo, goal)
            activeTween:Play()
            return activeTween
        end

        function TweenEngine:GetTransparencyProperty(item)
            if item:IsA("Frame") or item:IsA("ScrollingFrame") then return {"BackgroundTransparency"}
            elseif item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then return {"TextTransparency", "BackgroundTransparency"}
            elseif item:IsA("ImageLabel") or item:IsA("ImageButton") then return {"ImageTransparency", "BackgroundTransparency"}
            elseif item:IsA("UIStroke") then return {"Transparency"}
            end
            return nil
        end

        function TweenEngine:Fade(item, property, visibility, speed)
            local currentTransparency = item[property]
            item[property] = visibility and 1 or currentTransparency
            local tween = self:Create(item, TweenInfo.new(speed or Library.FadeSpeed, Library.TweenSettings.Style, Library.TweenSettings.Direction), {
                [property] = visibility and currentTransparency or 1
            }, true)
            
            Library:Connect(tween.Completed, function()
                if not visibility then 
                    task.wait()
                    item[property] = currentTransparency
                end
            end)
            return tween
        end
    end

    -- Unified Wrapper Engine Object Definition
    local InstanceWrapper = {} do
        InstanceWrapper.__index = InstanceWrapper

        function InstanceWrapper.New(className, properties)
            local wrapper = setmetatable({
                Instance = InstanceNew(className),
                Properties = properties,
                Class = className
            }, InstanceWrapper)

            for prop, value in pairs(properties) do
                wrapper.Instance[prop] = value
            end
            return wrapper
        end

        function InstanceWrapper:Animate(info, goal)
            if not self.Instance then return end
            if not info then
                for prop, val in pairs(goal) do self.Instance[prop] = val end
                return
            end
            return TweenEngine:Create(self.Instance, info, goal, true)
        end

        function InstanceWrapper:SetVisibility(visible, speed)
            local root = self.Instance
            if visible then root.Visible = true end
            
            local objects = root:GetDescendants()
            TableInsert(objects, root)

            for _, obj in ipairs(objects) do
                local properties = TweenEngine:GetTransparencyProperty(obj)
                if properties then
                    for _, prop in ipairs(properties) do
                        TweenEngine:Fade(obj, prop, not visible, speed)
                    end
                end
            end
        end

        function InstanceWrapper:AddToTheme(properties)
            if not self.Instance then return end
            Library:AddToTheme(self.Instance, properties)
            return self
        end

        function InstanceWrapper:Connect(eventName, callback, identifier)
            if not self.Instance or not self.Instance[eventName] then return end
            return Library:Connect(self.Instance[eventName], callback, identifier)
        end

        function InstanceWrapper:MakeDraggable()
            local gui = self.Instance
            local dragging, startPos, startMouse

            self:Connect("InputBegan", function(input)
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
                local parentSize = gui.Parent.AbsoluteSize
                
                local newX = MathClamp(startPos.X.Offset + delta.X, -startPos.X.Scale * parentSize.X, parentSize.X - gui.AbsoluteSize.X - startPos.X.Scale * parentSize.X)
                local newY = MathClamp(startPos.Y.Offset + delta.Y, -startPos.Y.Scale * parentSize.Y, parentSize.Y - gui.AbsoluteSize.Y - startPos.Y.Scale * parentSize.Y)
                gui.Position = UDim2New(startPos.X.Scale, newX, startPos.Y.Scale, newY)
            end)
        end

        function InstanceWrapper:Destroy()
            if self.Instance then
                self.Instance:Destroy()
                self.Instance = nil
            end
        end
    end

    -- Background Asynchronous Font Configuration Factory
    local AssetsAssetFactory = {} do
        function AssetsAssetFactory:BootstrapFonts()
            local fontSources = {
                ["Verdana"]          = "https://github.com/Syqx906/ICheat-fonts/raw/refs/heads/main/verdana.ttf",
                ["SmallestPixel"]    = "https://github.com/Syqx906/ICheat-fonts/raw/refs/heads/main/smallest_pixel-7.ttf",
                ["ProggyClean"]      = "https://github.com/Syqx906/ICheat-fonts/raw/refs/heads/main/proggy-clean.ttf",
                ["TahomaXP"]         = "https://github.com/Syqx906/ICheat-fonts/raw/refs/heads/main/windows-xp-tahoma.ttf",
                ["Minecraftia"]      = "https://github.com/Syqx906/ICheat-fonts/raw/refs/heads/main/minecraftia-regular.ttf"
            }

            for name, url in pairs(fontSources) do
                task.spawn(function()
                    local jsonPath = StringFormat("%s/%s.json", Library.Folders.Assets, name)
                    local ttfPath  = StringFormat("%s/%s.ttf", Library.Folders.Assets, name)
                    
                    if not isfile(jsonPath) then
                        if not isfile(ttfPath) then
                            local ok, data = pcall(game.HttpGet, game, url)
                            if ok then writefile(ttfPath, data) else return end
                        end
                        local config = {
                            name = name,
                            faces = {{ name = "Regular", weight = 400, style = "Normal", assetId = getcustomasset(ttfPath) }}
                        }
                        writefile(jsonPath, HttpService:JSONEncode(config))
                    end
                    
                    local registeredFont = Font.new(getcustomasset(jsonPath))
                    if name == "Verdana" then Library.Font = registeredFont
                    elseif name == "TahomaXP" then Library.EspFont = registeredFont end
                    Library.Fonts[name] = registeredFont
                end)
            end
            Library.Fonts["Gotham"] = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)
            if not Library.Font then Library.Font = Library.Fonts["Gotham"] end
            if not Library.EspFont then Library.EspFont = Library.Fonts["Gotham"] end
        end
    end
    AssetsAssetFactory:BootstrapFonts()

    -- Infrastructure Lifecycle & API Management Methods
    function Library:Connect(event, callback, identifier)
        self.UnnamedConnections = self.UnnamedConnections + 1
        local trackingName = identifier or StringFormat("hook_conn_%d", self.UnnamedConnections)
        local connectionObj = {
            Event = event,
            Callback = callback,
            Name = trackingName,
            Connection = event:Connect(callback)
        }
        TableInsert(self.Connections, connectionObj)
        return connectionObj
    end

    function Library:SafeCall(func, ...)
        local success, result = pcall(func, ...)
        if not success then
            warn("[icheat.hook Internal Exception Error]: " .. tostring(result))
        end
        return success, result
    end

    function Library:AddToTheme(uiInstance, structuralProperties)
        local data = { Instance = uiInstance, Properties = structuralProperties }
        for prop, colorKey in pairs(structuralProperties) do
            if type(colorKey) == "string" and self.Theme[colorKey] then
                uiInstance[prop] = self.Theme[colorKey]
            end
        end
        TableInsert(self.ThemeItems, data)
        self.ThemeMap[uiInstance] = data
    end

    function Library:UpdateThemeColor(key, newColor)
        if not self.Theme[key] then return end
        self.Theme[key] = newColor
        for _, item in ipairs(self.ThemeItems) do
            if item.Properties[key] then
                for prop, boundKey in pairs(item.Properties) do
                    if boundKey == key then item.Instance[prop] = newColor end
                end
            end
        end
    end

    function Library:IsMouseOverObject(wrappedInstance)
        local inst = wrappedInstance.Instance
        local mousePos = UserInputService:GetMouseLocation()
        return mousePos.X >= inst.AbsolutePosition.X and mousePos.X <= inst.AbsolutePosition.X + inst.AbsoluteSize.X and
               mousePos.Y >= inst.AbsolutePosition.Y and mousePos.Y <= inst.AbsolutePosition.Y + inst.AbsoluteSize.Y
    end

    -- Universal Native Input Processing Thread Subsystem
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        if Library._activeSlider and Library._activeSlider.Sliding then
            local slider = Library._activeSlider
            local frame = slider.UIElements.SliderFrame.Instance
            local relativeX = MathClamp((input.Position.X - frame.AbsolutePosition.X) / frame.AbsoluteSize.X, 0, 1)
            slider:Set(((slider.Max - slider.Min) * relativeX) + slider.Min)
        end
        if Library._activeColorpicker then
            local cp = Library._activeColorpicker
            if cp.SlidingPalette then cp:UpdateFromMousePalette(input)
            elseif cp.SlidingHue then cp:UpdateFromMouseHue(input)
            elseif cp.SlidingAlpha then cp:UpdateFromMouseAlpha(input) end
        end
    end)

    -- Primary Container Hierarchy Setup
    Library.Holder = InstanceWrapper.New("ScreenGui", {
        Parent = gethui(),
        Name = HttpService:GenerateGUID(false),
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        DisplayOrder = 10,
        IgnoreGuiInset = true
    })

    Library.UnusedHolder = InstanceWrapper.New("ScreenGui", {
        Parent = gethui(),
        Enabled = false
    })

    Library.NotifHolder = InstanceWrapper.New("Frame", {
        Parent = Library.Holder.Instance,
        AnchorPoint = Vector2New(1, 0),
        Position = UDim2New(1, -20, 0, 20),
        Size = UDim2New(0, 280, 1, -40),
        BackgroundTransparency = 1
    })

    InstanceWrapper.New("UIListLayout", {
        Parent = Library.NotifHolder.Instance,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        Padding = UDimNew(0, 8)
    })

    -- Component Object Model: Premium Watermark Module
    function Library:CreateWatermark(titleText)
        local waterObject = {}
        local panel = InstanceWrapper.New("Frame", {
            Parent = self.Holder.Instance,
            Position = UDim2New(0.5, -100, 0, 30),
            Size = UDim2New(0, 200, 0, 32),
            BackgroundColor3 = self.Theme["Background 1"],
            BorderSizePixel = 0
        }):AddToTheme({BackgroundColor3 = "Background 1"})

        local stroke = InstanceWrapper.New("UIStroke", {
            Parent = panel.Instance,
            Color = self.Theme["Accent"],
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        }):AddToTheme({Color = "Accent"})

        local visualGlow = InstanceWrapper.New("ImageLabel", {
            Parent = panel.Instance,
            AnchorPoint = Vector2New(0.5, 0.5),
            Position = UDim2New(0.5, 0, 0.5, 0),
            Size = UDim2New(1, 30, 1, 30),
            BackgroundTransparency = 1,
            Image = "rbxassetid://18245826428",
            ImageColor3 = self.Theme["Accent"],
            ImageTransparency = 1 - self.Theme["Glow Intensity"],
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = RectNew(21, 21, 79, 79),
            ZIndex = -1
        }):AddToTheme({ImageColor3 = "Accent"})

        local label = InstanceWrapper.New("TextLabel", {
            Parent = panel.Instance,
            Size = UDim2New(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = titleText,
            TextColor3 = self.Theme["Text"],
            Font = Enum.Font.SourceSans,
            FontFace = self.Font,
            TextSize = 13
        }):AddToTheme({TextColor3 = "Text"})

        panel:MakeDraggable()

        function waterObject:SetText(newText)
            label.Instance.Text = newText
            local textBounds = label.Instance.TextBounds.X
            panel.Instance.Size = UDim2New(0, textBounds + 30, 0, 32)
        end

        function waterObject:SetVisible(state)
            panel.Instance.Visible = state
        end

        waterObject:SetText(titleText)
        return waterObject
    end

    -- Clean Framework De-initialization Mechanics
    function Library:Unload()
        for _, conn in ipairs(self.Connections) do
            if conn.Connection then conn.Connection:Disconnect() end
        end
        if self.Holder then self.Holder:Destroy() end
        if self.UnusedHolder then self.UnusedHolder:Destroy() end
        getgenv().__icheathook_loaded = nil
        getgenv().__icheathook_lib = nil
    end

    return Library
end)