-- LocalScript (StarterPlayerScripts)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================
-- CONFIG / SAVE SYSTEM
-- ============================================================
local CONFIG_FOLDER = "MyHackConfigs"
local CONFIG_PATH = CONFIG_FOLDER .. "/" .. tostring(player.UserId) .. ".json"

local DEFAULT_CONFIG = {
    densityEnabled = false,
    densityValue = 3,
    speedEnabled = false,
    speedValue = 140,
}

local config = {}
for k, v in pairs(DEFAULT_CONFIG) do config[k] = v end

local function loadConfig()
    if not (isfile and readfile) then return end
    local ok, data = pcall(function()
        if isfile(CONFIG_PATH) then
            return HttpService:JSONDecode(readfile(CONFIG_PATH))
        end
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(DEFAULT_CONFIG) do
            local val = data[k]
            if type(val) == type(v) then
                config[k] = val
            end
        end
    end
end

local function saveConfig()
    if not (writefile and makefolder) then return end
    pcall(function()
        if isfolder and not isfolder(CONFIG_FOLDER) then
            makefolder(CONFIG_FOLDER)
        end
        writefile(CONFIG_PATH, HttpService:JSONEncode(config))
    end)
end

loadConfig()

-- ============================================================
-- DENSITY
-- ============================================================
local function applyDensity(character)
    if not config.densityEnabled then return end
    character:WaitForChild("Humanoid")
    character:WaitForChild("HumanoidRootPart")
    task.wait(0.5)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            local cur = part.CurrentPhysicalProperties
            part.CustomPhysicalProperties = PhysicalProperties.new(
                config.densityValue,
                cur and cur.Friction or 0.3,
                cur and cur.Elasticity or 0.5,
                1, 1
            )
        end
    end
end

-- ============================================================
-- WALKSPEED
-- ============================================================
local speedConns = {}

local function lockWalkSpeed(character)
    local humanoid = character:WaitForChild("Humanoid")
    if speedConns[humanoid] then
        speedConns[humanoid]:Disconnect()
        speedConns[humanoid] = nil
    end
    if not config.speedEnabled then return end
    humanoid.WalkSpeed = config.speedValue
    speedConns[humanoid] = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if config.speedEnabled and humanoid.WalkSpeed ~= config.speedValue then
            humanoid.WalkSpeed = config.speedValue
        end
    end)
end

-- ============================================================
-- GUI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HackGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 260, 0, 320)
main.Position = UDim2.new(0, 20, 0, 20)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
main.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(160, 60, 255)
stroke.Thickness = 2
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 0, 32)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Config Panel"
title.TextColor3 = Color3.fromRGB(220, 200, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

-- Content container so we can hide/show everything below the title
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, 0, 1, -32)
content.Position = UDim2.new(0, 0, 0, 32)
content.BackgroundTransparency = 1
content.Parent = main

-- Minimize button
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 22)
minBtn.Position = UDim2.new(1, -64, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
minBtn.BorderSizePixel = 0
minBtn.Text = "–"
minBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.AutoButtonColor = false
minBtn.Parent = main
local mbc = Instance.new("UICorner")
mbc.CornerRadius = UDim.new(0, 4)
mbc.Parent = minBtn

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        main.Size = UDim2.new(0, 260, 0, 32)
        minBtn.Text = "+"
    else
        main.Size = UDim2.new(0, 260, 0, 320)
        minBtn.Text = "–"
    end
end)

-- ============================================================
-- Switch row
-- ============================================================
local function makeSwitchRow(parent, labelText, yPos, getState, setState)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -20, 0, 36)
    row.Position = UDim2.new(0, 10, 0, yPos)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 150, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local switchBg = Instance.new("Frame")
    switchBg.Size = UDim2.new(0, 50, 0, 26)
    switchBg.Position = UDim2.new(1, -50, 0.5, -13)
    switchBg.BackgroundColor3 = getState() and Color3.fromRGB(160, 60, 255) or Color3.fromRGB(70, 70, 80)
    switchBg.BorderSizePixel = 0
    switchBg.Parent = row
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(1, 0)
    sc.Parent = switchBg

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = getState() and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 4, 0.5, -10)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = switchBg
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = switchBg

    local state = getState()

    local function refresh()
        TweenService:Create(switchBg, TweenInfo.new(0.15), {
            BackgroundColor3 = state and Color3.fromRGB(160, 60, 255) or Color3.fromRGB(70, 70, 80)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 4, 0.5, -10)
        }):Play()
    end

    btn.MouseButton1Click:Connect(function()
        state = not state
        setState(state)
        refresh()
        saveConfig()
    end)

    return row
