if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TsumCleanGui"
Gui.Parent = game:GetService("CoreGui")
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 230, 0, 35)
Frame.Position = UDim2.new(0.1, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
Frame.BackgroundTransparency = 0.2
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true 
Frame.ZIndex = 5
Frame.Parent = Gui

local Corner = Instance.new("UICorner", Frame)
Corner.CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, -40, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "   PHANTOM ESP"
Title.TextColor3 = Color3.fromRGB(190, 180, 230)
Title.Font = Enum.Font.Code
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 6

local ESP_Cache = {}
local Config = { Master = false, Legendary = false, Epic = false, Rare = false, Common = false, Outlines = false }

local function getRarity(obj)
    local content = string.lower(obj.Name)
    for _, child in pairs(obj:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("StringValue") then 
            content = content .. " " .. string.lower(child.Value or child.Text) 
        end
    end
    if string.find(content, "legend") or string.find(content, "легенд") then return "Legendary", Color3.fromRGB(255, 180, 0), "[LEGENDARY]" end
    if string.find(content, "epic") or string.find(content, "эпик") then return "Epic", Color3.fromRGB(180, 70, 255), "[EPIC]" end
    if string.find(content, "rare") or string.find(content, "редк") then return "Rare", Color3.fromRGB(0, 160, 255), "[RARE]" end
    if string.find(content, "common") or string.find(content, "обыч") then return "Common", Color3.fromRGB(200, 200, 200), "[COMMON]" end
    return "Common", Color3.fromRGB(255, 255, 255), "[ITEM]" -- Если редкость не найдена, ставим дефолт, чтобы не ломать ESP
end

local function applyESP(obj)
    if ESP_Cache[obj] then return end
    
    -- Игнорируем самого игрока
    if game.Players.LocalPlayer.Character and obj:IsDescendantOf(game.Players.LocalPlayer.Character) then return end
    if obj:IsA("Frame") or obj:IsA("ScreenGui") or obj:IsA("UIStroke") then return end

    local target = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
    if not target or target.Name == "HumanoidRootPart" then return end

    local rarity, color, prefix = getRarity(obj)

    local bGui = Instance.new("BillboardGui")
    bGui.AlwaysOnTop = true
    bGui.Size = UDim2.new(0, 200, 0, 50)
    bGui.StudsOffset = Vector3.new(0, 3, 0)
    bGui.MaxDistance = math.huge
    bGui.Adornee = target
    bGui.Enabled = (Config.Master and Config[rarity])
    
    local txt = Instance.new("TextLabel", bGui)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = prefix .. "\n" .. obj.Name
    txt.TextColor3 = color
    txt.TextStrokeTransparency = 0.2
    txt.TextStrokeColor3 = Color3.new(0,0,0)
    txt.Font = Enum.Font.Code
    txt.TextSize = 13
    
    bGui.Parent = target

    local hl = Instance.new("Highlight")
    hl.FillColor = color
    hl.FillTransparency = 0.7
    hl.OutlineColor = color
    hl.OutlineTransparency = 0.2
    hl.Adornee = obj
    hl.Enabled = (Config.Master and Config[rarity] and Config.Outlines)
    hl.Parent = target
    
    ESP_Cache[obj] = {Gui = bGui, Highlight = hl, Rarity = rarity}
end

local function refreshAll()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then 
            applyESP(obj) 
        end
    end
end

local ButtonContainer = Instance.new("Frame", Frame)
ButtonContainer.Size = UDim2.new(1, 0, 0, 240)
ButtonContainer.Position = UDim2.new(0, 0, 0, 35)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Visible = false
ButtonContainer.ZIndex = 7

local buttonY = 5
local function createToggle(name, configKey, activeGlowColor)
    local btn = Instance.new("TextButton", ButtonContainer)
    btn.Size = UDim2.new(0, 210, 0, 26)
    btn.Position = UDim2.new(0, 10, 0, buttonY)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    btn.Text = name .. " [OFF]"
    btn.TextColor3 = Color3.fromRGB(140, 140, 160)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.ZIndex = 8
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            btn.BackgroundColor3 = activeGlowColor
            btn.Text = name .. " [ON]"
            btn.TextColor3 = Color3.new(1,1,1)
        else
            btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
            btn.Text = name .. " [OFF]"
            btn.TextColor3 = Color3.fromRGB(140, 140, 160)
        end
        for _, d in pairs(ESP_Cache) do
            local isVisible = (Config.Master and Config[d.Rarity])
            if d.Gui then d.Gui.Enabled = isVisible end
            if d.Highlight then d.Highlight.Enabled = (isVisible and Config.Outlines) end
        end
    end)
    buttonY = buttonY + 30
end

createToggle("MASTER MATRIX", "Master", Color3.fromRGB(0, 200, 120))
createToggle("LEGENDARY ITEMS", "Legendary", Color3.fromRGB(255, 160, 0))
createToggle("EPIC ITEMS", "Epic", Color3.fromRGB(150, 50, 230))
createToggle("RARE ITEMS", "Rare", Color3.fromRGB(0, 140, 255))
createToggle("COMMON ITEMS", "Common", Color3.fromRGB(160, 160, 170))
createToggle("SHOW OUTLINES", "Outlines", Color3.fromRGB(230, 50, 100))

local RefBtn = Instance.new("TextButton", ButtonContainer)
RefBtn.Size = UDim2.new(0, 210, 0, 28)
RefBtn.Position = UDim2.new(0, 10, 0, buttonY)
RefBtn.BackgroundColor3 = Color3.fromRGB(40, 35, 55)
RefBtn.Text = "REFRESH SCAN"
RefBtn.TextColor3 = Color3.fromRGB(220, 210, 255)
RefBtn.Font = Enum.Font.Code
RefBtn.TextSize = 12
RefBtn.ZIndex = 8
Instance.new("UICorner", RefBtn).CornerRadius = UDim.new(0, 5)

RefBtn.MouseButton1Click:Connect(function()
    refreshAll()
end)

local MinBtn = Instance.new("TextButton", Frame)
MinBtn.Size = UDim2.new(0, 35, 0, 35)
MinBtn.Position = UDim2.new(1, -35, 0, 0)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "v"
MinBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
MinBtn.Font = Enum.Font.Code
MinBtn.TextSize = 16
MinBtn.ZIndex = 10

local collapsed = true
MinBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        ButtonContainer.Visible = false 
        Frame.Size = UDim2.new(0, 230, 0, 35)
        MinBtn.Text = "v"
    else
        Frame.Size = UDim2.new(0, 230, 0, 280)
        ButtonContainer.Visible = true 
        MinBtn.Text = "^"
    end
end)

workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Model") or obj:IsA("BasePart") then
        task.wait(0.2)
        applyESP(obj)
    end
end)

task.spawn(refreshAll)
