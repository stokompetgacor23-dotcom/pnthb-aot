repeat task.wait() until game:IsLoaded()

-- =======================================================
-- PINATHUB | SYMBIOTE
-- =======================================================

-- ============================================
-- SERVICES
-- ============================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- ============================================
-- EXECUTOR COMPATIBILITY
-- ============================================
local function noop() end
local get_hui = gethui or (syn and syn.gethui) or noop
local set_clipboard = setclipboard or (syn and syn.setclipboard) or noop
local get_connections = getconnections or (syn and syn.getconnections) or noop

-- ============================================
-- PLAYER VARIABLES
-- ============================================
local player = LocalPlayer
local UIS = UserInputService

-- ============================================
-- LOGO LAUNCHER PINATHUB
-- ============================================
local logoGui = Instance.new("ScreenGui")
logoGui.Name = "PinatHubLogo"
logoGui.ResetOnSpawn = false
logoGui.Parent = player:WaitForChild("PlayerGui", 5)

local logoButton = Instance.new("ImageButton")
logoButton.Name = "LogoButton"
logoButton.Size = UDim2.new(0, 50, 0, 50)
logoButton.Position = UDim2.new(0.5, -25, 0.5, -25)
logoButton.BackgroundTransparency = 1
logoButton.Image = "rbxassetid://118264723961739"
logoButton.ImageColor3 = Color3.fromRGB(180, 0, 255)
logoButton.ScaleType = Enum.ScaleType.Fit
logoButton.Parent = logoGui

local uiCornerLogo = Instance.new("UICorner")
uiCornerLogo.CornerRadius = UDim.new(1, 0)
uiCornerLogo.Parent = logoButton

local hoverTween = TweenService:Create(logoButton, TweenInfo.new(0.2), {Size = UDim2.new(0, 60, 0, 60)})
local unhoverTween = TweenService:Create(logoButton, TweenInfo.new(0.2), {Size = UDim2.new(0, 50, 0, 50)})

logoButton.MouseEnter:Connect(function() hoverTween:Play() end)
logoButton.MouseLeave:Connect(function() unhoverTween:Play() end)

local dragging = false
local dragStart = nil
local startPos = nil

logoButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = logoButton.Position
    end
end)

logoButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        dragStart = nil
        startPos = nil
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and dragStart and startPos then
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            logoButton.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
        end
    end
end)

-- ============================================
-- LOAD WINDUI
-- ============================================
local WindUI = loadstring(game:HttpGet('https://github.com/Footagesus/WindUI/releases/latest/download/main.lua'))()

local window = WindUI:CreateWindow({
    Title = "PinatHub",
    Author = "@viunze on tiktok",
    Folder = "pinathub",
    Size = UDim2.fromOffset(600, 550),
    Transparent = false,
    Theme = "Dark",
    IsOpenButtonEnabled = false,
    User = {Enabled = true, Anonymous = true},
    SideBarWidth = 150,
})

local guiVisible = true
logoButton.MouseButton1Click:Connect(function()
    guiVisible = not guiVisible
    if window then
        pcall(function()
            if guiVisible then
                window:Open()
            else
                window:Minimize()
            end
        end)
    end
end)

-- Create Tabs
local tabs = {
    player = window:Tab({Title = "Player", Icon = "user"}),
    autofarm = window:Tab({Title = "Auto Farm", Icon = "sword"}),
    various = window:Tab({Title = "Various", Icon = "settings"}),
    settings = window:Tab({Title = "Settings", Icon = "cog"}),
    community = window:Tab({Title = "Community", Icon = "users"}),
}

-- ============================================
-- STATE VARIABLES
-- ============================================
-- Player Settings
local NoClipEnabled = false
local WalkSpeedEnabled = false
local WalkSpeedAmount = 1
local LaggyRunEnabled = false
local LaggyRunDistance = 1
local LaggyRunDelay = 1
local CtrlClickTPEnabled = false
local InfiniteJumpEnabled = false
local ChangeCursorEnabled = false
local AutoExecuteEnabled = false
local AutoRetryEnabled = false

-- Auto Farm Settings
local AutoFarmEnabled = false
local AutoReloadEnabled = false
local AutoRefillEnabled = false
local ExpandNapeHitboxEnabled = false
local NapeHitboxSize = 20
local VisualizeHitboxEnabled = false
local TitanESPEnabled = false

-- Internal Variables
local NoClipConnection = nil
local WalkSpeedConnection = nil
local LaggyRunConnection = nil
local LaggyRunAccum = 0
local CtrlClickTPConnection = nil
local InfiniteJumpConnection = nil
local CursorConnection = nil
local OriginalCursorVisible = nil
local AutoRetryConnection = nil

-- Auto Farm Variables
local CurrentTarget = nil
local TweenSpeed = 300
local IsRefilling = false
local SetsWentEmptyAt = nil
local OriginalNapeSizes = {}
local HitboxVisuals = {}
local TitanESPObjects = {}
local FarmAboveOffset = 2

-- ============================================
-- UTILITY FUNCTIONS
-- ============================================
local function SendClick()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end)
    pcall(function()
        UIS:SendMouseButtonEvent(0, 0, Enum.UserInputType.MouseButton1, true)
        task.wait(0.05)
        UIS:SendMouseButtonEvent(0, 0, Enum.UserInputType.MouseButton1, false)
    end)
