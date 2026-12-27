--[[
    Kovarite Arsenal
    Original script: AdvanceFalling Team (AdvanceTech Arsenal)
    Rebuilt on Kovarite UI 3 - https://github.com/Peliy11/Kovarite-Ui-Lib
]]

-- AdvanceFalling Team

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
-- -------------------------------------
-- Fly
-- -------------------------------------
local flySettings = { fly = false, flyspeed = 50 }
local flyCharacter, flyHumanoid, flyVelocity, flyAngular, flyCamera, flying
local flyButtons = { W = false, S = false, A = false, D = false, Moving = false }

local function startFly()
    if not LocalPlayer.Character or not LocalPlayer.Character.Head or flying then return end
    flyCharacter = LocalPlayer.Character
    flyHumanoid = flyCharacter:FindFirstChildOfClass("Humanoid")
    if not flyHumanoid then return end
    flyHumanoid.PlatformStand = true
    flyCamera = Workspace.CurrentCamera or Workspace:WaitForChild("Camera")
    flyVelocity = Instance.new("BodyVelocity")
    flyAngular = Instance.new("BodyAngularVelocity")
    flyVelocity.Velocity, flyVelocity.MaxForce, flyVelocity.P = Vector3.new(0, 0, 0), Vector3.new(10000, 10000, 10000), 1000
    flyAngular.AngularVelocity, flyAngular.MaxTorque, flyAngular.P = Vector3.new(0, 0, 0), Vector3.new(10000, 10000, 10000), 1000
    flyVelocity.Parent = flyCharacter.Head
    flyAngular.Parent = flyCharacter.Head
    flying = true
    flyHumanoid.Died:Connect(function()
        flying = false
    end)
end

local function endFly()
    if not LocalPlayer.Character or not flying then return end
    if flyHumanoid then
        flyHumanoid.PlatformStand = false
    end
    if flyVelocity then flyVelocity:Destroy() end
    if flyAngular then flyAngular:Destroy() end
    flying = false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    for i in pairs(flyButtons) do
        if i ~= "Moving" and input.KeyCode == Enum.KeyCode[i] then
            flyButtons[i] = true
            flyButtons.Moving = true
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local anyMoving = false
    for i in pairs(flyButtons) do
        if i ~= "Moving" then
            if input.KeyCode == Enum.KeyCode[i] then
                flyButtons[i] = false
            end
            if flyButtons[i] then
                anyMoving = true
            end
        end
    end
    flyButtons.Moving = anyMoving
end)

local function flyVector(vec)
    return vec * (flySettings.flyspeed / vec.Magnitude)
end

RunService.Heartbeat:Connect(function(step)
    if flying and flyCharacter and flyCharacter.PrimaryPart then
        local pos = flyCharacter.PrimaryPart.Position
        local cf = flyCamera.CFrame
        local ax, ay, az = cf:ToEulerAnglesXYZ()
        flyCharacter:PivotTo(CFrame.new(pos.x, pos.y, pos.z) * CFrame.Angles(ax, ay, az))
        if flyButtons.Moving then
            local move = Vector3.new()
            if flyButtons.W then move = move + flyVector(cf.LookVector) end
            if flyButtons.S then move = move - flyVector(cf.LookVector) end
            if flyButtons.A then move = move - flyVector(cf.RightVector) end
            if flyButtons.D then move = move + flyVector(cf.RightVector) end
            flyCharacter:TranslateBy(move * step)
        end
    end
end)

-- -------------------------------------
-- Kovarite UI
-- -------------------------------------
local repo = "https://raw.githubusercontent.com/Peliy11/Kovarite-Ui-Lib/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Window = Library:CreateWindow({
    Title = "Kovari",
    Footer = "Kovarite UI 3.0",
    Theme = "Onyx",
    ToggleKeybind = Enum.KeyCode.LeftShift,
})

Window:AddHomeTab({
    Discord = "https://discord.gg/NT3DU2Y5UZ",
    Changelog = {
        { Title = "Kovarite Arsenal", Text = "#1 Arsenal Script 2027." },
    },
})

Library:Notify({ Title = "Kovarite Arsenal", Description = "Loaded for " .. LocalPlayer.Name, Time = 5 })

-- =========================================================
-- Main
-- =========================================================
local MainTab = Window:AddTab("Main", "house", "Welcome to Kovarite Arsenal")
local MainBox = MainTab:AddLeftGroupbox("Main", "sparkles")
MainBox:AddLabel("Welcome To Kovarite | " .. LocalPlayer.Name, true)

-- -------------------------------------
-- Auto Farm
-- -------------------------------------
local AutoFarmEnabled = false
local autoFarmConnection
local autoFarmMouseDown = false
local autoFarmCharacterConnection

local function autoFarmSetValue(name, value)
    local wkspc = ReplicatedStorage:FindFirstChild("wkspc")
    local object = wkspc and wkspc:FindFirstChild(name)
    if object then
        pcall(function()
            object.Value = value
        end)
    end
end

