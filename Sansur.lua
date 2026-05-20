local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local workspace = game:GetService("Workspace")

-- Variables control
local espEnabled = false
local aimbotEnabled = false
local autoShootEnabled = false

local espBoxes = {}
local tool = nil
local damage = 30
local fireRate = 0.2
local range = 300
local lastShot = 0

-- Crear GUI
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "DuelScriptMenu"

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 220, 0, 170)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local espButton = Instance.new("TextButton", frame)
espButton.Size = UDim2.new(1, -20, 0, 50)
espButton.Position = UDim2.new(0, 10, 0, 10)
espButton.Text = "Activar ESP"
espButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
espButton.TextColor3 = Color3.new(1, 1, 1)
espButton.Font = Enum.Font.SourceSansBold
espButton.TextSize = 18

local aimbotButton = Instance.new("TextButton", frame)
aimbotButton.Size = UDim2.new(1, -20, 0, 50)
aimbotButton.Position = UDim2.new(0, 10, 0, 70)
aimbotButton.Text = "Activar Aimbot"
aimbotButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
aimbotButton.TextColor3 = Color3.new(1, 1, 1)
aimbotButton.Font = Enum.Font.SourceSansBold
aimbotButton.TextSize = 18

local autoShootButton = Instance.new("TextButton", frame)
autoShootButton.Size = UDim2.new(1, -20, 0, 50)
autoShootButton.Position = UDim2.new(0, 10, 0, 130)
autoShootButton.Text = "Activar Auto Shoot"
autoShootButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
autoShootButton.TextColor3 = Color3.new(1, 1, 1)
autoShootButton.Font = Enum.Font.SourceSansBold
autoShootButton.TextSize = 18

-- ESP functions
local function createESP(character)
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    if espBoxes[character] then return end

    local box = Instance.new("BoxHandleAdornment")
    box.Adornee = rootPart
    box.Size = Vector3.new(6, 8, 6) -- Hitbox ampliada
    box.Transparency = 0.6
    box.Color3 = Color3.new(0, 1, 0)
    box.AlwaysOnTop = true
    box.ZIndex = 10
    box.Parent = rootPart

    espBoxes[character] = box
end

local function removeESP(character)
    if espBoxes[character] then
        espBoxes[character]:Destroy()
        espBoxes[character] = nil
    end
end

local function toggleESP(state)
    espEnabled = state
    if espEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character and p ~= player then
                createESP(p.Character)
            end
        end
        Players.PlayerAdded:Connect(function(p)
            p.CharacterAdded:Connect(function(char)
                if espEnabled then createESP(char) end
            end)
        end)
        Players.PlayerRemoving:Connect(function(p)
            if p.Character then removeESP(p.Character) end
        end)
    else
        for char, box in pairs(espBoxes) do
            box:Destroy()
        end
        espBoxes = {}
    end
end

-- Aimbot function (aims at closest enemy HumanoidRootPart)
local function getClosestEnemy()
    local closestDistance = math.huge
    local closestTarget = nil
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local distance = (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestTarget = root
                end
            end
        end
    end
    return closestTarget
end

-- Update tool reference
local function updateTool()
    tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
end

-- Raycast shoot function
local function raycastShoot(targetPos)
    if not tool or not tool:FindFirstChild("Handle") then return end
    local origin = tool.Handle.Position
    local direction = (targetPos - origin).Unit * range

    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {player.Character}
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

    local result = workspace:Raycast(origin, direction, raycastParams)
    if result and result.Instance then
        local character = result.Instance:FindFirstAncestorOfClass("Model")
        if character and character ~= player.Character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                humanoid:TakeDamage(damage)
            end
        end
    end
end

-- Auto shoot loop
RunService.Heartbeat:Connect(function()
    updateTool()
    if autoShootEnabled and tool then
        local currentTime = tick()
        if currentTime - lastShot >= fireRate then
            local targetPos
            if aimbotEnabled then
                local targetRoot = getClosestEnemy()
                if targetRoot then
                    targetPos = targetRoot.Position
                    mouse.Hit = CFrame.new(targetPos)
                end
            else
                targetPos = mouse.Hit.p
            end
            if targetPos then
                raycastShoot(targetPos)
                lastShot = currentTime
            end
        end
    end
end)

-- Button events
espButton.MouseButton1Click:Connect(function()
    toggleESP(not espEnabled)
    espButton.Text = espEnabled and "Desactivar ESP" or "Activar ESP"
end)

aimbotButton.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    aimbotButton.Text = aimbotEnabled and "Desactivar Aimbot" or "Activar Aimbot"
end)

autoShootButton.MouseButton1Click:Connect(function()
    autoShootEnabled = not autoShootEnabled
    autoShootButton.Text = autoShootEnabled and "Desactivar Auto Shoot" or "Activar Auto Shoot"
end)

-- Update tool when character changes
player.CharacterAdded:Connect(function(char)
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            tool = child
        end
    end)
end)