end

local function SendReload()
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
    end)
    pcall(function()
        UIS:SendKeyEvent(Enum.KeyCode.R, true)
        task.wait(0.05)
        UIS:SendKeyEvent(Enum.KeyCode.R, false)
    end)
end

local function SendKeyR()
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
    end)
end

local function GetSetsX()
    local ok, result = pcall(function()
        local gui = player.PlayerGui
        local label = gui.Interface.HUD.Main.Top["7"].Blades.Sets
        local text = label.Text
        local x = text:match("^(%d+)%s*/")
        if x then return tonumber(x) end
        return nil
    end)
    if ok then return result end
    return nil
end

local function GetBladesBroken()
    local ok, result = pcall(function()
        local charsFolder = Workspace:FindFirstChild("Characters")
        if not charsFolder then return false end
        local playerFolder = charsFolder:FindFirstChild(player.Name)
        if not playerFolder then return false end
        local rigName = "Rig_" .. player.Name
        local rig = playerFolder:FindFirstChild(rigName)
        if not rig then return false end
        local blades = {}
        for _, desc in ipairs(rig:GetDescendants()) do
            if desc:IsA("MeshPart") and desc.Name:sub(1, 5) == "Blade" then
                table.insert(blades, desc)
            end
        end
        if #blades == 0 then return true end
        for _, blade in ipairs(blades) do
            local val = blade:GetAttribute("Broken")
            if not val then return false end
        end
        return true
    end)
    if ok then return result end
    return false
end

local function SetsEmpty()
    local x = GetSetsX()
    return x ~= nil and x == 0
end

local function NeedsRefill()
    if not SetsEmpty() then
        SetsWentEmptyAt = nil
        return false
    end
    if SetsWentEmptyAt == nil then
        SetsWentEmptyAt = os.clock()
        return false
    end
    if os.clock() - SetsWentEmptyAt < 2 then
        return false
    end
    return GetBladesBroken()
end

local function GetRefillParts()
    local parts = {}
    pcall(function()
        local hq = Workspace.Unclimbable.Props.HQ
        for _, desc in ipairs(hq:GetDescendants()) do
            if desc:IsA("BasePart") and desc.Name == "Refill" then
                table.insert(parts, desc)
            end
        end
    end)
    return parts
end