end

-- ============================================================
-- Slider row (with step support + drag that doesn't fire on panel drag)
-- ============================================================
local function makeSliderRow(parent, labelText, yPos, minVal, maxVal, step, getValue, setValue)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -20, 0, 56)
    row.Position = UDim2.new(0, 10, 0, yPos)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = labelText .. ": " .. tostring(getValue())
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, 0, 0, 8)
    barBg.Position = UDim2.new(0, 0, 0, 32)
    barBg.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    barBg.BorderSizePixel = 0
    barBg.Parent = row
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(1, 0)
    bc.Parent = barBg

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(160, 60, 255)
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new((getValue() - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.Parent = barBg
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(1, 0)
    fc.Parent = fill

    local knobBtn = Instance.new("TextButton")
    knobBtn.Size = UDim2.new(0, 16, 0, 16)
    knobBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    knobBtn.Position = UDim2.new((getValue() - minVal) / (maxVal - minVal), 0, 0.5, 0)
    knobBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knobBtn.BorderSizePixel = 0
    knobBtn.Text = ""
    knobBtn.AutoButtonColor = false
    knobBtn.Parent = barBg
    local kc2 = Instance.new("UICorner")
    kc2.CornerRadius = UDim.new(1, 0)
    kc2.Parent = knobBtn

    local dragging = false

    local function setFromX(x)
        local rel = math.clamp((x - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
        local raw = minVal + rel * (maxVal - minVal)
        local val = math.floor(raw / step + 0.5) * step
        val = math.clamp(val, minVal, maxVal)
        -- round to avoid floating point ugliness
        val = tonumber(string.format("%.2f", val))
        setValue(val)
        label.Text = labelText .. ": " .. tostring(val)
        local t = (val - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(t, 0, 1, 0)
        knobBtn.Position = UDim2.new(t, 0, 0.5, 0)
    end

    knobBtn.MouseButton1Down:Connect(function()
        dragging = true
    end)
    barBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging then
                dragging = false
                saveConfig()
            end
        end
    end)

    return row
end

-- ============================================================
-- BUILD CONTENT
-- ============================================================
makeSwitchRow(content, "Density Enabled", 8,
    function() return config.densityEnabled end,
    function(v)
        config.densityEnabled = v
        if v and player.Character then applyDensity(player.Character) end
    end
)

makeSliderRow(content, "Density", 48, 0.5, 3, 0.1,
    function() return config.densityValue end,
    function(v)
        config.densityValue = v
        if config.densityEnabled and player.Character then applyDensity(player.Character) end
    end
)

makeSwitchRow(content, "Speed Enabled", 112,
    function() return config.speedEnabled end,
    function(v)
        config.speedEnabled = v
        if v and player.Character then lockWalkSpeed(player.Character) end
    end
)

makeSliderRow(content, "WalkSpeed", 152, 90, 150, 1,
    function() return config.speedValue end,
    function(v)
        config.speedValue = v
        if config.speedEnabled and player.Character then
            local h = player.Character:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = v end
        end
    end
)

-- ============================================================
-- CHARACTER HOOKS
-- ============================================================
local function onCharacter(character)
    if config.densityEnabled then
        task.spawn(applyDensity, character)
    end
    if config.speedEnabled then
        lockWalkSpeed(character)
    end
end

if player.Character then onCharacter(player.Character) end
player.CharacterAdded:Connect(onCharacter)

game:BindToClose(saveConfig)
player.OnTeleport:Connect(saveConfig)
