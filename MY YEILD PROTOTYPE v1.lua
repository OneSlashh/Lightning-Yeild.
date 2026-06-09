-- Lightning Yield - WORKING AUTOCOMPLETE

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

player.CharacterAdded:Connect(function(char)
    character = char
    root = char:WaitForChild("HumanoidRootPart")
    humanoid = char:WaitForChild("Humanoid")
end)

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LightningYield"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 42)
MainFrame.Position = UDim2.new(1, -272, 1, -54)
MainFrame.BackgroundTransparency = 1
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(18, 35, 72)
TitleBar.BackgroundTransparency = 0.25
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -12, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ Lightning Yield"
Title.TextColor3 = Color3.fromRGB(200, 225, 255)
Title.TextSize = 13
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local Notif = Instance.new("TextLabel")
Notif.Size = UDim2.new(1, -20, 0, 22)
Notif.Position = UDim2.new(0, 10, 0, -28)
Notif.BackgroundColor3 = Color3.fromRGB(18, 40, 90)
Notif.BackgroundTransparency = 0.3
Notif.TextColor3 = Color3.fromRGB(140, 210, 255)
Notif.TextSize = 11
Notif.Font = Enum.Font.Gotham
Notif.Text = ""
Notif.TextTransparency = 1
Notif.Parent = MainFrame
Instance.new("UICorner", Notif).CornerRadius = UDim.new(0, 6)

local function showNotif(msg)
    Notif.Text = msg
    Notif.TextTransparency = 0
    task.delay(2, function() Notif.TextTransparency = 1 end)
end

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -42)
ContentFrame.Position = UDim2.new(0, 0, 0, 42)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Visible = false
ContentFrame.Parent = MainFrame

-- Command input box
local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -16, 0, 28)
CmdBox.Position = UDim2.new(0, 8, 0, 6)
CmdBox.BackgroundColor3 = Color3.fromRGB(12, 25, 60)
CmdBox.BackgroundTransparency = 0.4
CmdBox.PlaceholderText = "Type command... (suggestions appear)"
CmdBox.Text = ""
CmdBox.TextColor3 = Color3.fromRGB(190, 220, 255)
CmdBox.PlaceholderColor3 = Color3.fromRGB(80, 120, 180)
CmdBox.TextSize = 12
CmdBox.Font = Enum.Font.Gotham
CmdBox.ClearTextOnFocus = false
CmdBox.Parent = ContentFrame
Instance.new("UICorner", CmdBox).CornerRadius = UDim.new(0, 7)

-- AUTOCOMPLETE SUGGESTION FRAME
local SuggestionFrame = Instance.new("Frame")
SuggestionFrame.Size = UDim2.new(1, -16, 0, 100)
SuggestionFrame.Position = UDim2.new(0, 8, 0, 36)
SuggestionFrame.BackgroundColor3 = Color3.fromRGB(12, 25, 60)
SuggestionFrame.BackgroundTransparency = 0.2
SuggestionFrame.Visible = false
SuggestionFrame.ZIndex = 10
SuggestionFrame.Parent = ContentFrame
Instance.new("UICorner", SuggestionFrame).CornerRadius = UDim.new(0, 7)

local SuggestionList = Instance.new("ScrollingFrame")
SuggestionList.Size = UDim2.new(1, -4, 1, -4)
SuggestionList.Position = UDim2.new(0, 2, 0, 2)
SuggestionList.BackgroundTransparency = 1
SuggestionList.ScrollBarThickness = 3
SuggestionList.BorderSizePixel = 0
SuggestionList.Parent = SuggestionFrame

local SuggestionLayout = Instance.new("UIListLayout")
SuggestionLayout.SortOrder = Enum.SortOrder.LayoutOrder
SuggestionLayout.Padding = UDim.new(0, 1)
SuggestionLayout.Parent = SuggestionList