local function DoRefill()
    local parts = GetRefillParts()
    if #parts == 0 then return end
    local chosen = parts[math.random(1, #parts)]
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = CFrame.new(chosen.Position + Vector3.new(0, 10, 0))
    task.wait(1.5)
    SendKeyR()
end

local function RefillUntilFull()
    if IsRefilling then return end
    IsRefilling = true
    SetsWentEmptyAt = nil
    while AutoRefillEnabled do
        if not SetsEmpty() then break end
        if not GetBladesBroken() then break end
        DoRefill()
        task.wait(5)
        if not SetsEmpty() then break end
        if not GetBladesBroken() then break end
    end
    SetsWentEmptyAt = nil
    IsRefilling = false
end

-- ============================================
-- NOCLIP FUNCTIONS
-- ============================================
local function EnableNoClip()
    if NoClipConnection then return end
    NoClipConnection = RunService.Stepped:Connect(function()
        local char = player.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

local function DisableNoClip()
    if NoClipConnection then
        NoClipConnection:Disconnect()
        NoClipConnection = nil
    end
    local char = player.Character
    if char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- ============================================
-- WALK SPEED FUNCTIONS
-- ============================================
local function EnableWalkSpeed()
    if WalkSpeedConnection then
        WalkSpeedConnection:Disconnect()
    end
    WalkSpeedConnection = RunService.Heartbeat:Connect(function()
        if not WalkSpeedEnabled then return end
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local moveDir = hum.MoveDirection
        if moveDir.Magnitude < 0.1 then return end
        local currentCF = hrp.CFrame
        local lookVec = currentCF.LookVector
        local rightVec = currentCF.RightVector
        local upVec = currentCF.UpVector
        local newPos = currentCF.Position + moveDir.Unit * WalkSpeedAmount
        hrp.CFrame = CFrame.fromMatrix(newPos, rightVec, upVec, -lookVec)
    end)
end

local function DisableWalkSpeed()
    if WalkSpeedConnection then
        WalkSpeedConnection:Disconnect()
        WalkSpeedConnection = nil
    end
end

-- ============================================
-- LAGGY RUN FUNCTIONS
-- ============================================
local function EnableLaggyRun()
    if LaggyRunConnection then
        LaggyRunConnection:Disconnect()
    end
    LaggyRunAccum = 0
    LaggyRunConnection = RunService.Heartbeat:Connect(function(dt)
        if not LaggyRunEnabled then return end
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local moveDir = hum.MoveDirection
        if moveDir.Magnitude < 0.1 then
            LaggyRunAccum = 0
            return
        end
        LaggyRunAccum = LaggyRunAccum + dt
        local delayThreshold = LaggyRunDelay * 0.1
        if LaggyRunAccum < delayThreshold then return end
        LaggyRunAccum = 0
        local currentCF = hrp.CFrame
        local rightVec = currentCF.RightVector
        local upVec = currentCF.UpVector
        local newPos = currentCF.Position + moveDir.Unit * LaggyRunDistance
        hrp.CFrame = CFrame.fromMatrix(newPos, rightVec, upVec, -currentCF.LookVector)
    end)
end

local function DisableLaggyRun()
    if LaggyRunConnection then
        LaggyRunConnection:Disconnect()
        LaggyRunConnection = nil
    end
    LaggyRunAccum = 0
end

-- ============================================
-- CTRL+CLICK TP FUNCTIONS
-- ============================================
local function EnableCtrlClickTP()
    if CtrlClickTPConnection then return end
    CtrlClickTPConnection = UIS.InputBegan:Connect(function(input, gameProcessed)
        if not CtrlClickTPEnabled then return end
        if gameProcessed then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if not (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then return end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local cam = workspace.CurrentCamera
        local mousePos = UIS:GetMouseLocation()
        local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        raycastParams.FilterDescendantsInstances = {char}
        local result = workspace:Raycast(ray.Origin, ray.Direction * 5000, raycastParams)
        if result then
            local hitPos = result.Position
            hrp.CFrame = CFrame.new(hitPos + Vector3.new(0, 3, 0)) * (hrp.CFrame - hrp.CFrame.Position)
        end
    end)
end

local function DisableCtrlClickTP()
    if CtrlClickTPConnection then
        CtrlClickTPConnection:Disconnect()
        CtrlClickTPConnection = nil
    end
end

-- ============================================
-- INFINITE JUMP
-- ============================================
local function setupInfiniteJump()
    if InfiniteJumpConnection then
        InfiniteJumpConnection:Disconnect()
    end
    InfiniteJumpConnection = UIS.JumpRequest:Connect(function()
        if InfiniteJumpEnabled then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end
    end)
end

-- ============================================
-- CHANGE CURSOR FUNCTIONS
-- ============================================
local function EnableChangeCursor()
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local interface = playerGui:FindFirstChild("Interface")
    if not interface then return end
    local cursor = interface:FindFirstChild("Cursor")
    if not cursor then return end
    if OriginalCursorVisible == nil then
        OriginalCursorVisible = cursor.Visible
    end
    cursor.Visible = false
    UIS.MouseIconEnabled = true
    if CursorConnection then
        CursorConnection:Disconnect()
    end
    CursorConnection = RunService.Heartbeat:Connect(function()
        if not ChangeCursorEnabled then return end
        local pg = player:FindFirstChild("PlayerGui")
        if not pg then return end
        local iface = pg:FindFirstChild("Interface")
        if not iface then return end
        local cur = iface:FindFirstChild("Cursor")
        if cur then cur.Visible = false end
    end)
end

local function DisableChangeCursor()
    if CursorConnection then
        CursorConnection:Disconnect()
        CursorConnection = nil
    end
    local playerGui = player:FindFirstChild("PlayerGui")
    if not playerGui then return end
    local interface = playerGui:FindFirstChild("Interface")
    if not interface then return end
    local cursor = interface:FindFirstChild("Cursor")
    if cursor then
        cursor.Visible = OriginalCursorVisible ~= nil and OriginalCursorVisible or true
    end
    OriginalCursorVisible = nil
end

-- ============================================
-- AUTO RETRY FUNCTIONS
-- ============================================
local function TryClickRetry()
    if not AutoRetryEnabled then return end

    local retryBtn = nil
    pcall(function()
        retryBtn = player.PlayerGui.Interface.Rewards.Main.Info.Main.Buttons.Retry
    end)
    if not retryBtn then return end

    local function DidClickWork()
        task.wait(0.5)
        local ok, vis = pcall(function()
            return player.PlayerGui.Interface.Rewards.Visible
        end)
        if ok and not vis then return true end
        return false
    end

    local function GetScreenPosition(btn)
        local btnPos = btn.AbsolutePosition
        local btnSize = btn.AbsoluteSize
        local centerX = math.floor(btnPos.X + btnSize.X / 2)
        local centerY = math.floor(btnPos.Y + btnSize.Y / 2)
        local guiInset = Vector2.new(0, 0)
        pcall(function()
            guiInset = game:GetService("GuiService"):GetGuiInset()
        end)
        centerY = centerY + math.floor(guiInset.Y)
        return centerX, centerY
    end

    local methods = {
        function()
            if not firesignal then return false end
            pcall(function() firesignal(retryBtn.MouseButton1Click) end)
            return DidClickWork()
        end,
        function()
            if not get_connections then return false end
            local ok, conns = pcall(function()
                return get_connections(retryBtn.MouseButton1Click)
            end)
            if not ok or not conns or #conns == 0 then return false end
            for _, conn in ipairs(conns) do
                pcall(function()
                    local fn = conn.Function or conn.Callback
                    if type(fn) == "function" then fn() end
                end)
            end
            return DidClickWork()
        end,
        function()
            if not firebutton then return false end
            pcall(function() firebutton(retryBtn) end)
            return DidClickWork()
        end,
        function()
            pcall(function() retryBtn:Activate() end)
            return DidClickWork()
        end,
        function()
            pcall(function() retryBtn:SimulateClick() end)
            return DidClickWork()
        end,
        function()
            local ok, vim = pcall(function()
                return game:GetService("VirtualInputManager")
            end)
            if not ok or not vim then return false end
            local centerX, centerY = GetScreenPosition(retryBtn)
            local viewportSize = workspace.CurrentCamera.ViewportSize
            if centerX <= 0 or centerY <= 0 or centerX >= viewportSize.X or centerY >= viewportSize.Y then
                return false
            end
            pcall(function() vim:SendMouseMoveEvent(centerX, centerY, game) end)
            task.wait(0.05)
            pcall(function()
                vim:SendMouseButtonEvent(centerX, centerY, 0, true, game, 0)
            end)
            task.wait(0.1)
            pcall(function()
                vim:SendMouseButtonEvent(centerX, centerY, 0, false, game, 0)
            end)
            return DidClickWork()
        end,
    }

    for _, method in ipairs(methods) do
        local visOk, visVal = pcall(function()
            return player.PlayerGui.Interface.Rewards.Visible
        end)
        if visOk and not visVal then break end
        local success = false
        pcall(function() success = method() end)
        if success then break end
        task.wait(0.2)
    end
end

local function EnableAutoRetry()
    if AutoRetryConnection then return end

    task.spawn(function()
        local rewards = nil
        pcall(function()
            rewards = player:WaitForChild("PlayerGui", 60)
                :WaitForChild("Interface", 60)
                :WaitForChild("Rewards", 60)
        end)
        if not rewards then return end

        if rewards.Visible then
            task.wait(2)
            TryClickRetry()
        end

        AutoRetryConnection = rewards:GetPropertyChangedSignal("Visible"):Connect(function()
            if not AutoRetryEnabled then return end
            if not rewards.Visible then return end
            task.wait(2)
            TryClickRetry()
        end)

        task.spawn(function()
            local lastVisible = rewards.Visible
            while AutoRetryEnabled do
                task.wait(1)
                if not AutoRetryEnabled then break end
                local ok, currentVisible = pcall(function() return rewards.Visible end)
                if not ok then break end
                if currentVisible and not lastVisible then
                    task.wait(2)
                    TryClickRetry()
                end
                lastVisible = currentVisible
            end
        end)

        task.spawn(function()
            while AutoRetryEnabled do
                task.wait(3)
                if not AutoRetryEnabled then break end
                local titansFolder = workspace:FindFirstChild("Titans")
                if titansFolder then
                    local hasModel = false
                    for _, c in ipairs(titansFolder:GetChildren()) do
                        if c:IsA("Model") then
                            hasModel = true
                            break
                        end
                    end
                    if not hasModel then
                        task.wait(3)
                        if not AutoRetryEnabled then break end
                        TryClickRetry()
                    end
                end
            end
        end)
    end)
end

local function DisableAutoRetry()
    if AutoRetryConnection then
        AutoRetryConnection:Disconnect()
        AutoRetryConnection = nil
    end
end

-- ============================================
-- AUTO FARM FUNCTIONS
-- ============================================
local function GetTitansFolder()
    return workspace:FindFirstChild("Titans")
end

local function GetAllTitans()
    local titans = {}
    local folder = GetTitansFolder()
    if not folder then return titans end
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") then table.insert(titans, model) end
    end
    return titans
end

local function GetNapePart(titan)
    local hitboxes = titan:FindFirstChild("Hitboxes")
    if not hitboxes then return nil end
    local hit = hitboxes:FindFirstChild("Hit")
    if not hit then return nil end
    return hit:FindFirstChild("Nape")
end

local function IsTitanDead(titan)
    if not titan or not titan.Parent then return true end
    local hrp = titan:FindFirstChild("HumanoidRootPart")
    if not hrp then return true end
    return hrp.Anchored == true
end

local function IsTitanValid(titan)
    if not titan or not titan.Parent then return false end
    local folder = GetTitansFolder()
    if not folder then return false end
    if titan.Parent ~= folder then return false end
    return not IsTitanDead(titan)
end

local function ApplyNapeHitbox(overrideSize)
    local size = overrideSize or NapeHitboxSize
    local titans = GetAllTitans()
    for _, titan in ipairs(titans) do
        local nape = GetNapePart(titan)
        if nape and nape:IsA("BasePart") then
            if not OriginalNapeSizes[titan] then
                OriginalNapeSizes[titan] = nape.Size
            end
            nape.Size = Vector3.new(size, size, size)
        end
    end
end

local function RestoreNapeHitbox()
    local titans = GetAllTitans()
    for _, titan in ipairs(titans) do
        local nape = GetNapePart(titan)
        if nape and nape:IsA("BasePart") then
            if OriginalNapeSizes[titan] then
                nape.Size = OriginalNapeSizes[titan]
                OriginalNapeSizes[titan] = nil
            end
        end
    end
    for titan in pairs(OriginalNapeSizes) do
        if not titan.Parent then OriginalNapeSizes[titan] = nil end
    end
end

local function GetNapeTopPosition(nape)
    local halfExtent = math.max(nape.Size.X, nape.Size.Y, nape.Size.Z) / 2
    local napeUp = nape.CFrame.UpVector
    local napeRight = nape.CFrame.RightVector
    local napeLook = nape.CFrame.LookVector
    local topCenter = nape.Position + napeUp * halfExtent
    local corner1 = topCenter + napeRight * halfExtent + napeLook * halfExtent
    local corner2 = topCenter + napeRight * halfExtent - napeLook * halfExtent
    local corner3 = topCenter - napeRight * halfExtent + napeLook * halfExtent
    local corner4 = topCenter - napeRight * halfExtent - napeLook * halfExtent
    local highest = corner1
    if corner2.Y > highest.Y then highest = corner2 end
    if corner3.Y > highest.Y then highest = corner3 end
    if corner4.Y > highest.Y then highest = corner4 end
    return highest
end

local function CreateOrUpdateVisuals()
    if not VisualizeHitboxEnabled then return end
    local titans = GetAllTitans()
    local activeTitans = {}
    for _, titan in ipairs(titans) do
        activeTitans[titan] = true
        local nape = GetNapePart(titan)
        if nape and nape:IsA("BasePart") then
            if not HitboxVisuals[titan] then
                local sel = Instance.new("SelectionBox")
                sel.Color3 = Color3.fromRGB(255, 50, 50)
                sel.LineThickness = 0.08
                sel.SurfaceTransparency = 1
                sel.Adornee = nape
                sel.Parent = workspace.CurrentCamera
                HitboxVisuals[titan] = sel
            end
        end
    end
    for titan, sel in pairs(HitboxVisuals) do
        if not activeTitans[titan] then
            if sel and sel.Parent then sel:Destroy() end
            HitboxVisuals[titan] = nil
        end
    end
end

local function RemoveAllVisuals()
    for titan, sel in pairs(HitboxVisuals) do
        if sel and sel.Parent then sel:Destroy() end
    end
    HitboxVisuals = {}
end

local function GetFarmCFrame(titan)
    local nape = GetNapePart(titan)
    if not nape then
        local hrp = titan:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local topPos = hrp.Position + Vector3.new(0, 3, 0)
        return CFrame.new(topPos + Vector3.new(0, FarmAboveOffset, 0), topPos)
    end
    local topCorner = GetNapeTopPosition(nape)
    local targetPos = topCorner + Vector3.new(0, FarmAboveOffset, 0)
    return CFrame.new(targetPos, topCorner)
end

local function GetTitanHeight(model)
    local minY = math.huge
    local maxY = -math.huge
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            local top = part.Position.Y + part.Size.Y / 2
            local bot = part.Position.Y - part.Size.Y / 2
            if top > maxY then maxY = top end
            if bot < minY then minY = bot end
        end
    end
    if maxY == -math.huge then return 0 end
    return maxY - minY
end

local function FindBestTitan()
    local folder = GetTitansFolder()
    if not folder then return nil end
    local best = nil
    local bestHeight = -math.huge
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") and IsTitanValid(model) then
            local height = GetTitanHeight(model)
            if height > bestHeight then
                bestHeight = height
                best = model
            end
        end
    end
    return best
end

local function FarmLoop()
    local heartbeatConn
    heartbeatConn = RunService.Heartbeat:Connect(function()
        if not AutoFarmEnabled then
            heartbeatConn:Disconnect()
            local char = player.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if hum then hum.PlatformStand = false end
            return
        end
        if IsRefilling then return end
        local char = player.Character
        if not char then return end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        hum.PlatformStand = true
        if CurrentTarget and IsTitanValid(CurrentTarget) then
            local farmCF = GetFarmCFrame(CurrentTarget)
            if farmCF then
                local dist = (hrp.Position - farmCF.Position).Magnitude
                if dist < 0.5 then
                    hrp.CFrame = farmCF
                else
                    local alpha = math.clamp((TweenSpeed / 16) * 0.15, 0.05, 1)
                    hrp.CFrame = hrp.CFrame:Lerp(farmCF, alpha)
                end
            end
        end
    end)

    task.spawn(function()
        while AutoFarmEnabled do
            if AutoRefillEnabled and not IsRefilling then
                if NeedsRefill() then
                    task.spawn(RefillUntilFull)
                    while IsRefilling do task.wait(0.2) end
                end
            end
            if IsRefilling then task.wait(0.2); continue end

            if not CurrentTarget or not IsTitanValid(CurrentTarget) then
                CurrentTarget = FindBestTitan()
            end
            if not CurrentTarget or not IsTitanValid(CurrentTarget) then
                task.wait(0.3)
                continue
            end

            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local farmCF = GetFarmCFrame(CurrentTarget)
                if farmCF then hrp.CFrame = farmCF end
            end

            local nape = GetNapePart(CurrentTarget)
            if nape then SendClick() end

            local hitCount = 1

            while AutoFarmEnabled do
                task.wait(0.2)

                if AutoRefillEnabled and not IsRefilling then
                    if NeedsRefill() then
                        task.spawn(RefillUntilFull)
                        while IsRefilling do task.wait(0.2) end
                    end
                end
                if IsRefilling then continue end

                if not IsTitanValid(CurrentTarget) then
                    CurrentTarget = nil
                    hitCount = 0
                    break
                end

                local c = player.Character
                local h = c and c:FindFirstChild("HumanoidRootPart")
                if h then
                    local farmCF = GetFarmCFrame(CurrentTarget)
                    if farmCF then h.CFrame = farmCF end
                end

                local napeNow = GetNapePart(CurrentTarget)
                if napeNow then
                    SendClick()
                    hitCount = hitCount + 1

                    if hitCount % 2 == 0 then
                        local headPart = nil
                        pcall(function()
                            for _, desc in ipairs(CurrentTarget:GetDescendants()) do
                                if desc:IsA("MeshPart") and desc.Name == "Head" then
                                    headPart = desc
                                    break
                                end
                            end
                        end)
                        if headPart then
                            pcall(function() headPart.Anchored = true end)
                            task.delay(0.2, function()
                                pcall(function()
                                    if headPart and headPart.Parent then
                                        headPart.Anchored = false
                                    end                                end)
                            end)
                        end
                    end
                end
            end
        end
    end)

    while AutoFarmEnabled do task.wait(0.05) end
    if heartbeatConn then heartbeatConn:Disconnect() end
    local char = player.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if hum then hum.PlatformStand = false end
    CurrentTarget = nil
end

-- Auto Reload Loop
task.spawn(function()
    while true do
        task.wait(0.3)
        if not AutoReloadEnabled then continue end
        local char = player.Character
        if not char then continue end
        local charsFolder = workspace:FindFirstChild("Characters")
        if not charsFolder then continue end
        local playerFolder = charsFolder:FindFirstChild(player.Name)
        if not playerFolder then continue end
        local rigName = "Rig_" .. player.Name
        local rig = playerFolder:FindFirstChild(rigName)
        if not rig then continue end
        local blades = {}
        for _, desc in ipairs(rig:GetDescendants()) do
            if desc:IsA("MeshPart") and desc.Name:sub(1, 5) == "Blade" then
                table.insert(blades, desc)
            end
        end
        if #blades == 0 then continue end
        local allBroken = true
        for _, blade in ipairs(blades) do
            local ok, val = pcall(function() return blade:GetAttribute("Broken") end)
            if not ok or not val then allBroken = false; break end
        end
        if allBroken then
            SendReload()
            task.wait(1.5)
        end
    end
end)

-- Auto Refill Loop
task.spawn(function()
    while true do
        task.wait(0.5)
        if not AutoRefillEnabled then
            SetsWentEmptyAt = nil
            continue
        end
        if AutoFarmEnabled then continue end
        if IsRefilling then continue end
        if NeedsRefill() then
            task.spawn(RefillUntilFull)
        end
    end
end)

-- ============================================
-- TITAN ESP FUNCTIONS
-- ============================================
local function RemoveAllTitanESP()
    for _, obj in pairs(TitanESPObjects) do
        if obj.highlight and obj.highlight.Parent then obj.highlight:Destroy() end
        if obj.billboard and obj.billboard.Parent then obj.billboard:Destroy() end
    end
    TitanESPObjects = {}
end

local function CreateTitanESP(model)
    if TitanESPObjects[model] then return end
    local rootPart = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChildWhichIsA("BasePart") or model.PrimaryPart
    if not rootPart then return end
    local highlight = Instance.new("SelectionBox")
    highlight.Color3 = Color3.fromRGB(120, 80, 255)
    highlight.LineThickness = 0.07
    highlight.SurfaceTransparency = 0.85
    highlight.SurfaceColor3 = Color3.fromRGB(120, 80, 255)
    highlight.Adornee = model
    highlight.Parent = workspace.CurrentCamera
    local billboard = Instance.new("BillboardGui")
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.new(0, 160, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.Adornee = rootPart
    billboard.Parent = workspace.CurrentCamera
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.52, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(200, 170, 255)
    nameLabel.TextStrokeTransparency = 0.35
    nameLabel.TextStrokeColor3 = Color3.fromRGB(20, 5, 50)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.Text = "Titan"
    nameLabel.Parent = billboard
    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0.48, 0)
    distLabel.Position = UDim2.new(0, 0, 0.52, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(255, 220, 100)
    distLabel.TextStrokeTransparency = 0.35
    distLabel.TextStrokeColor3 = Color3.fromRGB(20, 5, 50)
    distLabel.Font = Enum.Font.GothamBold
    distLabel.TextSize = 13
    distLabel.Text = "-- m"
    distLabel.Parent = billboard
    TitanESPObjects[model] = {
        highlight = highlight,
        billboard = billboard,
        distLabel = distLabel,
        rootPart = rootPart,
    }
end

RunService.Heartbeat:Connect(function()
    if not TitanESPEnabled then return end
    local charHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local titansFolder = GetTitansFolder()
    local activeModels = {}
    if titansFolder then
        for _, model in pairs(titansFolder:GetChildren()) do
            if model:IsA("Model") then
                activeModels[model] = true
                if not TitanESPObjects[model] then CreateTitanESP(model) end
            end
        end
    end
    local toRemove = {}
    for model in pairs(TitanESPObjects) do
        if not activeModels[model] then table.insert(toRemove, model) end
    end
    for _, model in ipairs(toRemove) do
        local obj = TitanESPObjects[model]
        if obj.highlight and obj.highlight.Parent then obj.highlight:Destroy() end
        if obj.billboard and obj.billboard.Parent then obj.billboard:Destroy() end
        TitanESPObjects[model] = nil
    end
    if charHRP then
        for _, entry in pairs(TitanESPObjects) do
            if entry.rootPart and entry.rootPart.Parent then
                local dist = math.floor((charHRP.Position - entry.rootPart.Position).Magnitude)
                entry.distLabel.Text = dist .. " m"
            end
        end
    end
end)

-- ============================================
-- HEARTBEAT VISUAL UPDATES
-- ============================================
RunService.Heartbeat:Connect(function()
    if ExpandNapeHitboxEnabled then
        local targetSize = AutoFarmEnabled and 100 or NapeHitboxSize
        local titans = GetAllTitans()
        for _, titan in ipairs(titans) do
            local nape = GetNapePart(titan)
            if nape and nape:IsA("BasePart") then
                if not OriginalNapeSizes[titan] then
                    OriginalNapeSizes[titan] = nape.Size
                end
                local current = math.max(nape.Size.X, nape.Size.Y, nape.Size.Z)
                if math.abs(current - targetSize) > 0.01 then
                    nape.Size = Vector3.new(targetSize, targetSize, targetSize)
                end
            end
        end
    end
    if VisualizeHitboxEnabled then CreateOrUpdateVisuals() end
end)

-- ============================================
-- UI SECTIONS
-- ============================================

-- PLAYER TAB
local playerSection = tabs.player:Section({Title = "Player Settings"})

playerSection:Toggle({
    Title = "No Clip",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        NoClipEnabled = state
        if state then EnableNoClip() else DisableNoClip() end
        window:Notify("No Clip", state and "Enabled" or "Disabled", 2)
    end
})

playerSection:Toggle({
    Title = "Walk Speed",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        WalkSpeedEnabled = state
        if state then EnableWalkSpeed() else DisableWalkSpeed() end
        window:Notify("Walk Speed", state and "Enabled" or "Disabled", 2)
    end
})

playerSection:Slider({
    Title = "Walk Speed Amount",
    Value = {Min = 1, Max = 5, Default = 1, Decimals = 0},
    Callback = function(v)
        WalkSpeedAmount = v
    end
})

playerSection:Divider()

playerSection:Toggle({
    Title = "Laggy Run",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        LaggyRunEnabled = state
        if state then EnableLaggyRun() else DisableLaggyRun() end
        window:Notify("Laggy Run", state and "Enabled" or "Disabled", 2)
    end
})

playerSection:Slider({
    Title = "Laggy Run Distance",
    Value = {Min = 1, Max = 10, Default = 1, Decimals = 0},
    Callback = function(v)
        LaggyRunDistance = v
    end
})

playerSection:Slider({
    Title = "Laggy Run Delay",
    Value = {Min = 1, Max = 10, Default = 1, Decimals = 0},
    Callback = function(v)
        LaggyRunDelay = v
    end
})

playerSection:Divider()

playerSection:Toggle({
    Title = "CTRL + Click to TP",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        CtrlClickTPEnabled = state
        if state then EnableCtrlClickTP() else DisableCtrlClickTP() end
        window:Notify("CTRL+Click TP", state and "Enabled" or "Disabled", 2)
    end
})

playerSection:Divider()

playerSection:Toggle({
    Title = "Infinite Jump",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        InfiniteJumpEnabled = state
        setupInfiniteJump()
        window:Notify("Infinite Jump", state and "Enabled" or "Disabled", 2)
    end
})

playerSection:Divider()

playerSection:Toggle({
    Title = "Change Cursor",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        ChangeCursorEnabled = state
        if state then EnableChangeCursor() else DisableChangeCursor() end
        window:Notify("Change Cursor", state and "Enabled" or "Disabled", 2)
    end
})

playerSection:Toggle({
    Title = "Auto Execute",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AutoExecuteEnabled = state
        window:Notify("Auto Execute", state and "Enabled (rejoin to apply)" or "Disabled", 3)
    end
})

playerSection:Toggle({
    Title = "Auto Retry",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AutoRetryEnabled = state
        if state then EnableAutoRetry() else DisableAutoRetry() end
        window:Notify("Auto Retry", state and "Enabled" or "Disabled", 2)
    end
})

-- AUTO FARM TAB
local farmSection = tabs.autofarm:Section({Title = "Auto Farm"})

farmSection:Toggle({
    Title = "Auto Farm",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AutoFarmEnabled = state
        if state then
            ExpandNapeHitboxEnabled = true
            NapeHitboxSize = 100
            ApplyNapeHitbox(100)
            task.spawn(FarmLoop)
            window:Notify("Auto Farm", "Enabled - Farming titans!", 2)
        else
            AutoFarmEnabled = false
            CurrentTarget = nil
            window:Notify("Auto Farm", "Disabled", 2)
        end
    end
})

farmSection:Divider()

farmSection:Toggle({
    Title = "Auto Reload",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AutoReloadEnabled = state
        window:Notify("Auto Reload", state and "Enabled" or "Disabled", 2)
    end
})

farmSection:Divider()

farmSection:Toggle({
    Title = "Expand Nape Hitbox",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        ExpandNapeHitboxEnabled = state
        if not state then RestoreNapeHitbox() else ApplyNapeHitbox() end
        window:Notify("Expand Hitbox", state and "Enabled" or "Disabled", 2)
    end
})

farmSection:Slider({
    Title = "Hitbox Size",
    Value = {Min = 20, Max = 100, Default = 20, Decimals = 0},
    Callback = function(v)
        NapeHitboxSize = v
        if ExpandNapeHitboxEnabled then ApplyNapeHitbox() end
    end
})

farmSection:Toggle({
    Title = "Visualize Hitbox",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        VisualizeHitboxEnabled = state
        if not state then RemoveAllVisuals() end
        window:Notify("Visualize Hitbox", state and "Enabled" or "Disabled", 2)
    end
})

-- VARIOUS TAB
local variousSection = tabs.various:Section({Title = "Various Settings"})

variousSection:Toggle({
    Title = "Titan ESP",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        TitanESPEnabled = state
        if not state then RemoveAllTitanESP() end
        window:Notify("Titan ESP", state and "Enabled" or "Disabled", 2)
    end
})

variousSection:Divider()

variousSection:Toggle({
    Title = "Auto Refill",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        AutoRefillEnabled = state
        if not state then SetsWentEmptyAt = nil end
        window:Notify("Auto Refill", state and "Enabled" or "Disabled", 2)
    end
})

-- SETTINGS TAB
local moveSection = tabs.settings:Section({Title = "Character Settings"})

local walkSpeedValue = 16
moveSection:Slider({
    Title = "Walk Speed (16-250)",
    Value = {Min = 16, Max = 250, Default = 16, Decimals = 0},
    Callback = function(v)
        walkSpeedValue = v
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v end
        end
    end
})

local jumpPowerValue = 50
moveSection:Slider({
    Title = "Jump Power (0-500)",
    Value = {Min = 0, Max = 500, Default = 50, Decimals = 0},
    Callback = function(v)
        jumpPowerValue = v
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.JumpPower = v
                hum.UseJumpPower = true
            end
        end
    end
})

moveSection:Button({
    Title = "Reset Character",
    Callback = function()
        if player.Character then
            player.Character:BreakJoints()
            window:Notify("Reset", "Character reset!", 2)
        end
    end
})

moveSection:Divider()

local serverSection = tabs.settings:Section({Title = "Server"})

local antiAFKActive = false
serverSection:Toggle({
    Title = "Anti-AFK",
    Type = "Checkbox",
    Value = false,
    Callback = function(state)
        antiAFKActive = state
        if state then
            task.spawn(function()
                while antiAFKActive do
                    task.wait(60)
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton2(Vector2.new())
                    end)
                end
            end)
        end
    end
})

serverSection:Button({
    Title = "Server Hop",
    Callback = function()
        local req = syn and syn.request or http_request or request or httprequest
        local servers = {}
        local placeId = game.PlaceId
        
        if req then
            local cursor = ""
            for _ = 1, 3 do
                local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
                if cursor ~= "" then url = url .. "&cursor=" .. cursor end
                local ok, response = pcall(req, { Url = url, Method = "GET" })
                if not ok or not response or not response.Body then break end
                local ok2, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
                if not ok2 or not data or not data.data then break end
                for _, server in ipairs(data.data) do
                    if server.id ~= game.JobId and server.playing < server.maxPlayers then
                        table.insert(servers, server.id)
                    end
                end
                local nextCursor = data.nextPageCursor
                if not nextCursor or nextCursor == "" or nextCursor == "null" then break end
                cursor = tostring(nextCursor)
            end
        end
        
        if #servers > 0 then
            TeleportService:TeleportToPlaceInstance(placeId, servers[math.random(1, #servers)], player)
        else
            TeleportService:Teleport(placeId, player)
        end
        window:Notify("Server Hop", "Joining new server...", 2)
    end
})

serverSection:Button({
    Title = "Rejoin Server",
    Callback = function()
        TeleportService:Teleport(game.PlaceId, player)
        window:Notify("Rejoin", "Rejoining server...", 2)
    end
})

-- COMMUNITY TAB
local communitySection = tabs.community:Section({Title = "Join Community"})

communitySection:Button({
    Title = "WhatsApp Group",
    Callback = function()
        if set_clipboard then
            set_clipboard("https://chat.whatsapp.com/I8hG44FLgrRAwQcS3lvEft")
            window:Notify("Copied!", "WhatsApp link copied!", 2)
        end
    end
})

communitySection:Button({
    Title = "Discord Server",
    Callback = function()
        if set_clipboard then
            set_clipboard("https://discord.gg/eDbaHKEf7G")
            window:Notify("Copied!", "Discord link copied!", 2)
        end
    end
})

communitySection:Button({
    Title = "TikTok @viunze",
    Callback = function()
        if set_clipboard then
            set_clipboard("https://tiktok.com/@viunze")
            window:Notify("Copied!", "TikTok profile copied!", 2)
        end
    end
})

-- ============================================
-- CHARACTER RESPAWN HANDLER
-- ============================================
player.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 10)
    task.wait(0.5)
    pcall(function()
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = walkSpeedValue
            hum.JumpPower = jumpPowerValue
            hum.UseJumpPower = true
        end
    end)
end)

-- ============================================
-- INFINITE JUMP SETUP
-- ============================================
setupInfiniteJump()

-- ============================================
-- INITIAL NOTIFICATION
-- ============================================
task.wait(1)
window:Notify("PinatHub", "Loaded!", 3)
window:Open()