local function autoFarmClosestPlayer()
    local closestDistance = math.huge
    local closestPlayer = nil
    if not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) then
        return nil
    end
    for _, enemyPlayer in pairs(Players:GetPlayers()) do
        if enemyPlayer ~= LocalPlayer and enemyPlayer.TeamColor ~= LocalPlayer.TeamColor and enemyPlayer.Character then
            local character = enemyPlayer.Character
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoidRootPart and humanoid and humanoid.Health > 0 then
                local distance = (LocalPlayer.Character.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestPlayer = enemyPlayer
                end
            end
        end
    end
    return closestPlayer
end

local function autoFarmStep()
    if not AutoFarmEnabled then return end
    local closestPlayer = autoFarmClosestPlayer()

    if closestPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local enemyRootPart = closestPlayer.Character.HumanoidRootPart
        local targetPosition = enemyRootPart.Position - enemyRootPart.CFrame.LookVector * 2 + Vector3.new(0, 2, 0)
        LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(targetPosition)

        local enemyHead = closestPlayer.Character:FindFirstChild("Head")
        if enemyHead and Workspace.CurrentCamera then
            Workspace.CurrentCamera.CFrame = CFrame.new(Workspace.CurrentCamera.CFrame.Position, enemyHead.Position)
        end

        if not autoFarmMouseDown then
            mouse1press()
            autoFarmMouseDown = true
        end
    else
        if autoFarmMouseDown then
            mouse1release()
            autoFarmMouseDown = false
        end
    end
end

local function autoFarmStart()
    if autoFarmConnection then return end
    autoFarmConnection = RunService.Stepped:Connect(autoFarmStep)
end

local function autoFarmStop()
    if autoFarmConnection then
        autoFarmConnection:Disconnect()
        autoFarmConnection = nil
    end
    if autoFarmMouseDown then
        mouse1release()
        autoFarmMouseDown = false
    end
end

MainBox:AddToggle("AutoFarm", {
    Text = "Auto Farm [Could get you ban]",
    Tooltip = "Teleports to the closest enemy and shoots them",
    Default = false,
    Callback = function(bool)
        AutoFarmEnabled = bool
        getgenv().AutoFarm = bool

        if bool then
            autoFarmSetValue("CurrentCurse", "Infinite Ammo")
            autoFarmSetValue("TimeScale", 12)

            if not autoFarmCharacterConnection then
                autoFarmCharacterConnection = LocalPlayer.CharacterAdded:Connect(function()
                    task.wait(0.5)
                    if AutoFarmEnabled then autoFarmStart() end
                end)
            end

            task.spawn(function()
                task.wait(0.5)
                if AutoFarmEnabled then autoFarmStart() end
            end)
        else
            autoFarmSetValue("CurrentCurse", "")
            autoFarmSetValue("TimeScale", 1)
            getgenv().AutoFarm = false
            autoFarmStop()
        end
    end,
})

-- -------------------------------------
-- Hitbox
-- -------------------------------------
local hitboxEnabled = false
local noCollisionEnabled = false
local hitbox_original_properties = {}
local hitboxSize = 21
local hitboxTransparency = 6
local hitboxTeamCheck = "FFA"

local defaultBodyParts = {
    "UpperTorso",
    "Head",
    "HumanoidRootPart",
}

local warningGui = Instance.new("ScreenGui")
warningGui.Name = "KovariteHitboxWarning"
warningGui.ResetOnSpawn = false
warningGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local WarningText = Instance.new("TextLabel", warningGui)
WarningText.Size = UDim2.new(0, 200, 0, 50)
WarningText.TextSize = 16
WarningText.Position = UDim2.new(0.5, -100, 0, 0)
WarningText.Text = "No Collision: ON"
WarningText.TextColor3 = Color3.new(1, 0, 0)
WarningText.BackgroundTransparency = 1
WarningText.Visible = false

local function savedPart(player, part)
    if not hitbox_original_properties[player] then
        hitbox_original_properties[player] = {}
    end
    if not hitbox_original_properties[player][part.Name] then
        hitbox_original_properties[player][part.Name] = {
            CanCollide = part.CanCollide,
            Transparency = part.Transparency,
            Size = part.Size,
        }
    end
end

local function restoredPart(player)
    if hitbox_original_properties[player] then
        for partName, properties in pairs(hitbox_original_properties[player]) do
            local part = player.Character and player.Character:FindFirstChild(partName)
            if part and part:IsA("BasePart") then
                part.CanCollide = properties.CanCollide
                part.Transparency = properties.Transparency
                part.Size = properties.Size
            end
        end
    end
end

local function findClosestPart(player, partName)
    if not player.Character then return nil end
    for _, part in ipairs(player.Character:GetChildren()) do
        if part:IsA("BasePart") and part.Name:lower():match(partName:lower()) then
            return part
        end
    end
    return nil
end

local function extendHitbox(player)
    for _, partName in ipairs(defaultBodyParts) do
        local part = player.Character and (player.Character:FindFirstChild(partName) or findClosestPart(player, partName))
        if part and part:IsA("BasePart") then
            savedPart(player, part)
            part.CanCollide = not noCollisionEnabled
            part.Transparency = hitboxTransparency / 10
            part.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
        end
    end
end

local function hitboxIsEnemy(player)
    if hitboxTeamCheck == "FFA" or hitboxTeamCheck == "Everyone" then
        return true
    end
    return player.Team ~= LocalPlayer.Team
end

local function updateHitboxes()
    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            if hitboxIsEnemy(v) then
                extendHitbox(v)
            else
                restoredPart(v)
            end
        end
    end
end

local function hitboxOnCharacterAdded(character)
    task.wait(0.1)
    if hitboxEnabled then
        updateHitboxes()
    end
end

local function hitboxOnPlayerAdded(player)
    player.CharacterAdded:Connect(hitboxOnCharacterAdded)
    player.CharacterRemoving:Connect(function()
        restoredPart(player)
        hitbox_original_properties[player] = nil
    end)
end

local function checkForDeadPlayers()
    for player in pairs(hitbox_original_properties) do
        if not player.Parent or not player.Character or not player.Character:IsDescendantOf(game) then
            restoredPart(player)
            hitbox_original_properties[player] = nil
        end
    end
end

Players.PlayerAdded:Connect(hitboxOnPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
    hitboxOnPlayerAdded(player)
end

local HitboxBox = MainTab:AddRightGroupbox("Hitbox Settings", "box")

local hitboxLoopStarted = false
HitboxBox:AddButton({
    Text = "[CLICK THIS FIRST] Enable Hitbox",
    Func = function()
        if hitboxLoopStarted then return end
        hitboxLoopStarted = true
        task.spawn(function()
            while true do
                if hitboxEnabled then
                    updateHitboxes()
                    checkForDeadPlayers()
                end
                task.wait(0.1)
            end
        end)
    end,
})

HitboxBox:AddToggle("HitboxEnabled", {
    Text = "Enable Hitbox",
    Tooltip = "Turns the hitbox enlarger on or off",
    Default = false,
    Callback = function(enabled)
        hitboxEnabled = enabled
        if not enabled then
            for _, player in ipairs(Players:GetPlayers()) do
                restoredPart(player)
            end
            hitbox_original_properties = {}
        else
            updateHitboxes()
        end
    end,
})

HitboxBox:AddSlider("HitboxSize", {
    Text = "Hitbox Size",
    Tooltip = "Size of the hitbox parts",
    Min = 1, Max = 25, Default = 21, Rounding = 0,
    Callback = function(value)
        hitboxSize = value
        if hitboxEnabled then updateHitboxes() end
    end,
})

HitboxBox:AddSlider("HitboxTransparency", {
    Text = "Hitbox Transparency",
    Tooltip = "Transparency of the hitbox parts (1-10)",
    Min = 1, Max = 10, Default = 6, Rounding = 0,
    Callback = function(value)
        hitboxTransparency = value
        if hitboxEnabled then updateHitboxes() end
    end,
})

HitboxBox:AddDropdown("HitboxTeamCheck", {
    Text = "Team Check",
    Tooltip = "Who gets the big hitbox",
    Values = { "FFA", "Team-Based", "Everyone" },
    Default = "FFA",
    Callback = function(value)
        hitboxTeamCheck = value
        if hitboxEnabled then updateHitboxes() end
    end,
})

HitboxBox:AddToggle("HitboxNoCollision", {
    Text = "No Collision",
    Tooltip = "Disables collision on the hitbox parts",
    Default = false,
    Callback = function(enabled)
        noCollisionEnabled = enabled
        WarningText.Visible = enabled
        if hitboxEnabled then updateHitboxes() end
    end,
})

task.spawn(function()
    while true do
        if noCollisionEnabled and hitboxEnabled then
            updateHitboxes()
        end
        task.wait(0.01)
    end
end)

-- -------------------------------------
-- Triggerbot
-- -------------------------------------
local triggerbotEnabled = false
local triggerbotTeamCheck = "Team-Based"
local triggerbotDelay = 0.2
local triggerbotAlive = true
local triggerbotFiring = false

local function triggerbotIsEnemy(targetPlayer)
    if triggerbotTeamCheck == "FFA" then
        return true
    elseif triggerbotTeamCheck == "Everyone" then
        return targetPlayer ~= LocalPlayer
    elseif triggerbotTeamCheck == "Team-Based" then
        return targetPlayer.Team ~= LocalPlayer.Team
    end
    return false
end

local function triggerbotCheckHealth(character)
    character = character or LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    if humanoid then
        triggerbotAlive = humanoid.Health > 0
        humanoid.HealthChanged:Connect(function(health)
            triggerbotAlive = health > 0
        end)
    end
end

LocalPlayer.CharacterAdded:Connect(triggerbotCheckHealth)
triggerbotCheckHealth(LocalPlayer.Character)

RunService.RenderStepped:Connect(function()
    if not triggerbotEnabled or not triggerbotAlive then return end

    local mouse = LocalPlayer:GetMouse()
    local target = mouse.Target
    if target and target.Parent then
        if target.Parent:FindFirstChild("Humanoid") and target.Parent.Name ~= LocalPlayer.Name then
            local targetPlayer = Players:FindFirstChild(target.Parent.Name)
            if targetPlayer and triggerbotIsEnemy(targetPlayer) then
                if not triggerbotFiring then
                    triggerbotFiring = true
                    mouse1press()
                    task.wait(triggerbotDelay)
                    mouse1release()
                    triggerbotFiring = false
                end
            end
        end
    end
end)

local TriggerbotBox = MainTab:AddLeftGroupbox("Triggerbot", "crosshair")

TriggerbotBox:AddToggle("Triggerbot", {
    Text = "Enable Triggerbot",
    Tooltip = "Triggerbot on or off",
    Default = false,
    Callback = function(state)
        triggerbotEnabled = state
        getgenv().triggerb = state
    end,
})

TriggerbotBox:AddDropdown("TriggerbotTeamCheck", {
    Text = "Team Check Mode",
    Tooltip = "Team checking mode",
    Values = { "FFA", "Team-Based", "Everyone" },
    Default = "Team-Based",
    Callback = function(selected)
        triggerbotTeamCheck = selected
    end,
})

TriggerbotBox:AddSlider("TriggerbotDelay", {
    Text = "Shot Delay",
    Tooltip = "Delay between shots (1-10)",
    Min = 1, Max = 10, Default = 2, Rounding = 0,
    Callback = function(value)
        triggerbotDelay = value / 10
    end,
})

-- =========================================================
-- Gun Modded
-- =========================================================
local GunTab = Window:AddTab("Gun Modded", "crosshair", "Overpower gun")
local GunBox = GunTab:AddLeftGroupbox("Overpower Gun", "target")

local originalValues = {
    FireRate = {},
    ReloadTime = {},
    EReloadTime = {},
    Auto = {},
    Spread = {},
    Recoil = {},
}

GunBox:AddToggle("InfiniteAmmoV1", {
    Text = "Infinite Ammo v1",
    Tooltip = "Sets the game's CurrentCurse value to Infinite Ammo",
    Default = false,
    Callback = function(v)
        local wkspc = ReplicatedStorage:FindFirstChild("wkspc")
        local curse = wkspc and wkspc:FindFirstChild("CurrentCurse")
        if curse then
            curse.Value = v and "Infinite Ammo" or ""
        end
    end,
})

GunBox:AddToggle("FastReload", {
    Text = "Fast Reload",
    Tooltip = "0.01s reload time on every weapon",
    Default = false,
    Callback = function(state)
        local WeaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
        if not WeaponsFolder then return end
        for _, v in pairs(WeaponsFolder:GetChildren()) do
            if v:FindFirstChild("ReloadTime") then
                if state then
                    if originalValues.ReloadTime[v] == nil then
                        originalValues.ReloadTime[v] = v.ReloadTime.Value
                    end
                    v.ReloadTime.Value = 0.01
                else
                    if originalValues.ReloadTime[v] ~= nil then
                        v.ReloadTime.Value = originalValues.ReloadTime[v]
                    else
                        v.ReloadTime.Value = 0.8
                    end
                end
            end
            if v:FindFirstChild("EReloadTime") then
                if state then
                    if originalValues.EReloadTime[v] == nil then
                        originalValues.EReloadTime[v] = v.EReloadTime.Value
                    end
                    v.EReloadTime.Value = 0.01
                else
                    if originalValues.EReloadTime[v] ~= nil then
                        v.EReloadTime.Value = originalValues.EReloadTime[v]
                    else
                        v.EReloadTime.Value = 0.8
                    end
                end
            end
        end
    end,
})

GunBox:AddToggle("FastFireRate", {
    Text = "Fast Fire Rate",
    Tooltip = "Sets FireRate and BFireRate to 0.02",
    Default = false,
    Callback = function(state)
        local WeaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
        if not WeaponsFolder then return end
        for _, v in pairs(WeaponsFolder:GetDescendants()) do
            if v.Name == "FireRate" or v.Name == "BFireRate" then
                if state then
                    if originalValues.FireRate[v] == nil then
                        originalValues.FireRate[v] = v.Value
                    end
                    v.Value = 0.02
                else
                    if originalValues.FireRate[v] ~= nil then
                        v.Value = originalValues.FireRate[v]
                    else
                        v.Value = 0.8
                    end
                end
            end
        end
    end,
})

GunBox:AddToggle("AlwaysAuto", {
    Text = "Always Auto",
    Tooltip = "Turns every weapon fully automatic",
    Default = false,
    Callback = function(state)
        local WeaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
        if not WeaponsFolder then return end
        for _, v in pairs(WeaponsFolder:GetDescendants()) do
            if v.Name == "Auto" or v.Name == "AutoFire" or v.Name == "Automatic" or v.Name == "AutoShoot" or v.Name == "AutoGun" then
                if state then
                    if originalValues.Auto[v] == nil then
                        originalValues.Auto[v] = v.Value
                    end
                    v.Value = true
                else
                    if originalValues.Auto[v] ~= nil then
                        v.Value = originalValues.Auto[v]
                    else
                        v.Value = false
                    end
                end
            end
        end
    end,
})

GunBox:AddToggle("NoSpread", {
    Text = "No Spread",
    Tooltip = "Sets weapon spread to 0",
    Default = false,
    Callback = function(state)
        local WeaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
        if not WeaponsFolder then return end
        for _, v in pairs(WeaponsFolder:GetDescendants()) do
            if v.Name == "MaxSpread" or v.Name == "Spread" or v.Name == "SpreadControl" then
                if state then
                    if originalValues.Spread[v] == nil then
                        originalValues.Spread[v] = v.Value
                    end
                    v.Value = 0
                else
                    if originalValues.Spread[v] ~= nil then
                        v.Value = originalValues.Spread[v]
                    else
                        v.Value = 1
                    end
                end
            end
        end
    end,
})

GunBox:AddToggle("NoRecoil", {
    Text = "No Recoil",
    Tooltip = "Sets weapon recoil to 0",
    Default = false,
    Callback = function(state)
        local WeaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
        if not WeaponsFolder then return end
        for _, v in pairs(WeaponsFolder:GetDescendants()) do
            if v.Name == "RecoilControl" or v.Name == "Recoil" then
                if state then
                    if originalValues.Recoil[v] == nil then
                        originalValues.Recoil[v] = v.Value
                    end
                    v.Value = 0
                else
                    if originalValues.Recoil[v] ~= nil then
                        v.Value = originalValues.Recoil[v]
                    else
                        v.Value = 1
                    end
                end
            end
        end
    end,
})

-- =========================================================
-- Player
-- =========================================================
local PlayerTab = Window:AddTab("Player", "user", "Movement and local tweaks")

local FlyBox = PlayerTab:AddLeftGroupbox("Fly Hacks", "wind")
FlyBox:AddToggle("Fly", {
    Text = "Fly",
    Tooltip = "Allows the player to fly",
    Default = false,
    Callback = function(state)
        if state then
            startFly()
        else
            endFly()
        end
    end,
})

FlyBox:AddSlider("FlySpeed", {
    Text = "Fly Speed",
    Tooltip = "Allows for faster/slower flight",
    Min = 1, Max = 500, Default = 50, Rounding = 0,
    Callback = function(s)
        flySettings.flyspeed = s
    end,
})

-- Speed Power
local walkSettings = { WalkSpeed = 16 }
local isWalkSpeedEnabled = false
local walkMethods = { "Velocity", "Vector", "CFrame" }
local selectedWalkMethod = walkMethods[1]

local function wsm(player, deltaTime)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")

    if humanoid and rootPart then
        local VS = humanoid.MoveDirection * walkSettings.WalkSpeed
        if selectedWalkMethod == "Velocity" then
            rootPart.Velocity = Vector3.new(VS.X, rootPart.Velocity.Y, VS.Z)
        elseif selectedWalkMethod == "Vector" then
            local scaleFactor = 0.0001
            rootPart.CFrame = rootPart.CFrame + (VS * deltaTime * scaleFactor)
        elseif selectedWalkMethod == "CFrame" then
            local scaleFactor = 0.0001
            rootPart.CFrame = rootPart.CFrame + (humanoid.MoveDirection * walkSettings.WalkSpeed * deltaTime * scaleFactor)
        else
            humanoid.WalkSpeed = walkSettings.WalkSpeed
        end
    end
end

RunService.Stepped:Connect(function(deltaTime)
    if isWalkSpeedEnabled then
        wsm(LocalPlayer, deltaTime)
    end
end)

local SpeedBox = PlayerTab:AddLeftGroupbox("Speed Power", "zap")
SpeedBox:AddToggle("CustomWalkSpeed", {
    Text = "Custom WalkSpeed",
    Tooltip = "Toggle custom walkspeed",
    Default = false,
    Callback = function(enabled)
        isWalkSpeedEnabled = enabled
    end,
})

SpeedBox:AddDropdown("WalkMethod", {
    Text = "Walk Method",
    Tooltip = "Choose walk method",
    Values = walkMethods,
    Default = "Velocity",
    Callback = function(selected)
        selectedWalkMethod = selected
    end,
})

SpeedBox:AddSlider("WalkSpeedPower", {
    Text = "Walkspeed Power",
    Tooltip = "Adjust walkspeed power",
    Min = 16, Max = 500, Default = 16, Rounding = 0,
    Callback = function(value)
        walkSettings.WalkSpeed = value
    end,
})

-- JumpPower
local infiniteJumpEnabled = false

UserInputService.JumpRequest:Connect(function()
    if not infiniteJumpEnabled then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

local isJumpPowerEnabled = false
local customJumpPower = 50
local jumpMethods = { "Velocity", "Vector", "CFrame" }
local selectedJumpMethod = jumpMethods[1]
local hookedJumpHumanoids = {}

local function applyJumpPower()
    if not isJumpPowerEnabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if selectedJumpMethod == "Velocity" then
        if rootPart then
            rootPart.Velocity = rootPart.Velocity * Vector3.new(1, 0, 1) + Vector3.new(0, customJumpPower, 0)
        end
    elseif selectedJumpMethod == "Vector" then
        if rootPart then
            rootPart.Velocity = Vector3.new(0, customJumpPower, 0)
        end
    elseif selectedJumpMethod == "CFrame" then
        character:PivotTo(character:GetPivot() + Vector3.new(0, customJumpPower, 0))
    end
end

local function hookJumpPower(character)
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    if not humanoid or hookedJumpHumanoids[humanoid] then return end
    hookedJumpHumanoids[humanoid] = true
    if isJumpPowerEnabled then
        humanoid.UseJumpPower = true
    end
    humanoid.Jumping:Connect(function(isActive)
        if isJumpPowerEnabled and isActive then
            applyJumpPower()
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.1)
    hookJumpPower(character)
end)

if LocalPlayer.Character then
    task.spawn(function()
        hookJumpPower(LocalPlayer.Character)
    end)
end

local JumpBox = PlayerTab:AddLeftGroupbox("JumpPower", "arrow-up")
JumpBox:AddToggle("InfiniteJump", {
    Text = "Infinite Jump",
    Tooltip = "Toggle infinite jump",
    Default = false,
    Callback = function(state)
        infiniteJumpEnabled = state
    end,
})

JumpBox:AddToggle("CustomJumpPower", {
    Text = "Custom JumpPower",
    Tooltip = "Toggle custom jumppower",
    Default = false,
    Callback = function(enabled)
        isJumpPowerEnabled = enabled
        if enabled then
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.UseJumpPower = true
            end
            hookJumpPower(character)
        end
    end,
})

JumpBox:AddDropdown("JumpMethod", {
    Text = "Jump Method",
    Tooltip = "Choose jump method",
    Values = jumpMethods,
    Default = "Velocity",
    Callback = function(selected)
        selectedJumpMethod = selected
    end,
})

JumpBox:AddSlider("JumpPowerValue", {
    Text = "Change JumpPower",
    Tooltip = "Adjust jumppower",
    Min = 30, Max = 500, Default = 50, Rounding = 0,
    Callback = function(value)
        customJumpPower = value
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.UseJumpPower = true
        end
    end,
})

-- Anti Aim
local spinSpeed = 10
local antiAimGyro

local AntiAimBox = PlayerTab:AddRightGroupbox("Anti Aim", "rotate-cw")
AntiAimBox:AddToggle("AntiAimV1", {
    Text = "Anti-Aim v1",
    Tooltip = "Toggle anti-aim feature",
    Default = false,
    Callback = function(value)
        local character = LocalPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        if value then
            if humanoidRootPart then
                local oldSpin = humanoidRootPart:FindFirstChild("AntiAimSpin")
                if oldSpin then oldSpin:Destroy() end

                local spin = Instance.new("BodyAngularVelocity")
                spin.Name = "AntiAimSpin"
                spin.AngularVelocity = Vector3.new(0, spinSpeed, 0)
                spin.MaxTorque = Vector3.new(0, math.huge, 0)
                spin.P = 500000
                spin.Parent = humanoidRootPart

                antiAimGyro = Instance.new("BodyGyro")
                antiAimGyro.Name = "AntiAimGyro"
                antiAimGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                antiAimGyro.CFrame = humanoidRootPart.CFrame
                antiAimGyro.P = 3000
                antiAimGyro.Parent = humanoidRootPart
            end
        else
            if humanoidRootPart then
                local spin = humanoidRootPart:FindFirstChild("AntiAimSpin")
                if spin then
                    spin:Destroy()
                end
                if antiAimGyro then
                    antiAimGyro:Destroy()
                    antiAimGyro = nil
                end
            end
        end
    end,
})

AntiAimBox:AddSlider("SpinSpeed", {
    Text = "Spin Speed",
    Tooltip = "Adjust the speed of the anti-aim spin",
    Min = 10, Max = 100, Default = 10, Rounding = 0,
    Callback = function(value)
        spinSpeed = value
        local character = LocalPlayer.Character
        local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
        if humanoidRootPart then
            local spin = humanoidRootPart:FindFirstChild("AntiAimSpin")
            if spin then
                spin.AngularVelocity = Vector3.new(0, spinSpeed, 0)
            end
        end
    end,
})

-- Object Teleport
local debrisSelected = "Both"
local debrisOptions = { "DeadHP", "DeadAmmo", "Both" }
local isCollecting = false
local debrisLoopStarted = false

local function managePickups()
    if debrisLoopStarted then return end
    debrisLoopStarted = true
    task.spawn(function()
        while true do
            task.wait(0.1)
            if isCollecting then
                pcall(function()
                    local character = LocalPlayer.Character
                    if character then
                        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
                        local DebrisFolder = Workspace:FindFirstChild("Debris")
                        if humanoidRootPart and DebrisFolder then
                            for _, v in pairs(DebrisFolder:GetChildren()) do
                                if (debrisSelected == "DeadHP" and v.Name == "DeadHP")
                                    or (debrisSelected == "DeadAmmo" and v.Name == "DeadAmmo")
                                    or (debrisSelected == "Both" and (v.Name == "DeadHP" or v.Name == "DeadAmmo")) then
                                    v.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0.2, 0)
                                end
                            end
                        end
                    end
                end)
            end
        end
    end)
end

local DebrisBox = PlayerTab:AddRightGroupbox("Object Teleport", "magnet")
DebrisBox:AddToggle("CollectDebris", {
    Text = "Enable Collect debris",
    Tooltip = "Teleports DeadHP / DeadAmmo objects to you",
    Default = false,
    Callback = function(enabled)
        isCollecting = enabled
        if enabled then managePickups() end
    end,
})

DebrisBox:AddDropdown("DebrisObject", {
    Text = "Select Object",
    Tooltip = "Choose DeadHP, DeadAmmo, or Both",
    Values = debrisOptions,
    Default = "Both",
    Callback = function(selection)
        debrisSelected = selection
    end,
})

-- Useful Cheat
local UsefulBox = PlayerTab:AddRightGroupbox("Useful Cheat", "wrench")
UsefulBox:AddInput("TimeScale", {
    Text = "TimeScale",
    Placeholder = "1",
    Numeric = true,
    Finished = true,
    Callback = function(TimeScaleFR)
        local number = tonumber(TimeScaleFR)
        if not number then return end
        local wkspc = ReplicatedStorage:FindFirstChild("wkspc")
        local timeScale = wkspc and wkspc:FindFirstChild("TimeScale")
        if timeScale then
            timeScale.Value = number
        end
    end,
})

-- Misc
local isNoClipEnabled = false
local xrayOn = false

RunService.Stepped:Connect(function()
    if not isNoClipEnabled then return end
    local character = LocalPlayer.Character
    if character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

local MiscBox = PlayerTab:AddRightGroupbox("Misc", "sliders-horizontal")
MiscBox:AddSlider("FOVArsenal", {
    Text = "FOV Arsenal",
    Tooltip = "Change the game's FOV setting",
    Min = 0, Max = 120, Default = 70, Rounding = 0,
    Callback = function(num)
        local lpSettings = LocalPlayer:FindFirstChild("Settings")
        local fov = lpSettings and lpSettings:FindFirstChild("FOV")
        if fov then
            fov.Value = num
        end
    end,
})

MiscBox:AddToggle("NoClip", {
    Text = "Toggle NoClip",
    Tooltip = "Go through walls",
    Default = false,
    Callback = function(enabled)
        isNoClipEnabled = enabled
        local character = LocalPlayer.Character
        if not character then return end
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = not enabled
            end
        end
    end,
})

MiscBox:AddToggle("Xray", {
    Text = "Toggle Xray",
    Tooltip = "Wall Xray",
    Default = false,
    Callback = function(enabled)
        xrayOn = enabled
        if xrayOn then
            for _, descendant in pairs(Workspace:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    if not descendant:FindFirstChild("OriginalTransparency") then
                        local originalTransparency = Instance.new("NumberValue")
                        originalTransparency.Name = "OriginalTransparency"
                        originalTransparency.Value = descendant.Transparency
                        originalTransparency.Parent = descendant
                    end
                    descendant.Transparency = 0.5
                end
            end
        else
            for _, descendant in pairs(Workspace:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    if descendant:FindFirstChild("OriginalTransparency") then
                        descendant.Transparency = descendant.OriginalTransparency.Value
                        descendant.OriginalTransparency:Destroy()
                    end
                end
            end
        end
    end,
})

-- =========================================================
-- Color Skins
-- =========================================================
local SkinsTab = Window:AddTab("Color Skins", "palette", "Arm and gun skins")

local function colorToVector(color)
    return Vector3.new(color.R, color.G, color.B)
end

local ArmBox = SkinsTab:AddLeftGroupbox("Arm Skins", "palette")
local armMaterial = "Plastic"
local armColor = Color3.fromRGB(50, 50, 50)
local armCharmsEnabled = false
local armCharmsRunning = false

local function startArmCharmsLoop()
    if armCharmsRunning then return end
    armCharmsRunning = true
    task.spawn(function()
        while armCharmsEnabled do
            local cameraArms = Workspace.CurrentCamera and Workspace.CurrentCamera:FindFirstChild("Arms")
            if cameraArms then
                for _, O in pairs(cameraArms:GetDescendants()) do
                    if O.Name == "Right Arm" or O.Name == "Left Arm" then
                        if O:IsA("BasePart") then
                            O.Material = Enum.Material[armMaterial]
                            O.Color = armColor
                        end
                    elseif O:IsA("SpecialMesh") then
                        if O.TextureId == "" then
                            O.TextureId = "rbxassetid://0"
                            O.VertexColor = colorToVector(armColor)
                        end
                    elseif O.Name == "L" or O.Name == "R" then
                        O:Destroy()
                    end
                end
            end
            task.wait(0.01)
        end
        armCharmsRunning = false
    end)
end

ArmBox:AddDropdown("ArmMaterial", {
    Text = "Arm Material",
    Tooltip = "Material for your arms",
    Values = { "Plastic", "ForceField", "Wood", "Grass" },
    Default = "Plastic",
    Callback = function(an)
        armMaterial = an
    end,
})

ArmBox:AddLabel("Arm Color"):AddColorPicker("ArmColor", {
    Default = Color3.fromRGB(50, 50, 50),
    Callback = function(ap)
        armColor = ap
    end,
})

ArmBox:AddToggle("ArmCharms", {
    Text = "Arm Charms",
    Tooltip = "Recolor the first-person arms",
    Default = false,
    Callback = function(L)
        armCharmsEnabled = L
        if armCharmsEnabled then
            startArmCharmsLoop()
        end
    end,
})

local GunSkinBox = SkinsTab:AddRightGroupbox("Gun Skin", "palette")
local gunMaterial = "Plastic"
local gunColor = Color3.fromRGB(50, 50, 50)
local gunCharmsEnabled = false
local gunCharmsRunning = false

local function startGunCharmsLoop()
    if gunCharmsRunning then return end
    gunCharmsRunning = true
    task.spawn(function()
        while gunCharmsEnabled do
            local cameraArms = Workspace.CurrentCamera and Workspace.CurrentCamera:FindFirstChild("Arms")
            if cameraArms then
                for _, O in pairs(cameraArms:GetDescendants()) do
                    if O:IsA("MeshPart") then
                        O.Material = Enum.Material[gunMaterial]
                        O.Color = gunColor
                    end
                end
            end
            task.wait(0.01)
        end
        gunCharmsRunning = false
    end)
end

GunSkinBox:AddDropdown("GunMaterial", {
    Text = "Gun Material",
    Tooltip = "Material for your gun",
    Values = { "Plastic", "ForceField", "Wood", "Grass" },
    Default = "Plastic",
    Callback = function(an)
        gunMaterial = an
    end,
})

GunSkinBox:AddLabel("Gun Color"):AddColorPicker("GunColor", {
    Default = Color3.fromRGB(50, 50, 50),
    Callback = function(ap)
        gunColor = ap
    end,
})

GunSkinBox:AddToggle("GunCharms", {
    Text = "Gun Charms",
    Tooltip = "Recolor the first-person gun",
    Default = false,
    Callback = function(L)
        gunCharmsEnabled = L
        if gunCharmsEnabled then
            startGunCharmsLoop()
        end
    end,
})

-- Rainbow Gun
local rainbowV1Enabled = false
local rainbowV1Hue = 1

local function zigzag(X)
    return math.acos(math.cos(X * math.pi)) / math.pi
end

RunService.RenderStepped:Connect(function()
    if rainbowV1Enabled and Workspace.CurrentCamera and Workspace.CurrentCamera:FindFirstChild("Arms") then
        for _, v in pairs(Workspace.CurrentCamera.Arms:GetDescendants()) do
            if v.ClassName == "MeshPart" then
                v.Color = Color3.fromHSV(zigzag(rainbowV1Hue), 1, 1)
                rainbowV1Hue = rainbowV1Hue + 0.0001
            end
        end
    end
end)


local RainbowBox = SkinsTab:AddRightGroupbox("Rainbow Gun", "rainbow")
RainbowBox:AddToggle("RainbowGunV1", {
    Text = "Rainbow Gun v1",
    Tooltip = "Slow rainbow on your gun",
    Default = false,
    Callback = function(state)
        rainbowV1Enabled = state
    end,
})

-- =========================================================
-- Extra
-- =========================================================
local ExtraTab = Window:AddTab("Extra", "sparkles", "Random extras")
local RandomBox = ExtraTab:AddLeftGroupbox("Random", "sparkles")

local function enableParticles()
    local character = LocalPlayer.Character
    local particleArea = character and character:FindFirstChild("Particle Area")
    if not particleArea then return end
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("ParticleEmitter") then
            v.Parent = particleArea
        end
    end
end

local function disableParticles()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("ParticleEmitter") then
            v.Parent = Workspace
        end
    end
end

RandomBox:AddToggle("MessScreen", {
    Text = "Mess up your screen lol",
    Tooltip = "Moves every ParticleEmitter to your character",
    Default = false,
    Callback = function(state)
        if state then
            enableParticles()
        else
            disableParticles()
        end
    end,
})

local original_stats = { Score = nil, Kills = nil }

RandomBox:AddToggle("MaxLevel", {
    Text = "Max Level???",
    Tooltip = "Changes your local CareerStatsCache values",
    Default = false,
    Callback = function(bool)
        local stats = LocalPlayer:FindFirstChild("CareerStatsCache")
        if not stats then return end
        if bool then
            if not original_stats.Score then
                original_stats.Score = stats.Score.Value
            end
            if not original_stats.Kills then
                original_stats.Kills = stats.Kills.Value
            end
            stats.Score.Value = 1e18
            stats.Kills.Value = 1e14
        else
            if original_stats.Score and original_stats.Kills then
                stats.Score.Value = original_stats.Score
                stats.Kills.Value = original_stats.Kills
            end
        end
    end,
})

local original_names = {
    GUIName = nil,
    GUIName2 = nil,
    KillFeed = {},
    WinnerName = nil,
    ScorecardName = nil,
}
local hideNameRunning = false

local function applyEditedNames()
    local edited_name = "Kovarite UwU"
    local edited_killfeed = "UwU im a horny femboy who needs a big BBC"

    local gui = LocalPlayer.PlayerGui
    gui.GUI_Scorecard.Scorecard.Scrolling.Visible = false
    gui.Menew_Main.Container.PlrName.Text = edited_name
    gui.Menew_Main.Container.PlrName2.Text = edited_name
    for i = 1, 6 do
        Workspace.KillFeed[tostring(i)].Killer.Value = edited_killfeed
    end
    gui.GUI.Winner.Visible = false
    gui.GUI_Scorecard.Scorecard.PlayerCard.Username.Text = "Kovarite Team"
end

local function restoreNames()
    local gui = LocalPlayer.PlayerGui
    if original_names.GUIName then
        gui.Menew_Main.Container.PlrName.Text = original_names.GUIName
    end
    if original_names.GUIName2 then
        gui.Menew_Main.Container.PlrName2.Text = original_names.GUIName2
    end
    for i, v in pairs(original_names.KillFeed) do
        Workspace.KillFeed[tostring(i)].Killer.Value = v
    end
    if original_names.WinnerName ~= nil then
        gui.GUI.Winner.Visible = original_names.WinnerName
    end
    if original_names.ScorecardName then
        gui.GUI_Scorecard.Scorecard.PlayerCard.Username.Text = original_names.ScorecardName
    end
end

RandomBox:AddToggle("ChangeName", {
    Text = "change Name",
    Tooltip = "Weird name",
    Default = false,
    Callback = function(enabled)
        if enabled then
            local gui = LocalPlayer.PlayerGui
            original_names.GUIName = gui.Menew_Main.Container.PlrName.Text
            original_names.GUIName2 = gui.Menew_Main.Container.PlrName2.Text
            original_names.WinnerName = gui.GUI.Winner.Visible
            original_names.ScorecardName = gui.GUI_Scorecard.Scorecard.PlayerCard.Username.Text
            for i = 1, 6 do
                original_names.KillFeed[i] = Workspace.KillFeed[tostring(i)].Killer.Value
            end
            if not hideNameRunning then
                hideNameRunning = true
                task.spawn(function()
                    while hideNameRunning do
                        pcall(applyEditedNames)
                        task.wait(0.2)
                    end
                end)
            end
        else
            hideNameRunning = false
            task.spawn(function()
                task.wait(0.25)
                pcall(restoreNames)
            end)
        end
    end,
})

local ChatBox = ExtraTab:AddRightGroupbox("Chat", "message-circle")

local function addChatTagToggle(flagName)
    ChatBox:AddToggle("Tag_" .. flagName, {
        Text = flagName,
        Tooltip = "Adds the " .. flagName .. " tag to your player",
        Default = false,
        Callback = function(enabled)
            local existing = LocalPlayer:FindFirstChild(flagName)
            if existing then
                existing:Destroy()
                return
            end
            if enabled then
                local tag = Instance.new("IntValue")
                tag.Name = flagName
                tag.Parent = LocalPlayer
            end
        end,
    })
end

for _, flagName in ipairs({ "IsChad", "VIP", "OldVIP", "Romin", "IsAdmin" }) do
    addChatTagToggle(flagName)
end

-- =========================================================
-- Visuals
-- =========================================================
local VisualsTab = Window:AddTab("Visuals", "eye", "ESP options")

local ESPBox = VisualsTab:AddLeftGroupbox("ESP V1", "eye")

local espLoaded, espLib = pcall(function()
    return loadstring(game:HttpGet("https://rawscript.vercel.app/api/raw/esp_1"))()
end)

if not espLoaded then
    espLib = nil
    ESPBox:AddLabel("ESP V1 could not be loaded (rawscript.vercel.app is unreachable).", true)
end

ESPBox:AddToggle("EspEnabled", {
    Text = "Enable Esp",
    Tooltip = "Turns on the external ESP",
    Default = false,
    Callback = function(state)
        if not espLib then return end
        espLib:Toggle(state)
        espLib.Players = state
    end,
})

ESPBox:AddToggle("EspTracers", {
    Text = "Tracers Esp",
    Default = false,
    Callback = function(state)
        if espLib then espLib.Tracers = state end
    end,
})

ESPBox:AddToggle("EspNames", {
    Text = "Name Esp",
    Default = false,
    Callback = function(state)
        if espLib then espLib.Names = state end
    end,
})

ESPBox:AddToggle("EspBoxes", {
    Text = "Boxes Esp",
    Default = false,
    Callback = function(state)
        if espLib then espLib.Boxes = state end
    end,
})

ESPBox:AddToggle("EspTeamColor", {
    Text = "Team Coordinate",
    Default = false,
    Callback = function(state)
        if espLib then espLib.TeamColor = state end
    end,
})

ESPBox:AddToggle("EspTeammates", {
    Text = "Teammates",
    Default = false,
    Callback = function(state)
        if espLib then espLib.TeamMates = state end
    end,
})

ESPBox:AddLabel("ESP Color"):AddColorPicker("EspColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Callback = function(color)
        if espLib then espLib.Color = color end
    end,
})

-- ESP Options (pickup billboards)
local esp_title = "dontask"
local espStore = {}
local espConnections = {}

local function makePickupBillboard(parent, label)
    local BillboardGui = Instance.new("BillboardGui")
    local TextLabel = Instance.new("TextLabel")

    BillboardGui.Name = esp_title
    BillboardGui.Parent = parent
    BillboardGui.AlwaysOnTop = true
    BillboardGui.Size = UDim2.new(0, 50, 0, 50)
    BillboardGui.StudsOffset = Vector3.new(0, 2, 0)

    TextLabel.Parent = BillboardGui
    TextLabel.BackgroundColor3 = Color3.new(1, 1, 1)
    TextLabel.BackgroundTransparency = 1
    TextLabel.Size = UDim2.new(1, 0, 1, 0)
    TextLabel.Text = label
    TextLabel.TextColor3 = Color3.new(1, 0, 0)
    TextLabel.TextScaled = false

    return BillboardGui
end

local function applyPickupESP(object, label, store)
    if object:IsA("TouchTransmitter") then
        local parent = object.Parent
        if parent and not parent:FindFirstChild(esp_title) then
            store[parent] = makePickupBillboard(parent, label)
        end
    end
end

local function setPickupESP(name, label, enabled)
    local store = espStore[name]
    if not store then
        store = {}
        espStore[name] = store
    end

    if enabled then
        if espConnections[name] then
            espConnections[name]:Disconnect()
        end

        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("TouchTransmitter") and v.Parent and v.Parent.Name == name then
                applyPickupESP(v, label, store)
            end
        end

        espConnections[name] = Workspace.DescendantAdded:Connect(function(descendant)
            if descendant:IsA("TouchTransmitter") and descendant.Parent and descendant.Parent.Name == name then
                applyPickupESP(descendant, label, store)
            end
        end)
    else
        if espConnections[name] then
            espConnections[name]:Disconnect()
            espConnections[name] = nil
        end
        for parent, espElement in pairs(store) do
            if espElement then
                espElement:Destroy()
            end
        end
        espStore[name] = {}
    end
end

local ESPOptionsBox = VisualsTab:AddRightGroupbox("ESP Options", "scan")

ESPOptionsBox:AddToggle("AmmoBoxESP", {
    Text = "Ammo Box ESP",
    Tooltip = "Shows a billboard over Ammo Boxes",
    Default = false,
    Callback = function(enabled)
        setPickupESP("DeadAmmo", "Ammo Box", enabled)
    end,
})

ESPOptionsBox:AddToggle("HPJugESP", {
    Text = "HP Jug ESP",
    Tooltip = "Shows a billboard over HP Jugs",
    Default = false,
    Callback = function(enabled)
        setPickupESP("DeadHP", "HP Jar", enabled)
    end,
})

-- =========================================================
-- Settings
-- =========================================================
local SettingsTab = Window:AddTab("Settings", "settings", "Performance, server and configs")

local antiLagMaterials = {}
local fpsMaterials = {}
local fpsDecalTransparency = {}
local fpsParticleLifetime = {}
local fpsExplosionData = {}
local fpsEnabledState = {}
local fpsMeshTextures = {}
local originalEffects = {}

local originalLightingSettings = {
    GlobalShadows = Lighting.GlobalShadows,
    FogEnd = Lighting.FogEnd,
    Brightness = Lighting.Brightness,
}
local originalTerrainSettings = {
    WaterWaveSize = Workspace.Terrain.WaterWaveSize,
    WaterWaveSpeed = Workspace.Terrain.WaterWaveSpeed,
    WaterReflectance = Workspace.Terrain.WaterReflectance,
    WaterTransparency = Workspace.Terrain.WaterTransparency,
}

local PerformanceBox = SettingsTab:AddLeftGroupbox("Performance", "gauge")

PerformanceBox:AddToggle("AntiLag", {
    Text = "Anti Lag",
    Tooltip = "SmoothPlastic on every part outside characters",
    Default = false,
    Callback = function(state)
        if state then
            for _, part in ipairs(Workspace:GetDescendants()) do
                if part:IsA("BasePart") and not (part.Parent and part.Parent:FindFirstChild("Humanoid")) then
                    if antiLagMaterials[part] == nil then
                        antiLagMaterials[part] = part.Material
                    end
                    part.Material = Enum.Material.SmoothPlastic
                end
            end
        else
            for part, material in pairs(antiLagMaterials) do
                if part and part.Parent and part:IsA("BasePart") then
                    part.Material = material
                end
            end
            table.clear(antiLagMaterials)
        end
    end,
})

PerformanceBox:AddToggle("FPSBoost", {
    Text = "FPS Boost",
    Tooltip = "Lower quality, no shadows and no effects",
    Default = false,
    Callback = function(state)
        local terrain = Workspace.Terrain
        if state then
            originalTerrainSettings.WaterWaveSize = terrain.WaterWaveSize
            originalTerrainSettings.WaterWaveSpeed = terrain.WaterWaveSpeed
            originalTerrainSettings.WaterReflectance = terrain.WaterReflectance
            originalTerrainSettings.WaterTransparency = terrain.WaterTransparency

            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            Lighting.Brightness = 0
            pcall(function()
                settings().Rendering.QualityLevel = "Level01"
            end)

            for _, v in pairs(game:GetDescendants()) do
                if v:IsA("Part") or v:IsA("UnionOperation") or v:IsA("CornerWedgePart") or v:IsA("TrussPart") then
                    if fpsMaterials[v] == nil then
                        fpsMaterials[v] = v.Material
                    end
                    v.Material = Enum.Material.Plastic
                    v.Reflectance = 0
                elseif v:IsA("Decal") or v:IsA("Texture") then
                    if fpsDecalTransparency[v] == nil then
                        fpsDecalTransparency[v] = v.Transparency
                    end
                    v.Transparency = 1
                elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                    if fpsParticleLifetime[v] == nil then
                        fpsParticleLifetime[v] = v.Lifetime
                    end
                    v.Lifetime = NumberRange.new(0)
                elseif v:IsA("Explosion") then
                    fpsExplosionData[v] = { BlastPressure = v.BlastPressure, BlastRadius = v.BlastRadius }
                    v.BlastPressure = 1
                    v.BlastRadius = 1
                elseif v:IsA("Fire") or v:IsA("SpotLight") or v:IsA("Smoke") then
                    fpsEnabledState[v] = v.Enabled
                    v.Enabled = false
                elseif v:IsA("MeshPart") then
                    if fpsMaterials[v] == nil then
                        fpsMaterials[v] = v.Material
                    end
                    v.Material = Enum.Material.Plastic
                    v.Reflectance = 0
                    if fpsMeshTextures[v] == nil then
                        fpsMeshTextures[v] = v.TextureID
                    end
                    pcall(function()
                        v.TextureID = "rbxassetid://10385902758728957"
                    end)
                end
            end

            for _, e in pairs(Lighting:GetChildren()) do
                if e:IsA("BlurEffect") or e:IsA("SunRaysEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("BloomEffect") or e:IsA("DepthOfFieldEffect") then
                    if originalEffects[e] == nil then
                        originalEffects[e] = e.Enabled
                    end
                    e.Enabled = false
                end
            end
        else
            terrain.WaterWaveSize = originalTerrainSettings.WaterWaveSize
            terrain.WaterWaveSpeed = originalTerrainSettings.WaterWaveSpeed
            terrain.WaterReflectance = originalTerrainSettings.WaterReflectance
            terrain.WaterTransparency = originalTerrainSettings.WaterTransparency

            Lighting.GlobalShadows = originalLightingSettings.GlobalShadows
            Lighting.FogEnd = originalLightingSettings.FogEnd
            Lighting.Brightness = originalLightingSettings.Brightness
            pcall(function()
                settings().Rendering.QualityLevel = "Automatic"
            end)

            for v, material in pairs(fpsMaterials) do
                if v and v.Parent and v:IsA("BasePart") then
                    v.Material = material
                end
            end
            table.clear(fpsMaterials)

            for v, transparency in pairs(fpsDecalTransparency) do
                if v and v.Parent then
                    v.Transparency = transparency
                end
            end
            table.clear(fpsDecalTransparency)

            for v, lifetime in pairs(fpsParticleLifetime) do
                if v and v.Parent then
                    v.Lifetime = lifetime
                end
            end
            table.clear(fpsParticleLifetime)

            for v, data in pairs(fpsExplosionData) do
                if v and v.Parent then
                    v.BlastPressure = data.BlastPressure
                    v.BlastRadius = data.BlastRadius
                end
            end
            table.clear(fpsExplosionData)

            for v, enabled in pairs(fpsEnabledState) do
                if v and v.Parent then
                    v.Enabled = enabled
                end
            end
            table.clear(fpsEnabledState)

            for v, texture in pairs(fpsMeshTextures) do
                if v and v.Parent then
                    pcall(function()
                        v.TextureID = texture
                    end)
                end
            end
            table.clear(fpsMeshTextures)

            for e, enabled in pairs(originalEffects) do
                if e then
                    e.Enabled = enabled
                end
            end
            table.clear(originalEffects)
        end
    end,
})

local fullBrightEnabled = false
local originalFullBright = {
    Ambient = Lighting.Ambient,
    ColorShift_Bottom = Lighting.ColorShift_Bottom,
    ColorShift_Top = Lighting.ColorShift_Top,
}

local function applyFullBright()
    if fullBrightEnabled then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.ColorShift_Bottom = Color3.new(1, 1, 1)
        Lighting.ColorShift_Top = Color3.new(1, 1, 1)
    else
        Lighting.Ambient = originalFullBright.Ambient
        Lighting.ColorShift_Bottom = originalFullBright.ColorShift_Bottom
        Lighting.ColorShift_Top = originalFullBright.ColorShift_Top
    end
end

Lighting.LightingChanged:Connect(function()
    if fullBrightEnabled then
        applyFullBright()
    end
end)

PerformanceBox:AddToggle("FullBright", {
    Text = "Full Bright",
    Tooltip = "Makes the map fully lit",
    Default = false,
    Callback = function(enabled)
        fullBrightEnabled = enabled
        applyFullBright()
    end,
})

-- Server
local ServerBox = SettingsTab:AddRightGroupbox("Server", "server")

local function serverHop()
    local placeID = game.PlaceId
    local allIDs = {}
    local foundAnything = ""
    local actualHour = os.date("!*t").hour

    local file = pcall(function()
        allIDs = game:GetService("HttpService"):JSONDecode(readfile("NotSameServers.json"))
    end)

    if not file then
        table.insert(allIDs, actualHour)
        writefile("NotSameServers.json", game:GetService("HttpService"):JSONEncode(allIDs))
    end

    local function teleportReturner()
        local site
        if foundAnything == "" then
            site = game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeID .. "/servers/Public?sortOrder=Asc&limit=100"))
        else
            site = game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeID .. "/servers/Public?sortOrder=Asc&limit=100&cursor=" .. foundAnything))
        end

        local serverID = ""
        if site.nextPageCursor and site.nextPageCursor ~= "null" and site.nextPageCursor ~= nil then
            foundAnything = site.nextPageCursor
        end

        local num = 0
        for _, v in pairs(site.data) do
            local possible = true
            serverID = tostring(v.id)

            if tonumber(v.maxPlayers) > tonumber(v.playing) then
                for _, existing in pairs(allIDs) do
                    if num ~= 0 then
                        if serverID == tostring(existing) then
                            possible = false
                        end
                    else
                        if tonumber(actualHour) ~= tonumber(existing) then
                            pcall(function()
                                delfile("NotSameServers.json")
                                allIDs = {}
                                table.insert(allIDs, actualHour)
                            end)
                        end
                    end
                    num = num + 1
                end

                if possible == true then
                    table.insert(allIDs, serverID)
                    task.wait()
                    pcall(function()
                        writefile("NotSameServers.json", game:GetService("HttpService"):JSONEncode(allIDs))
                        task.wait()
                        game:GetService("TeleportService"):TeleportToPlaceInstance(placeID, serverID, LocalPlayer)
                    end)
                    task.wait(4)
                end
            end
        end
    end

    task.spawn(function()
        while task.wait() do
            pcall(function()
                teleportReturner()
                if foundAnything ~= "" then
                    teleportReturner()
                end
            end)
        end
    end)
