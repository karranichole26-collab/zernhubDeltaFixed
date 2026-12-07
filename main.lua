-- ZERN HUB - iOS Delta Fixed (Keyless)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)

if not PlayerGui then
    warn("[Zern Hub] PlayerGui not found")
    return
end

-- Clean old GUIs
pcall(function()
    for _, name in ipairs({"Zern Hub", "ZernKeyLogin", "ZernIntro", "ZernHubTest"}) do
        local old = PlayerGui:FindFirstChild(name)
        if old then old:Destroy() end
    end
end)

local function StartZernHub()
    local success, err = pcall(function()
        local Workspace = game:GetService("Workspace")
        local UserInputService = game:GetService("UserInputService")
        local RunService = game:GetService("RunService")
        local HttpService = game:GetService("HttpService")
        local CollectionService = game:GetService("CollectionService")
        local TweenService = game:GetService("TweenService")

        -------------------------------------------------
        -- EXECUTOR DETECTION
        -------------------------------------------------
        local EXEC_NAME = ""
        pcall(function()
            EXEC_NAME = string.lower(
                (identifyexecutor and identifyexecutor()) or
                (getexecutorname and getexecutorname()) or
                (getexecutor and getexecutor()) or ""
            )
        end)

        local IS_SOLARA = EXEC_NAME:find("solara") ~= nil
        local IS_DELTA  = EXEC_NAME:find("delta") ~= nil

        local CAN_FIRE_TOUCH = not IS_SOLARA
        local fireTouchInterest = nil
        if CAN_FIRE_TOUCH then
            pcall(function()
                if type(firetouchinterest) == "function" then
                    fireTouchInterest = firetouchinterest
                elseif typeof(_G) == "table" and type(_G.firetouchinterest) == "function" then
                    fireTouchInterest = _G.firetouchinterest
                end
            end)
        end

        -------------------------------------------------
        -- SETTINGS
        -------------------------------------------------
        local PULL_ENABLED = true
        local magnetSmoothness = 0.1
        local pullRadius = 30
        local burstStrength = 11
        local WALK_SPEED_ENABLED = true
        local CUSTOM_WALKSPEED = 21.5
        local DEFAULT_WALKSPEED = 16
        local CF_SPEED_ENABLED = false
        local CF_SPEED_BOOST = 5.7
        local HITBOX_ENABLED = true
        local HITBOX_SIZE = 2.3
        local DEFAULT_HITBOX_SIZE = Vector3.new(2, 2, 1)
        local ROUND_HITBOX_ENABLED = false
        local ROUND_HITBOX_SIZE = 3.5
        local ROUND_HITBOX_TRANSPARENCY = 0.75
        local TR_ENABLED = true
        local TR_SIZE = 4.0
        local TR_TRANS = 1
        local AUTO_STICKY_ENABLED = false
        local balanceRadius = 5.6
        local correctionSpeed = 3.0
        local yOffset = 3.3
        local BOOST_POWER = 50
        local OG_CATCH_ENABLED = false
        local OG_CATCH_ANGLE = 80
        local AUTO_BOOST_ENABLED = false
        local AUTO_BOOST_FORCE = 80
        local ANTI_BALL_PHASE_ENABLED = false
        local AUTO_SIDE_TECH_ENABLED = false
        local AST_DETECT_RANGE = 10
        local EXT_REACH_ENABLED = false
        local EXT_REACH_DISTANCE = 195
        local BALL_TP_ENABLED = false
        local BALL_TP_REACH = 15
        local PREPACKET_ENABLED = false

        local Keys = {
            PullHold = {Kind = "Mouse", Code = Enum.UserInputType.MouseButton1},
            PullToggle = {Kind = "Key", Code = Enum.KeyCode.P},
            WalkSpeed = {Kind = "Key", Code = Enum.KeyCode.V},
            AutoBoost = {Kind = "Key", Code = Enum.KeyCode.ButtonR1},
            AutoSideTech = {Kind = "Key", Code = Enum.KeyCode.ButtonL1},
            CfSpeed = {Kind = "Key", Code = Enum.KeyCode.ButtonR3}
        }

        -------------------------------------------------
        -- BALL CACHE
        -------------------------------------------------
        local cachedBall = nil
        local function considerBall(obj)
            if obj:IsA("BasePart") and obj.Name == "Football" then
                cachedBall = obj
            end
        end
        task.spawn(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                considerBall(obj)
                if cachedBall then break end
            end
        end)
        Workspace.DescendantAdded:Connect(function(obj)
            if not cachedBall or not cachedBall.Parent then
                considerBall(obj)
            end
        end)
        Workspace.DescendantRemoving:Connect(function(obj)
            if obj == cachedBall then cachedBall = nil end
        end)
        local function getFootball()
            if cachedBall and cachedBall.Parent then return cachedBall end
            return nil
        end

        -------------------------------------------------
        -- CHARACTER
        -------------------------------------------------
        local character = LocalPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local characterHasBall = false
        local characterConnections = {}
        local isPulling = false

        local function bindCharacter(newCharacter)
            for _, c in ipairs(characterConnections) do pcall(function() c:Disconnect() end) end
            table.clear(characterConnections)

            character = newCharacter
            humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
            humanoid = character:WaitForChild("Humanoid", 5)

            if humanoid and WALK_SPEED_ENABLED then
                humanoid.WalkSpeed = CUSTOM_WALKSPEED
            end
        end

        if character then bindCharacter(character) end
        LocalPlayer.CharacterAdded:Connect(bindCharacter)

        -------------------------------------------------
        -- SIMPLE GUI (works better on iOS)
        -------------------------------------------------
        local mainGui = Instance.new("ScreenGui")
        mainGui.Name = "Zern Hub"
        mainGui.ResetOnSpawn = false
        mainGui.IgnoreGuiInset = true
        mainGui.Parent = PlayerGui

        local BG = Color3.fromRGB(15, 25, 40)
        local CARD = Color3.fromRGB(25, 45, 65)
        local ACCENT = Color3.fromRGB(200, 30, 40)
        local TEXT = Color3.fromRGB(220, 235, 255)
        local DIM = Color3.fromRGB(130, 160, 190)

        local panel = Instance.new("Frame")
        panel.Size = UDim2.fromOffset(300, 480)
        panel.Position = UDim2.fromScale(0.5, 0.5)
        panel.AnchorPoint = Vector2.new(0.5, 0.5)
        panel.BackgroundColor3 = BG
        panel.BorderSizePixel = 0
        panel.Parent = mainGui
        Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

        local header = Instance.new("Frame")
        header.Size = UDim2.new(1, 0, 0, 50)
        header.BackgroundColor3 = Color3.fromRGB(25, 60, 100)
        header.BorderSizePixel = 0
        header.Parent = panel
        Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -20, 1, 0)
        title.Position = UDim2.fromOffset(12, 0)
        title.BackgroundTransparency = 1
        title.Text = "❄ ZERN HUB (iOS)"
        title.TextColor3 = Color3.new(1, 1, 1)
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = header

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.fromOffset(30, 30)
        closeBtn.Position = UDim2.new(1, -40, 0.5, -15)
        closeBtn.BackgroundColor3 = ACCENT
        closeBtn.Text = "X"
        closeBtn.TextColor3 = Color3.new(1, 1, 1)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 14
        closeBtn.Parent = header
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
        closeBtn.MouseButton1Click:Connect(function()
            mainGui.Enabled = false
        end)

        -- Scroll content
        local content = Instance.new("ScrollingFrame")
        content.Size = UDim2.new(1, -16, 1, -60)
        content.Position = UDim2.fromOffset(8, 55)
        content.BackgroundTransparency = 1
        content.ScrollBarThickness = 4
        content.CanvasSize = UDim2.new(0, 0, 0, 800)
        content.Parent = panel

        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 8)
        list.Parent = content

        local function makeToggle(name, default, callback)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 36)
            row.BackgroundColor3 = CARD
            row.Parent = content
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.65, 0, 1, 0)
            lbl.Position = UDim2.fromOffset(12, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = name
            lbl.TextColor3 = TEXT
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 13
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local on = default
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.fromOffset(55, 24)
            btn.Position = UDim2.new(1, -65, 0.5, -12)
            btn.BackgroundColor3 = on and ACCENT or Color3.fromRGB(40, 50, 70)
            btn.Text = on and "ON" or "OFF"
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 11
            btn.Parent = row
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

            btn.MouseButton1Click:Connect(function()
                on = not on
                btn.Text = on and "ON" or "OFF"
                btn.BackgroundColor3 = on and ACCENT or Color3.fromRGB(40, 50, 70)
                callback(on)
            end)
        end

        -- Toggles
        makeToggle("WalkSpeed", true, function(v)
            WALK_SPEED_ENABLED = v
            if humanoid then
                humanoid.WalkSpeed = v and CUSTOM_WALKSPEED or DEFAULT_WALKSPEED
            end
        end)

        makeToggle("Hitbox Expand", true, function(v)
            HITBOX_ENABLED = v
        end)

        makeToggle("Tackle Reach", true, function(v)
            TR_ENABLED = v
        end)

        makeToggle("Pull Vector", true, function(v)
            PULL_ENABLED = v
        end)

        makeToggle("Auto Sticky", false, function(v)
            AUTO_STICKY_ENABLED = v
        end)

        makeToggle("OG Catch", false, function(v)
            OG_CATCH_ENABLED = v
        end)

        makeToggle("Ball TP", false, function(v)
            BALL_TP_ENABLED = v
        end)

        makeToggle("Extended Reach", false, function(v)
            EXT_REACH_ENABLED = v
        end)

        makeToggle("CFrame Speed", false, function(v)
            CF_SPEED_ENABLED = v
        end)

        makeToggle("Auto Side-Tech", false, function(v)
            AUTO_SIDE_TECH_ENABLED = v
        end)

        -- Info label
        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(1, 0, 0, 40)
        info.BackgroundTransparency = 1
        info.Text = "RightShift = Hide/Show\nDrag the top bar to move"
        info.TextColor3 = DIM
        info.Font = Enum.Font.Gotham
        info.TextSize = 12
        info.Parent = content

        -- Dragging
        local dragging, dragStart, startPos
        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = panel.Position
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)

        -- Hide key
        UserInputService.InputBegan:Connect(function(input, gp)
            if gp then return end
            if input.KeyCode == Enum.KeyCode.RightShift then
                mainGui.Enabled = not mainGui.Enabled
            end
        end)

        -- Walkspeed loop
        RunService.Heartbeat:Connect(function()
            if humanoid and humanoid.Parent and WALK_SPEED_ENABLED then
                if humanoid.WalkSpeed ~= CUSTOM_WALKSPEED then
                    humanoid.WalkSpeed = CUSTOM_WALKSPEED
                end
            end
        end)

        print("[Zern Hub] Loaded successfully on iOS Delta")
    end)

    if not success then
        warn("[Zern Hub] Error:", err)
    end
end

-- Start immediately
StartZernHub()
