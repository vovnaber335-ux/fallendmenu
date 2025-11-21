-- Fallen Hub - Premium Roblox UI
-- Created with ❤️ by Fallen Hub

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- HeadBox Variables
getgenv().HBE = false -- HBE Variable, use this to control whether the hitboxes are active or not.
local HEAD_HITBOX_SIZE = Vector3.new(5,5,5) -- Kafa hitbox boyutu
local HEAD_HITBOX_COLOUR = Color3.fromRGB(255,0,0) -- Kafa hitbox rengi (RGB)
local HEAD_HITBOX_TRANSPARENCY = 0.7 -- Kafa hitbox opaklığı
local HITBOX_SIZE = Vector3.new(15,15,15) -- Default size. You can let the user choose with a slider.
local HITBOX_COLOUR = Color3.fromRGB(255,0,0) -- Default colour (RGB)
local HITBOX_TRANSPARENCY = 0.5 -- Default transparency

-- Hitbox part'larını saklamak için tablo
local hitboxParts = {}

-- Inf Stamina değişkenleri
local InfStaminaEnabled = false
local InfStaminaConnection = nil

local function GetCharParent()
    local charParent
    repeat wait() until player.Character
    for _, char in pairs(workspace:GetDescendants()) do
        if string.find(char.Name, player.Name) and char:FindFirstChild("Humanoid") then
            charParent = char.Parent
            break
        end
    end
    return charParent
end

local CHAR_PARENT = GetCharParent()

-- Inf Stamina fonksiyonu
local function UpdateStaminaValues()
    if not InfStaminaEnabled then return end
    
    -- AnonimEndeR karakteri için
    local anonimEnder = workspace:FindFirstChild("AnonimEndeR")
    if anonimEnder and anonimEnder:FindFirstChild("CharacterData") then
        local characterData = anonimEnder.CharacterData
        if characterData:FindFirstChild("MaxStamina") then
            characterData.MaxStamina.Value = 99999
        end
        if characterData:FindFirstChild("Stamina") then
            characterData.Stamina.Value = 99999
        end
    end
    
    -- RoboElif karakteri için
    local roboElif = workspace:FindFirstChild("RoboElif")
    if roboElif and roboElif:FindFirstChild("CharacterData") then
        local characterData = roboElif.CharacterData
        if characterData:FindFirstChild("MaxStamina") then
            characterData.MaxStamina.Value = 99999
        end
        if characterData:FindFirstChild("Stamina") then
            characterData.Stamina.Value = 99999
        end
    end
end

local function StartInfStamina()
    if InfStaminaConnection then
        InfStaminaConnection:Disconnect()
    end
    
    InfStaminaEnabled = true
    -- Hemen bir kere çalıştır
    UpdateStaminaValues()
    
    -- Her 5 saniyede bir çalıştır
    InfStaminaConnection = RunService.Heartbeat:Connect(function()
        wait(5) -- 5 saniye bekle
        UpdateStaminaValues()
    end)
end

local function StopInfStamina()
    InfStaminaEnabled = false
    if InfStaminaConnection then
        InfStaminaConnection:Disconnect()
        InfStaminaConnection = nil
    end
end

-- HeadBox Functions
local function CreateHitboxPart(head)
    local hitbox = Instance.new("Part")
    hitbox.Name = "HeadHitbox"
    hitbox.Size = HEAD_HITBOX_SIZE
    hitbox.Color = HEAD_HITBOX_COLOUR
    hitbox.Material = Enum.Material.Neon
    hitbox.Transparency = HEAD_HITBOX_TRANSPARENCY
    hitbox.CanCollide = false
    hitbox.Anchored = false
    hitbox.CastShadow = false
    
    -- Weld ile kafaya bağla
    local weld = Instance.new("Weld")
    weld.Part0 = head
    weld.Part1 = hitbox
    weld.C0 = CFrame.new(0, 0, 0) -- Aynı pozisyon
    weld.Parent = hitbox
    
    hitbox.Parent = head.Parent
    return hitbox
end

local function AssignHitboxes(player)
    if player == Players.LocalPlayer then return end

    local hitbox_connection
    hitbox_connection = RunService.RenderStepped:Connect(function()
        local char = workspace:FindFirstChild(player.Name)
        if getgenv().HBE then
            if char and char:FindFirstChild("Head") then
                local head = char.Head
                
                -- Hitbox part'ı yoksa oluştur
                if not hitboxParts[player.Name] then
                    hitboxParts[player.Name] = CreateHitboxPart(head)
                end
                
                local hitbox = hitboxParts[player.Name]
                
                -- Hitbox'ı güncelle
                hitbox.Size = HEAD_HITBOX_SIZE
                hitbox.Color = HEAD_HITBOX_COLOUR
                hitbox.Transparency = HEAD_HITBOX_TRANSPARENCY
                
                -- Gerçek kafayı normal boyutta ve görünmez yap
                head.Size = Vector3.new(1,1,1) -- Normal kafa boyutu
                head.Transparency = 1 -- Görünmez
                
            elseif char and not char:FindFirstChild("Head") then
                -- If head doesn't exist but character does, remove hitbox
                if hitboxParts[player.Name] then
                    hitboxParts[player.Name]:Destroy()
                    hitboxParts[player.Name] = nil
                end
            end
        else
            -- HBE kapalıysa
            if char and char:FindFirstChild("Head") then
                local head = char.Head
                head.Transparency = 0 -- Görünür yap
                
                -- Hitbox part'ını temizle
                if hitboxParts[player.Name] then
                    hitboxParts[player.Name]:Destroy()
                    hitboxParts[player.Name] = nil
                end
            end
            if hitbox_connection then
                hitbox_connection:Disconnect()
            end
        end
    end)
    
    -- Store connection for cleanup
    player:SetAttribute("HitboxConnection", hitbox_connection)
end

local function AssignBodyHitboxes(player)
    if player == Players.LocalPlayer then return end

    local hitbox_connection
    hitbox_connection = RunService.RenderStepped:Connect(function()
        local char = workspace:FindFirstChild(player.Name)
        if getgenv().HBE then
            if char and char:FindFirstChild("HumanoidRootPart") and (char.HumanoidRootPart.Size ~= HITBOX_SIZE or char.HumanoidRootPart.Color ~= HITBOX_COLOUR) then
                char.HumanoidRootPart.Size = HITBOX_SIZE
                char.HumanoidRootPart.Color = HITBOX_COLOUR
                char.HumanoidRootPart.CanCollide = false
                char.HumanoidRootPart.Transparency = HITBOX_TRANSPARENCY
            end
        else
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.Size = Vector3.new(2,2,1)
                char.HumanoidRootPart.Transparency = 1
            end
            if hitbox_connection then
                hitbox_connection:Disconnect()
            end
        end
    end)
    
    -- Store connection for cleanup
    player:SetAttribute("BodyHitboxConnection", hitbox_connection)
end

local function UpdateAllHitboxes()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Players.LocalPlayer and player.Character then
            AssignHitboxes(player)
            AssignBodyHitboxes(player)
        end
    end
end