-- Commands list
local allCommands = {
    "fly", "unfly", "flyspeed", "noclip", "unnoclip", "speed", "jp", "gravity",
    "sit", "jump", "infjump", "uninfjump", "spin", "unspin", "trip", "norotate",
    "autorotate", "god", "ungod", "invisible", "visible", "ff", "unff", "kill",
    "respawn", "refresh", "reset", "rejoin", "btools", "nohats", "drophats",
    "noarms", "nolegs", "nolimbs", "noface", "blockhead", "day", "night",
    "fullbright", "nofog", "fov", "goto", "bring", "tppos", "chat", "spam",
    "unspam", "freecam", "unfreecam", "esp", "noesp", "xray", "noxray",
    "animate", "noanim", "reanim", "reach", "noreach", "serverinfo", "hideiy"
}

-- Update suggestions as you type
CmdBox:GetPropertyChangedSignal("Text"):Connect(function()
    local text = CmdBox.Text:lower()
    local spacePos = text:find(" ")
    local searchText = spacePos and text:sub(1, spacePos - 1) or text
    
    -- Clear old suggestions
    for _, child in ipairs(SuggestionList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    if searchText == "" or searchText:find(" ") then
        SuggestionFrame.Visible = false
        return
    end
    
    -- Find matching commands
    local matches = {}
    for _, cmd in ipairs(allCommands) do
        if cmd:sub(1, #searchText) == searchText then
            table.insert(matches, cmd)
        end
    end
    
    if #matches > 0 then
        -- Show up to 6 suggestions
        local showCount = math.min(#matches, 6)
        SuggestionFrame.Size = UDim2.new(1, -16, 0, 28 + (showCount * 20))
        SuggestionFrame.Visible = true
        
        for i, match in ipairs(matches) do
            if i <= 6 then -- Only show first 6
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, 0, 0, 19)
                btn.BackgroundColor3 = Color3.fromRGB(20, 45, 95)
                btn.BackgroundTransparency = 0.3
                btn.Text = "  " .. match
                btn.TextColor3 = Color3.fromRGB(200, 225, 255)
                btn.TextSize = 11
                btn.Font = Enum.Font.Gotham
                btn.TextXAlignment = Enum.TextXAlignment.Left
                btn.BorderSizePixel = 0
                btn.Parent = SuggestionList
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
                
                btn.MouseEnter:Connect(function()
                    btn.BackgroundTransparency = 0.1
                    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
                end)
                btn.MouseLeave:Connect(function()
                    btn.BackgroundTransparency = 0.3
                    btn.TextColor3 = Color3.fromRGB(200, 225, 255)
                end)
                btn.MouseButton1Click:Connect(function()
                    CmdBox.Text = match .. " "
                    CmdBox.CursorPosition = #CmdBox.Text + 1
                    SuggestionFrame.Visible = false
                    CmdBox:CaptureFocus()
                end)
            end
        end
        
        SuggestionList.CanvasSize = UDim2.new(0, 0, 0, #matches * 20)
    else
        SuggestionFrame.Visible = false
    end
end)

-- Hide suggestions when focus lost
CmdBox.FocusLost:Connect(function()
    task.wait(0.15)
    if not CmdBox:IsFocused() then
        SuggestionFrame.Visible = false
    end
end)

-- Show suggestions when focused
CmdBox.Focused:Connect(function()
    if CmdBox.Text ~= "" then
        -- Trigger the text changed event
        local text = CmdBox.Text
        CmdBox.Text = text
    end
end)

-- Command buttons frame
local CommandsFrame = Instance.new("ScrollingFrame")
CommandsFrame.Size = UDim2.new(1, -16, 1, -90)
CommandsFrame.Position = UDim2.new(0, 8, 0, 75)
CommandsFrame.BackgroundTransparency = 1
CommandsFrame.ScrollBarThickness = 3
CommandsFrame.BorderSizePixel = 0
CommandsFrame.Parent = ContentFrame

local UIList = Instance.new("UIListLayout")
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Padding = UDim.new(0, 2)
UIList.Parent = CommandsFrame

-- Create command buttons
for _, cmdName in ipairs(allCommands) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 22)
    btn.BackgroundColor3 = Color3.fromRGB(20, 45, 95)
    btn.BackgroundTransparency = 0.75
    btn.Text = "  " .. cmdName
    btn.TextColor3 = Color3.fromRGB(160, 205, 255)
    btn.TextSize = 11
    btn.Font = Enum.Font.Gotham
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.BorderSizePixel = 0
    btn.Parent = CommandsFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    btn.MouseButton1Click:Connect(function()
        CmdBox.Text = cmdName .. " "
        CmdBox:CaptureFocus()
    end)
end

CommandsFrame.CanvasSize = UDim2.new(0, 0, 0, #allCommands * 24)

-- Expand/Collapse
local isExpanded = false
local function expandGUI()
    if isExpanded then return end
    isExpanded = true
    ContentFrame.Visible = true
    TweenService:Create(MainFrame, TweenInfo.new(0.3), {
        Size = UDim2.new(0, 260, 0, 420),
        Position = UDim2.new(1, -272, 1, -432)
    }):Play()
end

local function collapseGUI()
    if not isExpanded then return end
    isExpanded = false
    TweenService:Create(MainFrame, TweenInfo.new(0.22), {
        Size = UDim2.new(0, 260, 0, 42),
        Position = UDim2.new(1, -272, 1, -54)
    }):Play()
    task.delay(0.25, function()
        if not isExpanded then ContentFrame.Visible = false end
    end)
end

MainFrame.MouseEnter:Connect(expandGUI)
MainFrame.MouseLeave:Connect(collapseGUI)

-- ========================
-- COMMAND FUNCTIONS
-- ========================

local flying = false
local flyConn = nil
local noclipConn = nil
local ffPart = nil
local antivoidConn = nil
local spamThread = nil
local infJumpConn = nil
local spinConn = nil
local espParts = {}
local xrayOriginal = {}
local freecamActive = false
local reachConn = nil

local function resolvePlayer(name)
    if not name then return nil end
    name = name:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1, #name) == name then
            return p
        end
    end
    return nil
end

-- MOVEMENT
local function cmdFly(args)
    flying = true
    local spd = tonumber(args[2]) or 80
    if flyConn then flyConn:Disconnect() end
    humanoid.PlatformStand = true
    flyConn = RunService.RenderStepped:Connect(function()
        if not root then return end
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
        if dir.Magnitude > 0 then
            root.AssemblyLinearVelocity = dir.Unit * spd
        else
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end)
    showNotif("Fly ON - " .. spd)
end

local function cmdUnfly()
    flying = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    humanoid.PlatformStand = false
    showNotif("Fly OFF")
end

local function cmdFlyspeed(args)
    local spd = tonumber(args[2]) or 80
    if flying then
        if flyConn then flyConn:Disconnect(); flyConn = nil end
        cmdFly({nil, spd})
    end
    showNotif("Fly speed: " .. spd)
end

local function cmdNoclip()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end)
    showNotif("Noclip ON")
end

local function cmdUnnoclip()
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    showNotif("Noclip OFF")
end

local function cmdSpeed(args)
    local val = tonumber(args[2]) or 16
    humanoid.WalkSpeed = val
    showNotif("Speed: " .. val)
end

local function cmdJp(args)
    local val = tonumber(args[2]) or 50
    humanoid.JumpPower = val
    showNotif("Jump Power: " .. val)
end

local function cmdGravity(args)
    local val = tonumber(args[2]) or 196.2
    workspace.Gravity = val
    showNotif("Gravity: " .. val)
end

local function cmdSit()
    humanoid.Sit = true
    showNotif("Sit")
end

local function cmdJump()
    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    showNotif("Jump")
end

local function cmdInfjump()
    if infJumpConn then return end
    infJumpConn = UserInputService.JumpRequest:Connect(function()
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    showNotif("InfJump ON")
end

local function cmdUninfjump()
    if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
    showNotif("InfJump OFF")
end

local function cmdSpin(args)
    local spd = tonumber(args[2]) or 10
    if spinConn then spinConn:Disconnect() end
    spinConn = RunService.RenderStepped:Connect(function()
        if root then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spd), 0) end
    end)
    showNotif("Spin ON")
end

local function cmdUnspin()
    if spinConn then spinConn:Disconnect(); spinConn = nil end
    showNotif("Spin OFF")
end

local function cmdTrip()
    humanoid.PlatformStand = true
    task.delay(0.5, function() if humanoid then humanoid.PlatformStand = false end end)
    showNotif("Trip")
end

local function cmdNorotate()
    humanoid.AutoRotate = false
    showNotif("AutoRotate OFF")
end

local function cmdAutorotate()
    humanoid.AutoRotate = true
    showNotif("AutoRotate ON")
end

local function cmdAntivoid()
    if antivoidConn then return end
    antivoidConn = RunService.Heartbeat:Connect(function()
        if root and root.Position.Y < -50 then
            root.CFrame = CFrame.new(root.Position.X, 50, root.Position.Z)
        end
    end)
    showNotif("Antivoid ON")
end

local function cmdNoantivoid()
    if antivoidConn then antivoidConn:Disconnect(); antivoidConn = nil end
    showNotif("Antivoid OFF")
end

-- PLAYER
local function cmdGod()
    humanoid.MaxHealth = math.huge
    humanoid.Health = math.huge
    showNotif("God ON")
end

local function cmdUngod()
    humanoid.MaxHealth = 100
    humanoid.Health = 100
    showNotif("God OFF")
end

local function cmdInvisible()
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then part.Transparency = 1 end
    end
    showNotif("Invisible ON")
end

local function cmdVisible()
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then part.Transparency = 0 end
    end
    showNotif("Visible ON")
end

local function cmdFF()
    if ffPart then ffPart:Destroy() end
    ffPart = Instance.new("ForceField")
    ffPart.Parent = character
    showNotif("ForceField ON")
end

local function cmdUnff()
    if ffPart then ffPart:Destroy(); ffPart = nil end
    showNotif("ForceField OFF")
end

local function cmdKill()
    humanoid.Health = 0
    showNotif("Killed")
end

local function cmdRespawn()
    humanoid.Health = 0
    showNotif("Respawning")
end

local function cmdRefresh()
    local pos = root and root.Position
    humanoid.Health = 0
    if pos then
        player.CharacterAdded:Wait()
        task.wait()
        if root then root.CFrame = CFrame.new(pos) end
    end
    showNotif("Refreshed")
end

local function cmdReset()
    humanoid.Health = 0
    showNotif("Reset")
end

local function cmdRejoin()
    showNotif("Rejoining...")
    task.delay(1, function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end)
end

-- APPEARANCE
local function cmdBtools()
    for _, bt in ipairs({Enum.BinType.Clone, Enum.BinType.Hammer, Enum.BinType.Grab}) do
        local bin = Instance.new("HopperBin")
        bin.BinType = bt
        bin.Parent = player.Backpack
    end
    showNotif("BTools added")
end

local function cmdNohats()
    for _, child in pairs(character:GetChildren()) do
        if child:IsA("Accessory") then child:Destroy() end
    end
    showNotif("Hats removed")
end

local function cmdDrophats()
    for _, child in pairs(character:GetChildren()) do
        if child:IsA("Accessory") then child.Parent = workspace end
    end
    showNotif("Hats dropped")
end

local function cmdNoarms()
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") and (part.Name:find("Arm") or part.Name:find("Hand")) then
            part:Destroy()
        end
    end
    showNotif("Arms removed")
end

local function cmdNolegs()
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") and (part.Name:find("Leg") or part.Name:find("Foot")) then
            part:Destroy()
        end
    end
    showNotif("Legs removed")
end

local function cmdNolimbs()
    cmdNoarms()
    cmdNolegs()
    showNotif("Limbs removed")
end

local function cmdNoface()
    local head = character:FindFirstChild("Head")
    if head then
        for _, d in pairs(head:GetChildren()) do
            if d:IsA("Decal") then d:Destroy() end
        end
    end
    showNotif("Face removed")
end

local function cmdBlockhead()
    local head = character:FindFirstChild("Head")
    if head then
        local mesh = head:FindFirstChild("HeadMesh")
        if mesh then mesh:Destroy() end
    end
    showNotif("Blockhead")
end

-- WORLD
local function cmdDay()
    Lighting.TimeOfDay = "14:00:00"
    showNotif("Day")
end

local function cmdNight()
    Lighting.TimeOfDay = "00:00:00"
    showNotif("Night")
end

local function cmdFullbright()
    Lighting.Brightness = 2
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(255,255,255)
    showNotif("Fullbright ON")
end

local function cmdNofog()
    Lighting.FogEnd = 999999
    showNotif("Fog removed")
end

local function cmdFov(args)
    local val = tonumber(args[2]) or 70
    workspace.CurrentCamera.FieldOfView = val
    showNotif("FOV: " .. val)
end

-- TELEPORT
local function cmdGoto(args)
    local target = resolvePlayer(args[2])
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        root.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(3,0,0)
        showNotif("Goto: " .. target.Name)
    else
        showNotif("Player not found")
    end
end

local function cmdBring(args)
    local target = resolvePlayer(args[2])
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        target.Character.HumanoidRootPart.CFrame = root.CFrame + Vector3.new(3,0,0)
        showNotif("Bring: " .. target.Name)
    else
        showNotif("Player not found")
    end
end

local function cmdTppos(args)
    local x = tonumber(args[2]) or 0
    local y = tonumber(args[3]) or 0
    local z = tonumber(args[4]) or 0
    root.CFrame = CFrame.new(x, y, z)
    showNotif("TP to " .. x .. "," .. y .. "," .. z)
end

-- CHAT
local function cmdChat(args)
    table.remove(args, 1)
    local msg = table.concat(args, " ")
    local chat = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    if chat then
        local say = chat:FindFirstChild("SayMessageRequest")
        if say then say:FireServer(msg, "All") end
    end
    showNotif("Said: " .. msg)
end

local function cmdSpam(args)
    table.remove(args, 1)
    local msg = table.concat(args, " ")
    if spamThread then task.cancel(spamThread) end
    spamThread = task.spawn(function()
        while true do
            local chat = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
            if chat then
                local say = chat:FindFirstChild("SayMessageRequest")
                if say then say:FireServer(msg, "All") end
            end
            task.wait(0.3)
        end
    end)
    showNotif("Spam started")
end

local function cmdUnspam()
    if spamThread then task.cancel(spamThread); spamThread = nil end
    showNotif("Spam stopped")
end

-- FREECAM
local function cmdFreecam()
    if freecamActive then return end
    freecamActive = true
    local cam = workspace.CurrentCamera
    cam.CameraType = Enum.CameraType.Scriptable
    local speed = 50
    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        if not freecamActive then conn:Disconnect(); return end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
        if move.Magnitude > 0 then
            cam.CFrame = cam.CFrame + (move.Unit * speed * dt)
        end
    end)
    showNotif("Freecam ON")