end

ServerBox:AddButton({
    Text = "Server Hop",
    Func = serverHop,
})

ServerBox:AddButton({
    Text = "Rejoin Server",
    Func = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end,
})

-- Keybind
local KeybindBox = SettingsTab:AddRightGroupbox("Keybind", "keyboard")
KeybindBox:AddMenuKey("Toggle UI key")

-- Themes & saving
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("KovariteArsenal")
SaveManager:SetFolder("KovariteArsenal/arsenal")
SaveManager:BuildConfigSection(SettingsTab)
ThemeManager:ApplyToTab(SettingsTab)
SaveManager:LoadAutoloadConfig()

-- =========================================================
-- Credits
-- =========================================================
local CreditTab = Window:AddTab("Credits", "info", "Team and links")
local CreditBox = CreditTab:AddLeftGroupbox("Credits", "heart")

CreditBox:AddLabel("Script Developed by: Kovari", true)

CreditBox:AddDropdown("CreditDeveloper", {
    Text = "Developer",
    Tooltip = "Dev",
    Values = { "Peliy11", "Kovari", "ChefaoBR" },
    Default = "YellowGreg",
    Callback = function(currentDeveloper)
        local creations = {
            Peliy11 = "Owner",
        }
        print(currentDeveloper .. " created " .. tostring(creations[currentDeveloper]))
    end,
})

CreditBox:AddLabel("UI Framework: Kovarite UI 3 (by Peliy11)", true)

CreditBox:AddButton({
    Text = "Copy Discord Link",
    Func = function()
        pcall(function()
            setclipboard("https://discord.gg/NT3DU2Y5UZ")
        end)
        Library:Success("Copied", "Discord invite link copied to your clipboard.")
    end,
})

local CreditRightBox = CreditTab:AddRightGroupbox("Kovarite UI", "palette")
CreditRightBox:AddLabel("Kovarite UI 3 - Obsidian-compatible Roblox UI library by Peliy11", true)
CreditRightBox:AddButton({
    Text = "Copy Library Link",
    Func = function()
        pcall(function()
            setclipboard("https://github.com/Peliy11/Kovarite-Ui-Lib")
        end)
        Library:Success("Copied", "Kovarite UI repository link copied.")
    end,
})