-- Oyuncu çıktığında hitbox'ı temizle
Players.PlayerRemoving:Connect(function(player)
    if hitboxParts[player.Name] then
        hitboxParts[player.Name]:Destroy()
        hitboxParts[player.Name] = nil
    end
    
    -- Clean up body hitbox connections
    local connection = player:GetAttribute("BodyHitboxConnection")
    if connection then
        connection:Disconnect()
        player:SetAttribute("BodyHitboxConnection", nil)
    end
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= Players.LocalPlayer then
        player.CharacterAdded:Connect(function(character)
            if getgenv().HBE then
                wait(1) -- Wait for character to fully load
                AssignHitboxes(player)
                AssignBodyHitboxes(player)
            end
        end)
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        if getgenv().HBE and player ~= Players.LocalPlayer then
            wait(1) -- Wait for character to fully load
            AssignHitboxes(player)
            AssignBodyHitboxes(player)
        end
    end)
end)

-- GUI'yi korumalı bölgeye yerleştirme
local FallenHub = Instance.new("ScreenGui")
if gethui then
    FallenHub.Parent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(FallenHub)
    FallenHub.Parent = CoreGui
else
    FallenHub.Parent = CoreGui
end

FallenHub.Name = "FallenHub"
FallenHub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Modern tasarım için renk paleti
local ColorPalette = {
    Background = Color3.fromRGB(28, 28, 36),
    Secondary = Color3.fromRGB(36, 36, 46),
    Accent = Color3.fromRGB(114, 137, 218),
    AccentHover = Color3.fromRGB(134, 157, 238),
    Text = Color3.fromRGB(240, 240, 240),
    TextSecondary = Color3.fromRGB(180, 180, 190),
    Success = Color3.fromRGB(87, 242, 135),
    Danger = Color3.fromRGB(242, 87, 87),
    Warning = Color3.fromRGB(242, 201, 87)
}

-- Ana GUI elementleri
local MainFrame = Instance.new("Frame")
local MainCorner = Instance.new("UICorner")
local MainShadow = Instance.new("ImageLabel")

local TopBar = Instance.new("Frame")
local TopBarCorner = Instance.new("UICorner")
local Title = Instance.new("TextLabel")
local CloseButton = Instance.new("TextButton")
local CloseButtonCorner = Instance.new("UICorner")

local TabButtonsFrame = Instance.new("Frame")
local TabContentFrame = Instance.new("Frame")
local TabContentCorner = Instance.new("UICorner")

-- Anlık Konum Gösterici
local LocationDisplay = Instance.new("TextLabel")
local LocationDisplayCorner = Instance.new("UICorner")
local LocationDisplayBackground = Instance.new("Frame")
local LocationDisplayBackgroundCorner = Instance.new("UICorner")

-- Gölge efekti
MainShadow.Name = "MainShadow"
MainShadow.Image = "rbxassetid://6015897843"
MainShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
MainShadow.ImageTransparency = 0.8
MainShadow.ScaleType = Enum.ScaleType.Slice
MainShadow.SliceCenter = Rect.new(49, 49, 450, 450)
MainShadow.Size = UDim2.new(1, 30, 1, 30)
MainShadow.Position = UDim2.new(0.5, -265, 0.5, -215)
MainShadow.BackgroundTransparency = 1
MainShadow.Parent = FallenHub

-- Ana frame
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 500, 0, 400)
MainFrame.Position = UDim2.new(0.5, -250, 0.5, -200)
MainFrame.BackgroundColor3 = ColorPalette.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = FallenHub

MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Üst bar
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = ColorPalette.Secondary
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

TopBarCorner.CornerRadius = UDim.new(0, 8)
TopBarCorner.Parent = TopBar

Title.Name = "Title"
Title.Size = UDim2.new(0, 200, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "🎮 Fallen Hub v2.2"
Title.TextColor3 = ColorPalette.Text
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Position = UDim2.new(0, 15, 0, 0)
Title.Parent = TopBar

-- Kapat butonu (X)
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0.5, -15)
CloseButton.BackgroundColor3 = ColorPalette.Danger
CloseButton.BorderSizePixel = 0
CloseButton.Text = "×"
CloseButton.TextColor3 = ColorPalette.Text
CloseButton.TextSize = 20
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TopBar

CloseButtonCorner.CornerRadius = UDim.new(0, 6)
CloseButtonCorner.Parent = CloseButton

-- Tab butonları frame
TabButtonsFrame.Name = "TabButtonsFrame"
TabButtonsFrame.Size = UDim2.new(0, 140, 0, 350)
TabButtonsFrame.Position = UDim2.new(0, 10, 0, 50)
TabButtonsFrame.BackgroundColor3 = ColorPalette.Secondary
TabButtonsFrame.BorderSizePixel = 0
TabButtonsFrame.Parent = MainFrame

local TabButtonsCorner = Instance.new("UICorner")
TabButtonsCorner.CornerRadius = UDim.new(0, 6)
TabButtonsCorner.Parent = TabButtonsFrame

-- Tab içerik frame
TabContentFrame.Name = "TabContentFrame"
TabContentFrame.Size = UDim2.new(1, -160, 1, -60)
TabContentFrame.Position = UDim2.new(0, 150, 0, 50)
TabContentFrame.BackgroundColor3 = ColorPalette.Secondary
TabContentFrame.BorderSizePixel = 0
TabContentFrame.ClipsDescendants = true
TabContentFrame.Parent = MainFrame

TabContentCorner.CornerRadius = UDim.new(0, 6)
TabContentCorner.Parent = TabContentFrame

-- Anlık Konum Gösterici (Sol üst köşede)
LocationDisplayBackground.Name = "LocationDisplayBackground"
LocationDisplayBackground.Size = UDim2.new(0, 200, 0, 60)
LocationDisplayBackground.Position = UDim2.new(0, 10, 0, 10)
LocationDisplayBackground.BackgroundColor3 = ColorPalette.Background
LocationDisplayBackground.BackgroundTransparency = 0.1
LocationDisplayBackground.BorderSizePixel = 0
LocationDisplayBackground.Parent = FallenHub

LocationDisplayBackgroundCorner.CornerRadius = UDim.new(0, 8)
LocationDisplayBackgroundCorner.Parent = LocationDisplayBackground

LocationDisplay.Name = "LocationDisplay"
LocationDisplay.Size = UDim2.new(1, -10, 1, -10)
LocationDisplay.Position = UDim2.new(0, 5, 0, 5)
LocationDisplay.BackgroundTransparency = 1
LocationDisplay.Text = "📍 Position:\nX: 0\nY: 0\nZ: 0"
LocationDisplay.TextColor3 = ColorPalette.Text
LocationDisplay.TextSize = 12
LocationDisplay.Font = Enum.Font.Gotham
LocationDisplay.TextXAlignment = Enum.TextXAlignment.Left
LocationDisplay.TextYAlignment = Enum.TextYAlignment.Top
LocationDisplay.Parent = LocationDisplayBackground

-- Konum güncelleme fonksiyonu
local function UpdateLocationDisplay()
    local character = player.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local position = character.HumanoidRootPart.Position
        LocationDisplay.Text = string.format("📍 Position:\nX: %.1f\nY: %.1f\nZ: %.1f", 
            position.X, position.Y, position.Z)
    else
        LocationDisplay.Text = "📍 Position:\nCharacter not found"
    end