end

local function cmdUnfreecam()
    freecamActive = false
    workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    showNotif("Freecam OFF")
end

-- ESP
local function cmdEsp()
    for _, e in pairs(espParts) do e:Destroy() end
    espParts = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local box = Instance.new("SelectionBox")
            box.Adornee = p.Character
            box.Color3 = Color3.fromRGB(0,255,0)
            box.LineThickness = 0.1
            box.SurfaceTransparency = 0.7
            box.Parent = workspace
            table.insert(espParts, box)
        end
    end
    showNotif("ESP ON")
end

local function cmdNoesp()
    for _, e in pairs(espParts) do e:Destroy() end
    espParts = {}
    showNotif("ESP OFF")
end

-- XRAY
local function cmdXray()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and not obj:IsDescendantOf(character) then
            if xrayOriginal[obj] == nil then
                xrayOriginal[obj] = obj.Transparency
            end
            obj.Transparency = 0.5
        end
    end
    showNotif("XRAY ON")
end

local function cmdNoxray()
    for obj, trans in pairs(xrayOriginal) do
        if obj and obj.Parent then obj.Transparency = trans end
    end
    xrayOriginal = {}
    showNotif("XRAY OFF")
end

-- ANIMATION
local function cmdAnimate(args)
    local id = args[2]
    if not id then showNotif("Need animation ID"); return end
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. id
    local track = humanoid:LoadAnimation(anim)
    track:Play()
    showNotif("Playing anim: " .. id)