end

-- Konum güncelleme döngüsü
local LocationUpdateConnection
LocationUpdateConnection = RunService.Heartbeat:Connect(function()
    UpdateLocationDisplay()
end)

-- Unload butonu işlevi
CloseButton.MouseButton1Click:Connect(function()
    if LocationUpdateConnection then
        LocationUpdateConnection:Disconnect()
    end
    if InfStaminaConnection then
        InfStaminaConnection:Disconnect()
    end
    FallenHub:Destroy()
end)

-- Buton hover efektleri
local function AddButtonHoverEffects(button)
    local originalColor = button.BackgroundColor3
    
    button.MouseEnter:Connect(function()
        if button.BackgroundColor3 ~= ColorPalette.Danger then
            button.BackgroundColor3 = ColorPalette.AccentHover
        end
    end)
    
    button.MouseLeave:Connect(function()
        if button.BackgroundColor3 ~= ColorPalette.Danger then
            button.BackgroundColor3 = originalColor
        end
    end)
end

AddButtonHoverEffects(CloseButton)

-- Insert tuşu ile gizleme/gösterme
local Visible = true
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.Insert then
        Visible = not Visible
        MainFrame.Visible = Visible
        MainShadow.Visible = Visible
    elseif input.KeyCode == Enum.KeyCode.V then
        -- V key to toggle HeadBox
        local newState = not getgenv().HBE
        getgenv().HBE = newState
        HeadBoxToggle.SetState(newState)
        if newState then
            UpdateAllHitboxes()
        else
            -- Disable all hitboxes
            for playerName, hitbox in pairs(hitboxParts) do
                if hitbox and hitbox.Parent then
                    local char = workspace:FindFirstChild(playerName)
                    if char and char:FindFirstChild("Head") then
                        char.Head.Transparency = 0 -- Görünür yap
                    end
                    hitbox:Destroy()
                end
            end
            hitboxParts = {}
            
            -- Disconnect all connections
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= Players.LocalPlayer then
                    local connection = player:GetAttribute("HitboxConnection")
                    if connection then
                        connection:Disconnect()
                        player:SetAttribute("HitboxConnection", nil)
                    end
                end
            end
        end
    end
end)

-- Tab yönetimi
local Tabs = {}
local CurrentTab = nil

local function CreateTab(tabName, icon)
    local TabButton = Instance.new("TextButton")
    local TabButtonCorner = Instance.new("UICorner")
    local TabContent = Instance.new("ScrollingFrame")
    local ContentLayout = Instance.new("UIListLayout")
    local TabIcon = Instance.new("TextLabel")
    
    TabButton.Name = tabName .. "TabButton"
    TabButton.Size = UDim2.new(1, -10, 0, 45)
    TabButton.Position = UDim2.new(0, 5, 0, 5 + ((#Tabs) * 50))
    TabButton.BackgroundColor3 = ColorPalette.Background
    TabButton.BorderSizePixel = 0
    TabButton.Text = ""
    TabButton.Parent = TabButtonsFrame
    
    TabButtonCorner.CornerRadius = UDim.new(0, 6)
    TabButtonCorner.Parent = TabButton
    
    -- Tab ikonu
    TabIcon.Name = "TabIcon"
    TabIcon.Size = UDim2.new(0, 20, 0, 20)
    TabIcon.Position = UDim2.new(0, 15, 0.5, -10)
    TabIcon.BackgroundTransparency = 1
    TabIcon.Text = icon or "⚡"
    TabIcon.TextColor3 = ColorPalette.TextSecondary
    TabIcon.TextSize = 14
    TabIcon.Font = Enum.Font.Gotham
    TabIcon.TextXAlignment = Enum.TextXAlignment.Left
    TabIcon.Parent = TabButton
    
    -- Tab metni
    local TabText = Instance.new("TextLabel")
    TabText.Size = UDim2.new(1, -40, 1, 0)
    TabText.Position = UDim2.new(0, 40, 0, 0)
    TabText.BackgroundTransparency = 1
    TabText.Text = tabName
    TabText.TextColor3 = ColorPalette.TextSecondary
    TabText.TextSize = 14
    TabText.Font = Enum.Font.GothamSemibold
    TabText.TextXAlignment = Enum.TextXAlignment.Left
    TabText.Parent = TabButton
    
    TabContent.Name = tabName .. "Content"
    TabContent.Size = UDim2.new(1, 0, 1, 0)
    TabContent.BackgroundTransparency = 1
    TabContent.BorderSizePixel = 0
    TabContent.ScrollBarThickness = 4
    TabContent.ScrollBarImageColor3 = ColorPalette.Accent
    TabContent.Visible = false
    TabContent.Parent = TabContentFrame
    
    ContentLayout.Parent = TabContent
    ContentLayout.Padding = UDim.new(0, 8)
    ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    
    local tab = {
        Button = TabButton,
        Content = TabContent,
        Name = tabName,
        Icon = TabIcon,
        Text = TabText
    }
    
    TabButton.MouseButton1Click:Connect(function()
        if CurrentTab then
            CurrentTab.Content.Visible = false
            CurrentTab.Button.BackgroundColor3 = ColorPalette.Background
            CurrentTab.Text.TextColor3 = ColorPalette.TextSecondary
            CurrentTab.Icon.TextColor3 = ColorPalette.TextSecondary
        end
        CurrentTab = tab
        tab.Content.Visible = true
        tab.Button.BackgroundColor3 = ColorPalette.Accent
        tab.Text.TextColor3 = ColorPalette.Text
        tab.Icon.TextColor3 = ColorPalette.Text
    end)
    
    AddButtonHoverEffects(TabButton)
    
    table.insert(Tabs, tab)
    
    return tab
end

-- UI Element Oluşturma Fonksiyonları
local function CreateSection(tab, sectionName, icon)
    local SectionFrame = Instance.new("Frame")
    local SectionCorner = Instance.new("UICorner")
    local SectionLabel = Instance.new("TextLabel")
    local SectionLayout = Instance.new("UIListLayout")
    
    SectionFrame.Size = UDim2.new(1, -10, 0, 0)
    SectionFrame.BackgroundColor3 = ColorPalette.Background
    SectionFrame.BorderSizePixel = 0
    SectionFrame.LayoutOrder = #tab.Content:GetChildren()
    SectionFrame.Parent = tab.Content
    
    SectionCorner.CornerRadius = UDim.new(0, 6)
    SectionCorner.Parent = SectionFrame
    
    SectionLabel.Size = UDim2.new(1, 0, 0, 35)
    SectionLabel.BackgroundColor3 = ColorPalette.Secondary
    SectionLabel.BorderSizePixel = 0
    SectionLabel.Text = "  " .. (icon or "📁") .. "  " .. sectionName
    SectionLabel.TextColor3 = ColorPalette.Text
    SectionLabel.TextSize = 14
    SectionLabel.TextXAlignment = Enum.TextXAlignment.Left
    SectionLabel.Font = Enum.Font.GothamSemibold
    SectionLabel.Parent = SectionFrame
    
    local SectionLabelCorner = Instance.new("UICorner")
    SectionLabelCorner.CornerRadius = UDim.new(0, 6)
    SectionLabelCorner.Parent = SectionLabel
    
    SectionLayout.Parent = SectionFrame
    SectionLayout.Padding = UDim.new(0, 5)
    
    SectionFrame.AutomaticSize = Enum.AutomaticSize.Y
    
    return SectionFrame
end

local function CreateButton(section, buttonText, callback, icon)
    local Button = Instance.new("TextButton")
    local ButtonCorner = Instance.new("UICorner")
    
    Button.Size = UDim2.new(1, -10, 0, 35)
    Button.Position = UDim2.new(0, 5, 0, 0)
    Button.BackgroundColor3 = ColorPalette.Secondary
    Button.BorderSizePixel = 0
    Button.Text = (icon or "⚡") .. "  " .. buttonText
    Button.TextColor3 = ColorPalette.Text
    Button.TextSize = 13
    Button.Font = Enum.Font.Gotham
    Button.Parent = section
    
    ButtonCorner.CornerRadius = UDim.new(0, 6)
    ButtonCorner.Parent = Button
    
    Button.MouseButton1Click:Connect(callback)
    AddButtonHoverEffects(Button)
    
    return Button
end

local function CreateTextBox(section, placeholder, icon)
    local TextBoxFrame = Instance.new("Frame")
    local TextBox = Instance.new("TextBox")
    local TextBoxCorner = Instance.new("UICorner")
    local TextBoxIcon = Instance.new("TextLabel")
    
    TextBoxFrame.Size = UDim2.new(1, -10, 0, 35)
    TextBoxFrame.BackgroundTransparency = 1
    TextBoxFrame.Parent = section
    
    TextBoxIcon.Size = UDim2.new(0, 25, 0, 25)
    TextBoxIcon.Position = UDim2.new(0, 5, 0.5, -12.5)
    TextBoxIcon.BackgroundTransparency = 1
    TextBoxIcon.Text = icon or "📝"
    TextBoxIcon.TextColor3 = ColorPalette.TextSecondary
    TextBoxIcon.TextSize = 14
    TextBoxIcon.Font = Enum.Font.Gotham
    TextBoxIcon.Parent = TextBoxFrame
    
    TextBox.Size = UDim2.new(1, -40, 1, 0)
    TextBox.Position = UDim2.new(0, 35, 0, 0)
    TextBox.BackgroundColor3 = ColorPalette.Secondary
    TextBox.BorderSizePixel = 0
    TextBox.PlaceholderText = placeholder
    TextBox.Text = ""
    TextBox.TextColor3 = ColorPalette.Text
    TextBox.TextSize = 13
    TextBox.Font = Enum.Font.Gotham
    TextBox.Parent = TextBoxFrame
    
    TextBoxCorner.CornerRadius = UDim.new(0, 6)
    TextBoxCorner.Parent = TextBox
    
    -- TextBox hover efekti
    TextBox.MouseEnter:Connect(function()
        TextBox.BackgroundColor3 = ColorPalette.AccentHover
    end)
    
    TextBox.MouseLeave:Connect(function()
        TextBox.BackgroundColor3 = ColorPalette.Secondary
    end)
    
    return TextBox
end

local function CreateToggle(section, toggleText, defaultState, callback, icon)
    local ToggleFrame = Instance.new("Frame")
    local ToggleButton = Instance.new("TextButton")
    local ToggleButtonCorner = Instance.new("UICorner")
    local ToggleLabel = Instance.new("TextLabel")
    
    ToggleFrame.Size = UDim2.new(1, -10, 0, 30)
    ToggleFrame.BackgroundTransparency = 1
    ToggleFrame.Parent = section
    
    ToggleButton.Size = UDim2.new(0, 45, 0, 22)
    ToggleButton.Position = UDim2.new(0, 5, 0.5, -11)
    ToggleButton.BackgroundColor3 = defaultState and ColorPalette.Success or Color3.fromRGB(80, 80, 80)
    ToggleButton.BorderSizePixel = 0
    ToggleButton.Text = ""
    ToggleButton.Parent = ToggleFrame
    
    ToggleButtonCorner.CornerRadius = UDim.new(0, 11)
    ToggleButtonCorner.Parent = ToggleButton
    
    -- Toggle içindeki daire
    local ToggleCircle = Instance.new("Frame")
    local ToggleCircleCorner = Instance.new("UICorner")
    ToggleCircle.Size = UDim2.new(0, 16, 0, 16)
    ToggleCircle.Position = UDim2.new(0, defaultState and 25 or 3, 0.5, -8)
    ToggleCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ToggleCircle.BorderSizePixel = 0
    ToggleCircle.Parent = ToggleButton
    
    ToggleCircleCorner.CornerRadius = UDim.new(0, 8)
    ToggleCircleCorner.Parent = ToggleCircle
    
    ToggleLabel.Size = UDim2.new(1, -60, 1, 0)
    ToggleLabel.Position = UDim2.new(0, 55, 0, 0)
    ToggleLabel.BackgroundTransparency = 1
    ToggleLabel.Text = (icon or "🔘") .. "  " .. toggleText
    ToggleLabel.TextColor3 = ColorPalette.Text
    ToggleLabel.TextSize = 13
    ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    ToggleLabel.Font = Enum.Font.Gotham
    ToggleLabel.Parent = ToggleFrame
    
    local state = defaultState
    
    local function updateToggle()
        ToggleButton.BackgroundColor3 = state and ColorPalette.Success or Color3.fromRGB(80, 80, 80)
        local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween = TweenService:Create(ToggleCircle, tweenInfo, {
            Position = UDim2.new(0, state and 25 or 3, 0.5, -8)
        })
        tween:Play()
    end
    
    ToggleButton.MouseButton1Click:Connect(function()
        state = not state
        updateToggle()
        if callback then
            callback(state)
        end
    end)
    
    updateToggle()
    
    return {
        SetState = function(newState)
            state = newState
            updateToggle()
            if callback then
                callback(state)
            end
        end,
        GetState = function() return state end
    }
end

local function CreateSlider(section, sliderText, minValue, maxValue, defaultValue, callback, icon)
    local SliderFrame = Instance.new("Frame")
    local SliderLabel = Instance.new("TextLabel")
    local SliderBar = Instance.new("Frame")
    local SliderBarCorner = Instance.new("UICorner")
    local SliderFill = Instance.new("Frame")
    local SliderFillCorner = Instance.new("UICorner")
    local SliderButton = Instance.new("TextButton")
    local ValueLabel = Instance.new("TextLabel")
    
    SliderFrame.Size = UDim2.new(1, -10, 0, 60)
    SliderFrame.BackgroundTransparency = 1
    SliderFrame.Parent = section
    
    SliderLabel.Size = UDim2.new(1, -60, 0, 20)
    SliderLabel.BackgroundTransparency = 1
    SliderLabel.Text = (icon or "📊") .. "  " .. sliderText
    SliderLabel.TextColor3 = ColorPalette.Text
    SliderLabel.TextSize = 13
    SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
    SliderLabel.Font = Enum.Font.Gotham
    SliderLabel.Parent = SliderFrame
    
    ValueLabel.Size = UDim2.new(0, 50, 0, 20)
    ValueLabel.Position = UDim2.new(1, -50, 0, 0)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(defaultValue)
    ValueLabel.TextColor3 = ColorPalette.Accent
    ValueLabel.TextSize = 13
    ValueLabel.Font = Enum.Font.GothamSemibold
    ValueLabel.Parent = SliderFrame
    
    SliderBar.Size = UDim2.new(1, -10, 0, 8)
    SliderBar.Position = UDim2.new(0, 5, 1, -25)
    SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    SliderBar.BorderSizePixel = 0
    SliderBar.Parent = SliderFrame
    
    SliderBarCorner.CornerRadius = UDim.new(0, 4)
    SliderBarCorner.Parent = SliderBar
    
    SliderFill.Size = UDim2.new((defaultValue - minValue) / (maxValue - minValue), 0, 1, 0)
    SliderFill.BackgroundColor3 = ColorPalette.Accent
    SliderFill.BorderSizePixel = 0
    SliderFill.Parent = SliderBar
    
    SliderFillCorner.CornerRadius = UDim.new(0, 4)
    SliderFillCorner.Parent = SliderFill
    
    SliderButton.Size = UDim2.new(1, 0, 1, 0)
    SliderButton.BackgroundTransparency = 1
    SliderButton.Text = ""
    SliderButton.Parent = SliderBar
    
    local dragging = false
    local currentValue = defaultValue
    
    local function updateValue(input)
        local relativeX = (input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X
        local value = math.floor(minValue + (relativeX * (maxValue - minValue)))
        value = math.clamp(value, minValue, maxValue)
        
        currentValue = value
        SliderFill.Size = UDim2.new((value - minValue) / (maxValue - minValue), 0, 1, 0)
        ValueLabel.Text = tostring(value)
        if callback then
            callback(value)
        end
    end
    
    SliderButton.MouseButton1Down:Connect(function()
        dragging = true
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateValue(input)
        end
    end)
    
    return {
        SetValue = function(value)
            currentValue = math.clamp(value, minValue, maxValue)
            SliderFill.Size = UDim2.new((currentValue - minValue) / (maxValue - minValue), 0, 1, 0)
            ValueLabel.Text = tostring(currentValue)
            if callback then
                callback(currentValue)
            end
        end,
        GetValue = function() return currentValue end
    }
end

local function CreateDropdown(section, dropdownText, options, defaultOption, callback, icon)
    local DropdownFrame = Instance.new("Frame")
    local DropdownLabel = Instance.new("TextLabel")
    local DropdownButton = Instance.new("TextButton")
    local DropdownButtonCorner = Instance.new("UICorner")
    local DropdownList = Instance.new("ScrollingFrame")
    local DropdownListCorner = Instance.new("UICorner")
    local ListLayout = Instance.new("UIListLayout")
    
    DropdownFrame.Size = UDim2.new(1, -10, 0, 35)
    DropdownFrame.BackgroundTransparency = 1
    DropdownFrame.Parent = section
    
    DropdownLabel.Size = UDim2.new(0.5, 0, 1, 0)
    DropdownLabel.BackgroundTransparency = 1
    DropdownLabel.Text = (icon or "📋") .. "  " .. dropdownText
    DropdownLabel.TextColor3 = ColorPalette.Text
    DropdownLabel.TextSize = 13
    DropdownLabel.TextXAlignment = Enum.TextXAlignment.Left
    DropdownLabel.Font = Enum.Font.Gotham
    DropdownLabel.Parent = DropdownFrame
    
    DropdownButton.Size = UDim2.new(0.5, -5, 0.8, 0)
    DropdownButton.Position = UDim2.new(0.5, 5, 0.1, 0)
    DropdownButton.BackgroundColor3 = ColorPalette.Background
    DropdownButton.BorderSizePixel = 0
    DropdownButton.Text = defaultOption or "Select..."
    DropdownButton.TextColor3 = ColorPalette.Text
    DropdownButton.TextSize = 12
    DropdownButton.Font = Enum.Font.Gotham
    DropdownButton.Parent = DropdownFrame
    
    DropdownButtonCorner.CornerRadius = UDim.new(0, 6)
    DropdownButtonCorner.Parent = DropdownButton
    
    DropdownList.Size = UDim2.new(0.5, -5, 0, 120)
    DropdownList.Position = UDim2.new(0.5, 5, 1, 2)
    DropdownList.BackgroundColor3 = ColorPalette.Background
    DropdownList.BorderSizePixel = 0
    DropdownList.ScrollBarThickness = 4
    DropdownList.ScrollBarImageColor3 = ColorPalette.Accent
    DropdownList.Visible = false
    DropdownList.Parent = DropdownFrame
    
    DropdownListCorner.CornerRadius = UDim.new(0, 6)
    DropdownListCorner.Parent = DropdownList
    
    ListLayout.Parent = DropdownList
    ListLayout.Padding = UDim.new(0, 2)
    
    for _, option in pairs(options) do
        local OptionButton = Instance.new("TextButton")
        local OptionButtonCorner = Instance.new("UICorner")
        OptionButton.Size = UDim2.new(1, -10, 0, 25)
        OptionButton.Position = UDim2.new(0, 5, 0, 0)
        OptionButton.BackgroundColor3 = ColorPalette.Secondary
        OptionButton.BorderSizePixel = 0
        OptionButton.Text = option
        OptionButton.TextColor3 = ColorPalette.Text
        OptionButton.TextSize = 12
        OptionButton.Font = Enum.Font.Gotham
        OptionButton.Parent = DropdownList
        
        OptionButtonCorner.CornerRadius = UDim.new(0, 4)
        OptionButtonCorner.Parent = OptionButton
        
        OptionButton.MouseButton1Click:Connect(function()
            DropdownButton.Text = option
            DropdownList.Visible = false
            if callback then
                callback(option)
            end
        end)
        
        AddButtonHoverEffects(OptionButton)
    end
    
    DropdownList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    
    DropdownButton.MouseButton1Click:Connect(function()
        DropdownList.Visible = not DropdownList.Visible
    end)
    
    AddButtonHoverEffects(DropdownButton)
    
    return {
        SetOptions = function(newOptions)
            DropdownList:ClearAllChildren()
            for _, option in pairs(newOptions) do
                local OptionButton = Instance.new("TextButton")
                local OptionButtonCorner = Instance.new("UICorner")
                OptionButton.Size = UDim2.new(1, -10, 0, 25)
                OptionButton.Position = UDim2.new(0, 5, 0, 0)
                OptionButton.BackgroundColor3 = ColorPalette.Secondary
                OptionButton.BorderSizePixel = 0
                OptionButton.Text = option
                OptionButton.TextColor3 = ColorPalette.Text
                OptionButton.TextSize = 12
                OptionButton.Font = Enum.Font.Gotham
                OptionButton.Parent = DropdownList
                
                OptionButtonCorner.CornerRadius = UDim.new(0, 4)
                OptionButtonCorner.Parent = OptionButton
                
                OptionButton.MouseButton1Click:Connect(function()
                    DropdownButton.Text = option
                    DropdownList.Visible = false
                    if callback then
                        callback(option)
                    end
                end)
                
                AddButtonHoverEffects(OptionButton)
            end
        end
    }
end

-- Tab'ları Oluştur
local SelfTab = CreateTab("Self", "👤")
local LocationTab = CreateTab("Location", "📍")
local PlayerListTab = CreateTab("Players", "👥")
local HeadBoxTab = CreateTab("HeadBox", "💀")
local HitBoxTab = CreateTab("HitBox", "💪")

-- Self Tab İçeriği
local MovementSection = CreateSection(SelfTab, "Movement", "🏃")
local VisualsSection = CreateSection(SelfTab, "Visuals", "👁️")
local CharacterSection = CreateSection(SelfTab, "Character", "🦸")
local FunSection = CreateSection(SelfTab, "Fun", "🎮")

-- Hareket Özellikleri
local SpeedToggle = CreateToggle(MovementSection, "Speed Hack", false, function(state)
    if state then
        local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 50
        end
    else
        local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 16
        end
    end
end, "💨")

local JumpToggle = CreateToggle(MovementSection, "High Jump", false, function(state)
    if state then
        local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.JumpPower = 100
        end
    else
        local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.JumpPower = 50
        end
    end
end, "🦘")

local NoclipConnection
local NoclipToggle = CreateToggle(MovementSection, "Noclip", false, function(state)
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    
    if state then
        NoclipConnection = RunService.Stepped:Connect(function()
            if player.Character then
                for _, part in pairs(player.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end, "👻")

local SpeedSlider = CreateSlider(MovementSection, "Walk Speed", 16, 200, 16, function(value)
    local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = value
    end
end, "🚶")

local JumpSlider = CreateSlider(MovementSection, "Jump Power", 50, 300, 50, function(value)
    local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.JumpPower = value
    end
end, "🦘")

-- Görsel Özellikler
local FullbrightToggle = CreateToggle(VisualsSection, "Fullbright", false, function(state)
    if state then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.Brightness = 1
        Lighting.GlobalShadows = false
    else
        Lighting.Ambient = Color3.new(0, 0, 0)
        Lighting.Brightness = 0
        Lighting.GlobalShadows = true
    end
end, "💡")

local TimeChanger = CreateSlider(VisualsSection, "Time of Day", 0, 24, 12, function(value)
    Lighting.ClockTime = value
end, "⏰")

local FOVSlider = CreateSlider(VisualsSection, "Field of View", 70, 120, 70, function(value)
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = value
    end
end, "👁️")

-- Karakter Özellikleri
CreateButton(CharacterSection, "Reset Character", function()
    if player.Character then
        player.Character:BreakJoints()
    end
end, "🔄")

CreateButton(CharacterSection, "Heal Character", function()
    local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = humanoid.MaxHealth
    end
end, "❤️")

local InfiniteJumpConnection
CreateButton(CharacterSection, "Infinite Jump", function()
    if InfiniteJumpConnection then
        InfiniteJumpConnection:Disconnect()
        InfiniteJumpConnection = nil
    else
        InfiniteJumpConnection = UserInputService.JumpRequest:Connect(function()
            local humanoid = player.Character and player.Character:FindFirstChild("Humanoid")
            if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end, "∞")

-- YENİ: Inf Stamina butonu
local InfStaminaToggle = CreateToggle(CharacterSection, "Inf Stamina", false, function(state)
    if state then
        StartInfStamina()
        print("♾️ Infinite Stamina enabled! Values will update every 5 seconds.")
    else
        StopInfStamina()
        print("♾️ Infinite Stamina disabled!")
    end
end, "♾️")

-- Eğlence Özellikleri
CreateButton(FunSection, "Spin Character", function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local spin = Instance.new("BodyAngularVelocity")
        spin.AngularVelocity = Vector3.new(0, 20, 0)
        spin.MaxTorque = Vector3.new(0, math.huge, 0)
        spin.Parent = root
        wait(3)
        spin:Destroy()
    end
end, "🌀")

CreateButton(FunSection, "Float Character", function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local float = Instance.new("BodyForce")
        float.Force = Vector3.new(0, workspace.Gravity * root:GetMass(), 0)
        float.Parent = root
    end
end, "🪶")

-- Location Tab İçeriği (GELİŞTİRİLMİŞ)
local SavedLocations = {}
local locationCounter = 1
local LocationSection = CreateSection(LocationTab, "Location Management", "💾")
local TeleportSection = CreateSection(LocationTab, "Teleport Locations", "🚀")
local XYZTeleportSection = CreateSection(LocationTab, "XYZ Teleport", "🎯")

-- XYZ Teleport için TextBox'lar
local XTextBox = CreateTextBox(XYZTeleportSection, "Enter X coordinate", "X:")
local YTextBox = CreateTextBox(XYZTeleportSection, "Enter Y coordinate", "Y:")
local ZTextBox = CreateTextBox(XYZTeleportSection, "Enter Z coordinate", "Z:")

-- XYZ Teleport butonu
CreateButton(XYZTeleportSection, "Teleport to XYZ Coordinates", function()
    local x = tonumber(XTextBox.Text)
    local y = tonumber(YTextBox.Text)
    local z = tonumber(ZTextBox.Text)
    
    if x and y and z then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(Vector3.new(x, y, z))
            print("🎯 Teleported to coordinates: " .. x .. ", " .. y .. ", " .. z)
        else
            print("❌ Error: Character not found!")
        end
    else
        print("❌ Error: Please enter valid numbers for X, Y, and Z coordinates!")
    end
end, "🚀")

-- Mevcut konumu XYZ TextBox'larına kopyala butonu
CreateButton(XYZTeleportSection, "Copy Current Position to XYZ", function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local position = root.Position
        XTextBox.Text = tostring(math.floor(position.X))
        YTextBox.Text = tostring(math.floor(position.Y))
        ZTextBox.Text = tostring(math.floor(position.Z))
        print("📋 Current position copied to XYZ fields!")
    else
        print("❌ Error: Character not found!")
    end
end, "📋")

-- Location butonlarını saklamak için tablo
local LocationButtons = {}

CreateButton(LocationSection, "Save Current Location", function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        local locationName = "Location " .. locationCounter
        local position = root.Position
        local rotation = root.Orientation
        
        -- Konumu kaydet
        SavedLocations[locationName] = {
            Position = position,
            Rotation = rotation
        }
        
        -- Yeni buton oluştur
        local locationButton = CreateButton(TeleportSection, locationName .. " (TP)", function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local locationData = SavedLocations[locationName]
                player.Character.HumanoidRootPart.CFrame = CFrame.new(locationData.Position) * CFrame.Angles(
                    math.rad(locationData.Rotation.X),
                    math.rad(locationData.Rotation.Y), 
                    math.rad(locationData.Rotation.Z)
                )
            end
        end, "📍")
        
        -- Silme butonu ekle
        local deleteButton = Instance.new("TextButton")
        local deleteButtonCorner = Instance.new("UICorner")
        
        deleteButton.Size = UDim2.new(0, 60, 0, 25)
        deleteButton.Position = UDim2.new(1, -65, 0.5, -12.5)
        deleteButton.BackgroundColor3 = ColorPalette.Danger
        deleteButton.BorderSizePixel = 0
        deleteButton.Text = "🗑️ Delete"
        deleteButton.TextColor3 = ColorPalette.Text
        deleteButton.TextSize = 10
        deleteButton.Font = Enum.Font.Gotham
        deleteButton.Parent = locationButton
        
        deleteButtonCorner.CornerRadius = UDim.new(0, 4)
        deleteButtonCorner.Parent = deleteButton
        
        deleteButton.MouseButton1Click:Connect(function()
            -- Konumu listeden kaldır
            SavedLocations[locationName] = nil
            -- Butonu sil
            locationButton:Destroy()
        end)
        
        AddButtonHoverEffects(deleteButton)
        
        -- Sayacı artır
        locationCounter = locationCounter + 1
        
        -- Başarı mesajı
        print("📍 Location saved: " .. locationName)
    else
        print("❌ Error: Character not found!")
    end
end, "💾")

CreateButton(LocationSection, "Save with Custom Name", function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
        -- Basit bir input dialog simülasyonu
        local customName = "Custom Loc " .. locationCounter
        -- Gerçek uygulamada buraya proper input dialog eklenebilir
        local locationName = customName
        local position = root.Position
        local rotation = root.Orientation
        
        -- Konumu kaydet
        SavedLocations[locationName] = {
            Position = position,
            Rotation = rotation
        }
        
        -- Yeni buton oluştur
        local locationButton = CreateButton(TeleportSection, locationName .. " (TP)", function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local locationData = SavedLocations[locationName]
                player.Character.HumanoidRootPart.CFrame = CFrame.new(locationData.Position) * CFrame.Angles(
                    math.rad(locationData.Rotation.X),
                    math.rad(locationData.Rotation.Y), 
                    math.rad(locationData.Rotation.Z)
                )
            end
        end, "📍")
        
        -- Silme butonu ekle
        local deleteButton = Instance.new("TextButton")
        local deleteButtonCorner = Instance.new("UICorner")
        
        deleteButton.Size = UDim2.new(0, 60, 0, 25)
        deleteButton.Position = UDim2.new(1, -65, 0.5, -12.5)
        deleteButton.BackgroundColor3 = ColorPalette.Danger
        deleteButton.BorderSizePixel = 0
        deleteButton.Text = "🗑️ Delete"
        deleteButton.TextColor3 = ColorPalette.Text
        deleteButton.TextSize = 10
        deleteButton.Font = Enum.Font.Gotham
        deleteButton.Parent = locationButton
        
        deleteButtonCorner.CornerRadius = UDim.new(0, 4)
        deleteButtonCorner.Parent = deleteButton
        
        deleteButton.MouseButton1Click:Connect(function()
            -- Konumu listeden kaldır
            SavedLocations[locationName] = nil
            -- Butonu sil
            locationButton:Destroy()
        end)
        
        AddButtonHoverEffects(deleteButton)
        
        -- Sayacı artır
        locationCounter = locationCounter + 1
        
        print("📍 Custom location saved: " .. locationName)
    end
end, "✏️")

CreateButton(LocationSection, "Clear All Locations", function()
    SavedLocations = {}
    locationCounter = 1
    for _, child in pairs(TeleportSection:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    print("🗑️ All locations cleared!")
end, "🗑️")

-- PlayerList Tab İçeriği
local PlayerSelectionSection = CreateSection(PlayerListTab, "Player Selection", "👤")
local PlayerActionsSection = CreateSection(PlayerListTab, "Player Actions", "⚡")

-- HeadBox Tab İçeriği
local HeadBoxSection = CreateSection(HeadBoxTab, "HeadBox Settings", "💀")

local HeadBoxToggle = CreateToggle(HeadBoxSection, "Enable HeadBox", false, function(state)
    getgenv().HBE = state
    if state then
        UpdateAllHitboxes()
    else
        -- Disable all hitboxes
        for playerName, hitbox in pairs(hitboxParts) do
            if hitbox and hitbox.Parent then
                local char = workspace:FindFirstChild(playerName)
                if char and char:FindFirstChild("Head") then
                    char.Head.Transparency = 0 -- Görünür yap
                end
                hitbox:Destroy()
            end
        end
        hitboxParts = {}
        
        -- Disconnect all connections
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                local connection = player:GetAttribute("HitboxConnection")
                if connection then
                    connection:Disconnect()
                    player:SetAttribute("HitboxConnection", nil)
                end
            end
        end
    end
end, "💀")

local HeadBoxSizeSlider = CreateSlider(HeadBoxSection, "Hitbox Size", 1, 10, 5, function(value)
    HEAD_HITBOX_SIZE = Vector3.new(value, value, value)
    -- Update existing hitboxes
    for _, hitbox in pairs(hitboxParts) do
        if hitbox and hitbox.Parent then
            hitbox.Size = HEAD_HITBOX_SIZE
        end
    end
end, "📏")

local HeadBoxTransparencySlider = CreateSlider(HeadBoxSection, "Hitbox Transparency", 0, 10, 7, function(value)
    HEAD_HITBOX_TRANSPARENCY = value / 10
    -- Update existing hitboxes
    for _, hitbox in pairs(hitboxParts) do
        if hitbox and hitbox.Parent then
            hitbox.Transparency = HEAD_HITBOX_TRANSPARENCY
        end
    end
end, "👁️")

-- HitBox Tab İçeriği
local HitBoxSection = CreateSection(HitBoxTab, "HitBox Settings", "💪")

local HitBoxToggle = CreateToggle(HitBoxSection, "Enable HitBox", true, function(state)
    getgenv().HBE = state
    if state then
        -- Enable all body hitboxes
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer and player.Character then
                AssignBodyHitboxes(player)
            end
        end
    else
        -- Disable all body hitboxes
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                local char = workspace:FindFirstChild(player.Name)
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.Size = Vector3.new(2,2,1)
                    char.HumanoidRootPart.Transparency = 1
                end
                
                -- Disconnect connection
                local connection = player:GetAttribute("BodyHitboxConnection")
                if connection then
                    connection:Disconnect()
                    player:SetAttribute("BodyHitboxConnection", nil)
                end
            end
        end
    end
end, "💪")

local HitBoxSizeSlider = CreateSlider(HitBoxSection, "Hitbox Size", 1, 30, 15, function(value)
    HITBOX_SIZE = Vector3.new(value, value, value)
    -- Update existing hitboxes
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Players.LocalPlayer then
            local char = workspace:FindFirstChild(player.Name)
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.Size = HITBOX_SIZE
            end
        end
    end
end, "📏")

local HitBoxTransparencySlider = CreateSlider(HitBoxSection, "Hitbox Transparency", 0, 10, 5, function(value)
    HITBOX_TRANSPARENCY = value / 10
    -- Update existing hitboxes
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Players.LocalPlayer then
            local char = workspace:FindFirstChild(player.Name)
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.Transparency = HITBOX_TRANSPARENCY
            end
        end
    end
end, "👁️")

-- HeadBox Tab İçeriği
local HeadBoxSection = CreateSection(HeadBoxTab, "HeadBox Settings", "💀")

local HeadBoxToggle = CreateToggle(HeadBoxSection, "Enable HeadBox", false, function(state)
    getgenv().HBE = state
    if state then
        UpdateAllHitboxes()
    else
        -- Disable all hitboxes
        for playerName, hitbox in pairs(hitboxParts) do
            if hitbox and hitbox.Parent then
                local char = workspace:FindFirstChild(playerName)
                if char and char:FindFirstChild("Head") then
                    char.Head.Transparency = 0 -- Görünür yap
                end
                hitbox:Destroy()
            end
        end
        hitboxParts = {}
        
        -- Disconnect all connections
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Players.LocalPlayer then
                local connection = player:GetAttribute("HitboxConnection")
                if connection then
                    connection:Disconnect()
                    player:SetAttribute("HitboxConnection", nil)
                end
            end
        end
    end
end, "💀")

local HeadBoxSizeSlider = CreateSlider(HeadBoxSection, "Hitbox Size", 1, 10, 5, function(value)
    HEAD_HITBOX_SIZE = Vector3.new(value, value, value)
    -- Update existing hitboxes
    for _, hitbox in pairs(hitboxParts) do
        if hitbox and hitbox.Parent then
            hitbox.Size = HEAD_HITBOX_SIZE
        end
    end
end, "📏")

local HeadBoxTransparencySlider = CreateSlider(HeadBoxSection, "Hitbox Transparency", 0, 10, 7, function(value)
    HEAD_HITBOX_TRANSPARENCY = value / 10
    -- Update existing hitboxes
    for _, hitbox in pairs(hitboxParts) do
        if hitbox and hitbox.Parent then
            hitbox.Transparency = HEAD_HITBOX_TRANSPARENCY
        end
    end
end, "👁️")

-- HitBox Tab İçeriği
local HitBoxSection = CreateSection(HitBoxTab, "HitBox Settings", "💪")

local HitBoxToggle = CreateToggle(HitBoxSection, "Enable HitBox", true, function(state)
    getgenv().HBE = state
    if state then
        -- Enable all body hitboxes
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= player and player.Character then
                AssignBodyHitboxes(player)
            end
        end
    else
        -- Disable all body hitboxes
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= player then
                local char = workspace:FindFirstChild(player.Name)
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.Size = Vector3.new(2,2,1)
                    char.HumanoidRootPart.Transparency = 1
                end
                
                -- Disconnect connection
                local connection = player:GetAttribute("BodyHitboxConnection")
                if connection then
                    connection:Disconnect()
                    player:SetAttribute("BodyHitboxConnection", nil)
                end
            end
        end
    end
end, "💪")

local HitBoxSizeSlider = CreateSlider(HitBoxSection, "Hitbox Size", 1, 30, 15, function(value)
    HITBOX_SIZE = Vector3.new(value, value, value)
    -- Update existing hitboxes
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= player then
            local char = workspace:FindFirstChild(player.Name)
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.Size = HITBOX_SIZE
            end
        end
    end
end, "📏")

local HitBoxTransparencySlider = CreateSlider(HitBoxSection, "Hitbox Transparency", 0, 10, 5, function(value)
    HITBOX_TRANSPARENCY = value / 10
    -- Update existing hitboxes
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= player then
            local char = workspace:FindFirstChild(player.Name)
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.Transparency = HITBOX_TRANSPARENCY
            end
        end
    end
end, "👁️")

local function GetPlayerNames()
    local playerNames = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player then
            table.insert(playerNames, p.Name)
        end
    end
    return playerNames
end

local SelectedPlayer = nil
local PlayerDropdown = CreateDropdown(PlayerSelectionSection, "Select Player", GetPlayerNames(), GetPlayerNames()[1] or "No Players", function(selected)
    SelectedPlayer = selected
end, "👤")

CreateButton(PlayerSelectionSection, "Refresh Player List", function()
    PlayerDropdown.SetOptions(GetPlayerNames())
end, "🔄")

-- Oyuncu Aksiyonları
CreateButton(PlayerActionsSection, "Teleport To Player", function()
    if SelectedPlayer then
        local target = Players:FindFirstChild(SelectedPlayer)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                root.CFrame = target.Character.HumanoidRootPart.CFrame
            end
        end
    end
end, "🧭")

CreateButton(PlayerActionsSection, "Bring Player", function()
    if SelectedPlayer then
        local target = Players:FindFirstChild(SelectedPlayer)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                target.Character.HumanoidRootPart.CFrame = root.CFrame
            end
        end
    end
end, "🚀")

local ESPToggle = CreateToggle(PlayerActionsSection, "ESP", false, function(state)
    -- Basit ESP implementasyonu
    if state then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local highlight = Instance.new("Highlight")
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.Parent = p.Character
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character then
                local highlight = p.Character:FindFirstChild("Highlight")
                if highlight then
                    highlight:Destroy()
                end
            end
        end
    end
end, "🎯")

CreateButton(PlayerActionsSection, "Spectate Player", function()
    if SelectedPlayer then
        local target = Players:FindFirstChild(SelectedPlayer)
        if target and target.Character then
            workspace.CurrentCamera.CameraSubject = target.Character:FindFirstChild("Humanoid") or target.Character:FindFirstChildOfClass("Humanoid")
        end
    end
end, "👁️")

CreateButton(PlayerActionsSection, "Stop Spectating", function()
    if player.Character then
        workspace.CurrentCamera.CameraSubject = player.Character:FindFirstChild("Humanoid") or player.Character:FindFirstChildOfClass("Humanoid")
    end
end, "⏹️")

-- İlk tab'ı aktif olarak ayarla
if Tabs[1] then
    CurrentTab = Tabs[1]
    Tabs[1].Content.Visible = true
    Tabs[1].Button.BackgroundColor3 = ColorPalette.Accent
    Tabs[1].Text.TextColor3 = ColorPalette.Text
    Tabs[1].Icon.TextColor3 = ColorPalette.Text
end

-- İmza ekle
local Signature = Instance.new("TextLabel")
Signature.Size = UDim2.new(1, 0, 0, 20)
Signature.Position = UDim2.new(0, 0, 1, -20)
Signature.BackgroundTransparency = 1
Signature.Text = "✨ Fallen Hub Premium - Press INSERT to hide/show"
Signature.TextColor3 = ColorPalette.TextSecondary
Signature.TextSize = 11
Signature.Font = Enum.Font.Gotham
Signature.Parent = MainFrame

-- Açılışta hoş geldin mesajı
print("🎮 Fallen Hub v2.2 loaded successfully!")
print("📝 Press INSERT to hide/show the menu")
print("❌ Click X to unload the menu")
print("📍 Real-time position display enabled!")
print("🎯 XYZ Teleport system added!")
print("♾️ Infinite Stamina feature added!")

-- Tüm tab butonlarına hover efekti ekle
for _, tab in pairs(Tabs) do
    AddButtonHoverEffects(tab.Button)
end