end

local function cmdNoanim()
    for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
        track:Stop()
    end
    showNotif("Animations stopped")
end

local function cmdReanim()
    local animate = character:FindFirstChild("Animate")
    if animate then
        animate.Disabled = true
        animate.Disabled = false
    end
    showNotif("Animations reset")
end

-- REACH
local function cmdReach(args)
    local range = tonumber(args[2]) or 10
    if reachConn then reachConn:Disconnect() end
    reachConn = RunService.Stepped:Connect(function()
        local tool = character:FindFirstChildOfClass("Tool")
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle then handle.Size = Vector3.new(range, range, range) end
        end
    end)
    showNotif("Reach: " .. range)
end

local function cmdNoreach()
    if reachConn then reachConn:Disconnect(); reachConn = nil end
    showNotif("Reach OFF")
end

-- UTILITY
local function cmdServerinfo()
    showNotif(string.format("Players: %d/%d", #Players:GetPlayers(), Players.MaxPlayers))
end

local function cmdHideiy()
    ScreenGui.Enabled = false
    showNotif("Hidden - Press RCtrl")
end

-- COMMAND MAP
local Commands = {
    fly = cmdFly, unfly = cmdUnfly, flyspeed = cmdFlyspeed,
    noclip = cmdNoclip, unnoclip = cmdUnnoclip,
    speed = cmdSpeed, jp = cmdJp, gravity = cmdGravity,
    sit = cmdSit, jump = cmdJump, infjump = cmdInfjump, uninfjump = cmdUninfjump,
    spin = cmdSpin, unspin = cmdUnspin, trip = cmdTrip,
    norotate = cmdNorotate, autorotate = cmdAutorotate,
    antivoid = cmdAntivoid, noantivoid = cmdNoantivoid,
    god = cmdGod, ungod = cmdUngod,
    invisible = cmdInvisible, visible = cmdVisible,
    ff = cmdFF, unff = cmdUnff,
    kill = cmdKill, respawn = cmdRespawn, refresh = cmdRefresh,
    reset = cmdReset, rejoin = cmdRejoin,
    btools = cmdBtools, nohats = cmdNohats, drophats = cmdDrophats,
    noarms = cmdNoarms, nolegs = cmdNolegs, nolimbs = cmdNolimbs,
    noface = cmdNoface, blockhead = cmdBlockhead,
    day = cmdDay, night = cmdNight, fullbright = cmdFullbright,
    nofog = cmdNofog, fov = cmdFov,
    goto = cmdGoto, bring = cmdBring, tppos = cmdTppos,
    chat = cmdChat, spam = cmdSpam, unspam = cmdUnspam,
    freecam = cmdFreecam, unfreecam = cmdUnfreecam,
    esp = cmdEsp, noesp = cmdNoesp,
    xray = cmdXray, noxray = cmdNoxray,
    animate = cmdAnimate, noanim = cmdNoanim, reanim = cmdReanim,
    reach = cmdReach, noreach = cmdNoreach,
    serverinfo = cmdServerinfo, hideiy = cmdHideiy,
}

-- COMMAND EXECUTION
local cmdHistory = {}
local historyIndex = 0

CmdBox.FocusLost:Connect(function(enter)
    if enter and CmdBox.Text ~= "" then
        local input = CmdBox.Text
        local args = {}
        for word in input:gmatch("%S+") do
            table.insert(args, word)
        end
        
        if #args > 0 then
            local cmdName = args[1]:lower()
            table.insert(cmdHistory, 1, input)
            if #cmdHistory > 20 then table.remove(cmdHistory) end
            historyIndex = 0
            
            if Commands[cmdName] then
                pcall(function() Commands[cmdName](args) end)
            else
                showNotif("Unknown: " .. cmdName)
            end
        end
        CmdBox.Text = ""
        SuggestionFrame.Visible = false
    end
end)

-- History navigation
CmdBox.Focused:Connect(function()
    historyIndex = 0
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    
    if input.KeyCode == Enum.KeyCode.RightControl then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
    
    if CmdBox:IsFocused() then
        if input.KeyCode == Enum.KeyCode.Up then
            historyIndex = math.min(historyIndex + 1, #cmdHistory)
            if cmdHistory[historyIndex] then
                CmdBox.Text = cmdHistory[historyIndex]
                CmdBox.CursorPosition = #CmdBox.Text + 1
            end
        elseif input.KeyCode == Enum.KeyCode.Down then
            historyIndex = math.max(historyIndex - 1, 0)
            CmdBox.Text = cmdHistory[historyIndex] or ""
            CmdBox.CursorPosition = #CmdBox.Text + 1
        end
    end
end)

showNotif("Ready! Type a command - suggestions appear as you type")
print("Lightning Yield LOADED - Autocomplete working!")