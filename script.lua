local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove old GUI if re-executed
local oldGui = playerGui:FindFirstChild("VictoryRecolourMenu_Nightshift")
if oldGui then
    oldGui:Destroy()
end

-- Banner & Gun Color Palette
local COLORS = {
    { Name = "Rainbow colour", Color = "RAINBOW" },
    { Name = "Red colour",     Color = Color3.fromRGB(225, 35, 35) },
    { Name = "Orange colour",  Color = Color3.fromRGB(255, 130, 20) },
    { Name = "Yellow colour",  Color = Color3.fromRGB(255, 220, 30) },
    { Name = "Green colour",   Color = Color3.fromRGB(35, 210, 85) },
    { Name = "Blue colour",    Color = Color3.fromRGB(35, 130, 255) },
    { Name = "Purple colour",  Color = Color3.fromRGB(165, 55, 245) },
    { Name = "Pink colour",    Color = Color3.fromRGB(255, 95, 185) },
    { Name = "Black colour",   Color = Color3.fromRGB(25, 25, 28) },
    { Name = "White colour",   Color = Color3.fromRGB(245, 245, 245) },
    { Name = "Brown colour",   Color = Color3.fromRGB(130, 75, 40) },
}

-- Menu Theme Presets
local MENU_THEMES = {
    { Name = "Crimson Red",  Main = Color3.fromRGB(165, 18, 28),  Dark = Color3.fromRGB(95, 8, 14),   Stroke = Color3.fromRGB(70, 5, 10),   Btn = Color3.fromRGB(125, 12, 20), Active = Color3.fromRGB(220, 35, 48) },
    { Name = "Royal Blue",   Main = Color3.fromRGB(22, 75, 175),  Dark = Color3.fromRGB(12, 42, 105), Stroke = Color3.fromRGB(8, 28, 70),   Btn = Color3.fromRGB(16, 55, 135), Active = Color3.fromRGB(45, 125, 245) },
    { Name = "Emerald",      Main = Color3.fromRGB(20, 135, 65),  Dark = Color3.fromRGB(10, 78, 38),  Stroke = Color3.fromRGB(6, 50, 24),   Btn = Color3.fromRGB(14, 100, 48), Active = Color3.fromRGB(35, 195, 95) },
    { Name = "Cyber Purple", Main = Color3.fromRGB(110, 30, 175), Dark = Color3.fromRGB(62, 14, 105), Stroke = Color3.fromRGB(42, 8, 72),   Btn = Color3.fromRGB(82, 20, 135), Active = Color3.fromRGB(155, 55, 235) },
    { Name = "Obsidian",     Main = Color3.fromRGB(35, 35, 42),   Dark = Color3.fromRGB(20, 20, 25),  Stroke = Color3.fromRGB(12, 12, 15),  Btn = Color3.fromRGB(28, 28, 34),  Active = Color3.fromRGB(75, 75, 90) },
    { Name = "Neon Pink",    Main = Color3.fromRGB(185, 35, 115), Dark = Color3.fromRGB(110, 16, 68), Stroke = Color3.fromRGB(75, 10, 45),  Btn = Color3.fromRGB(140, 24, 88), Active = Color3.fromRGB(235, 65, 155) },
}

local currentThemeIdx = 1
local activeColor = nil
local isRainbow = false
local isScriptDestroyed = false
local buttonRefs = {}
local connections = {}
local activeBannerTargets = {}

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VictoryRecolourMenu_Nightshift"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    if gethui then
        screenGui.Parent = gethui()
    else
        screenGui.Parent = playerGui
    end
end)
if not screenGui.Parent then
    screenGui.Parent = playerGui
end

-- Helper: Smooth Dragging
local function makeDraggable(dragHandle, targetFrame)
    local dragging = false
    local dragStart, startPos

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    local moveConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    table.insert(connections, moveConn)
end

local defaultTheme = MENU_THEMES[1]

-- ==========================================
-- MAIN MENU FRAME
-- ==========================================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(315, 420)
mainFrame.Position = UDim2.new(0.5, -157, 0.5, -210)
mainFrame.BackgroundColor3 = defaultTheme.Main
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = defaultTheme.Stroke
mainStroke.Thickness = 3.5
mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
mainStroke.Parent = mainFrame

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 185, 185))
})
mainGrad.Rotation = 45
mainGrad.Parent = mainFrame

-- Header Bar
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 56)
header.BackgroundColor3 = defaultTheme.Dark
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 14)
headerCorner.Parent = header

local headerCover = Instance.new("Frame")
headerCover.Size = UDim2.new(1, 0, 0, 14)
headerCover.Position = UDim2.new(0, 0, 1, -14)
headerCover.BackgroundColor3 = defaultTheme.Dark
headerCover.BorderSizePixel = 0
headerCover.Parent = header

local headerDivider = Instance.new("Frame")
headerDivider.Size = UDim2.new(1, 0, 0, 2)
headerDivider.Position = UDim2.new(0, 0, 1, 0)
headerDivider.BackgroundColor3 = defaultTheme.Stroke
headerDivider.BorderSizePixel = 0
headerDivider.Parent = header

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -78, 1, -6)
titleLabel.Position = UDim2.fromOffset(12, 3)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "VICTORY-BANNER,\nRecolour-menu by @nightshift485 on TIKTOK🎨🖌️"
titleLabel.TextColor3 = Color3.fromRGB(255, 245, 245)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 12
titleLabel.TextWrapped = true
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = header

-- Minimize Button (-)
local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeBtn"
minBtn.Size = UDim2.fromOffset(26, 26)
minBtn.Position = UDim2.new(1, -62, 0.5, -13)
minBtn.BackgroundColor3 = defaultTheme.Btn
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBlack
minBtn.TextSize = 18
minBtn.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 7)
minCorner.Parent = minBtn

local minStroke = Instance.new("UIStroke")
minStroke.Color = defaultTheme.Stroke
minStroke.Thickness = 1.5
minStroke.Parent = minBtn

-- Close Button (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.Position = UDim2.new(1, -32, 0.5, -13)
closeBtn.BackgroundColor3 = defaultTheme.Dark
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 14
closeBtn.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 7)
closeCorner.Parent = closeBtn

local closeStroke = Instance.new("UIStroke")
closeStroke.Color = defaultTheme.Stroke
closeStroke.Thickness = 1.5
closeStroke.Parent = closeBtn

-- Scrolling Colour List
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "ColorList"
scrollFrame.Size = UDim2.new(1, -20, 1, -114)
scrollFrame.Position = UDim2.fromOffset(10, 62)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = defaultTheme.Stroke
scrollFrame.CanvasSize = UDim2.fromOffset(0, #COLORS * 42)
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

-- ==========================================
-- BOTTOM BAR: MENU COLOUR CHANGER + PAINT ICON
-- ==========================================
local bottomBar = Instance.new("Frame")
bottomBar.Name = "BottomBar"
bottomBar.Size = UDim2.new(1, 0, 0, 44)
bottomBar.Position = UDim2.new(0, 0, 1, -44)
bottomBar.BackgroundColor3 = defaultTheme.Dark
bottomBar.BorderSizePixel = 0
bottomBar.Parent = mainFrame

local bottomCorner = Instance.new("UICorner")
bottomCorner.CornerRadius = UDim.new(0, 14)
bottomCorner.Parent = bottomBar

local bottomCover = Instance.new("Frame")
bottomCover.Size = UDim2.new(1, 0, 0, 14)
bottomCover.Position = UDim2.new(0, 0, 0, 0)
bottomCover.BackgroundColor3 = defaultTheme.Dark
bottomCover.BorderSizePixel = 0
bottomCover.Parent = bottomBar

local bottomDivider = Instance.new("Frame")
bottomDivider.Size = UDim2.new(1, 0, 0, 2)
bottomDivider.Position = UDim2.new(0, 0, 0, 0)
bottomDivider.BackgroundColor3 = defaultTheme.Stroke
bottomDivider.BorderSizePixel = 0
bottomDivider.Parent = bottomBar

local themeIcon = Instance.new("TextLabel")
themeIcon.Name = "PaletteIcon"
themeIcon.Size = UDim2.fromOffset(26, 26)
themeIcon.Position = UDim2.new(0, 10, 0.5, -13)
themeIcon.BackgroundTransparency = 1
themeIcon.Text = "🖌️"
themeIcon.TextSize = 18
themeIcon.Font = Enum.Font.GothamBold
themeIcon.Parent = bottomBar

local menuColorBtn = Instance.new("TextButton")
menuColorBtn.Name = "ChangeMenuColorBtn"
menuColorBtn.Size = UDim2.new(1, -50, 0, 28)
menuColorBtn.Position = UDim2.new(0, 40, 0.5, -14)
menuColorBtn.BackgroundColor3 = defaultTheme.Btn
menuColorBtn.Text = "Menu Colour: " .. defaultTheme.Name .. " 🎨"
menuColorBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
menuColorBtn.Font = Enum.Font.GothamBold
menuColorBtn.TextSize = 11.5
menuColorBtn.Parent = bottomBar
local menuColorCorner = Instance.new("UICorner")
menuColorCorner.CornerRadius = UDim.new(0, 8)
menuColorCorner.Parent = menuColorBtn
local menuColorStroke = Instance.new("UIStroke")
menuColorStroke.Color = defaultTheme.Stroke
menuColorStroke.Thickness = 1.5
menuColorStroke.Parent = menuColorBtn
-- ==========================================
-- MINIMIZED RECTANGLE BAR
-- ==========================================
local miniFrame = Instance.new("Frame")
miniFrame.Name = "MinimizedBar"
miniFrame.Size = UDim2.fromOffset(330, 42)
miniFrame.Position = UDim2.new(0.5, -165, 0.12, 0)
miniFrame.BackgroundColor3 = defaultTheme.Main
miniFrame.BorderSizePixel = 0
miniFrame.Visible = false
miniFrame.Parent = screenGui
local miniCorner = Instance.new("UICorner")
miniCorner.CornerRadius = UDim.new(0, 10)
miniCorner.Parent = miniFrame
local miniStroke = Instance.new("UIStroke")
miniStroke.Color = defaultTheme.Stroke
miniStroke.Thickness = 3
miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
miniStroke.Parent = miniFrame
local miniGrad = Instance.new("UIGradient")
miniGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 185, 185))
})
miniGrad.Parent = miniFrame
local miniLabel = Instance.new("TextLabel")
miniLabel.Size = UDim2.new(1, -72, 1, 0)
miniLabel.Position = UDim2.fromOffset(10, 0)
miniLabel.BackgroundTransparency = 1
miniLabel.Text = "VICTORY-RECOLOUR, OWNER👑🔱: @nightshift485 on TikTok…"
miniLabel.TextColor3 = Color3.fromRGB(255, 245, 245)
miniLabel.Font = Enum.Font.GothamBold
miniLabel.TextSize = 10.5
miniLabel.TextWrapped = true
miniLabel.TextXAlignment = Enum.TextXAlignment.Left
miniLabel.Parent = miniFrame
local plusBtn = Instance.new("TextButton")
plusBtn.Name = "OpenBtn"
plusBtn.Size = UDim2.fromOffset(25, 25)
plusBtn.Position = UDim2.new(1, -58, 0.5, -12.5)
plusBtn.BackgroundColor3 = defaultTheme.Btn
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.GothamBlack
plusBtn.TextSize = 17
plusBtn.Parent = miniFrame
local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 6)
plusCorner.Parent = plusBtn
local plusStroke = Instance.new("UIStroke")
plusStroke.Color = defaultTheme.Stroke
plusStroke.Thickness = 1.5
plusStroke.Parent = plusBtn
local miniCloseBtn = Instance.new("TextButton")
miniCloseBtn.Name = "RemoveBtn"
miniCloseBtn.Size = UDim2.fromOffset(25, 25)
miniCloseBtn.Position = UDim2.new(1, -29, 0.5, -12.5)
miniCloseBtn.BackgroundColor3 = defaultTheme.Dark
miniCloseBtn.Text = "x"
miniCloseBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
miniCloseBtn.Font = Enum.Font.GothamBlack
miniCloseBtn.TextSize = 15
miniCloseBtn.Parent = miniFrame
local miniCloseCorner = Instance.new("UICorner")
miniCloseCorner.CornerRadius = UDim.new(0, 6)
miniCloseCorner.Parent = miniCloseBtn
local miniCloseStroke = Instance.new("UIStroke")
miniCloseStroke.Color = defaultTheme.Stroke
miniCloseStroke.Thickness = 1.5
miniCloseStroke.Parent = miniCloseBtn
makeDraggable(header, mainFrame)
makeDraggable(miniFrame, miniFrame)
-- ==========================================
-- BANNER + GUNS RECOLOUR ENGINE
-- (Colours the Victory Banner AND the Guns/Knives on the sides; still skips player avatars & XP bar)
-- ==========================================
local function isAvatarOrXpBar(obj)
local current = obj
local depth = 0
while current and current ~= playerGui and depth < 5 do
local n = string.lower(current.Name)
if string.find(n, "avatar") or string.find(n, "portrait") or string.find(n, "headshot")
or string.find(n, "xp") or string.find(n, "coin") or string.find(n, "level")
or string.find(n, "progress") or string.find(n, "close") then
return true
end
current = current.Parent
depth += 1
end
if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
local img = string.lower(obj.Image)
if string.find(img, "rbxthumb://") or string.find(img, "avatar") or string.find(img, "headshot") then
return true
end
end
return false
end
local function paintSingleTarget(obj, col)
if not obj or not obj.Parent then return end
if obj:IsA("Frame") or obj:IsA("CanvasGroup") then
if obj.BackgroundTransparency < 0.95 then
obj.BackgroundColor3 = col
end
elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
if obj.ImageTransparency < 0.95 then
obj.ImageColor3 = col
end
if obj.BackgroundTransparency < 0.95 then
obj.BackgroundColor3 = col
end
elseif obj:IsA("UIStroke") then
obj.Color = col:Lerp(Color3.new(0, 0, 0), 0.35)
elseif obj:IsA("UIGradient") then
obj.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, col:Lerp(Color3.new(1, 1, 1), 0.15)),
ColorSequenceKeypoint.new(0.5, col),
ColorSequenceKeypoint.new(1, col:Lerp(Color3.new(0, 0, 0), 0.25))
})
elseif obj:IsA("BasePart") or obj:IsA("MeshPart") then
obj.Color = col
end
end
local function collectAndRecolourBannerAndGuns(bannerRoot, col)
if not bannerRoot or bannerRoot:IsDescendantOf(screenGui) then return end
local candidates = bannerRoot:GetDescendants()
table.insert(candidates, bannerRoot)
for _, obj in ipairs(candidates) do
if not obj:IsDescendantOf(screenGui) and not isAvatarOrXpBar(obj) then
if obj:IsA("Frame") or obj:IsA("CanvasGroup") or obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
local hasVisibleBg = obj.BackgroundTransparency < 0.95
local hasVisibleImg = (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.ImageTransparency < 0.95
if hasVisibleBg or hasVisibleImg then
if not table.find(activeBannerTargets, obj) then
table.insert(activeBannerTargets, obj)
end
if col then paintSingleTarget(obj, col) end
end
elseif obj:IsA("BasePart") or obj:IsA("MeshPart") then
-- Colours 3D guns/knives inside ViewportFrames on the victory screen
if not table.find(activeBannerTargets, obj) then
table.insert(activeBannerTargets, obj)
end
if col then paintSingleTarget(obj, col) end
elseif obj:IsA("UIStroke") or obj:IsA("UIGradient") then
local p = obj.Parent
if p and p:IsA("GuiObject") and not isAvatarOrXpBar(p) then
if not table.find(activeBannerTargets, obj) then
table.insert(activeBannerTargets, obj)
end
if col then paintSingleTarget(obj, col) end
end
end
end
end
end
local function isVictoryText(txt)
local t = string.lower(txt)
if string.find(t, "victory") or string.find(t, "defeat") or string.find(t, "saved the day") then
return true
end
if (string.find(t, "innocent") or string.find(t, "sheriff") or string.find(t, "hero") or string.find(t, "murderer"))
and (string.find(t, "win") or string.find(t, "survived")) then
return true
end
return false
end
local function findAndApplyBanner(inst)
if isScriptDestroyed or (not activeColor and not isRainbow) then return end
if not inst or not inst.Parent or inst:IsDescendantOf(screenGui) then return end
local currentCol = isRainbow and Color3.fromHSV((os.clock() * 0.35) % 1, 0.85, 0.95) or activeColor
if inst:IsA("TextLabel") and isVictoryText(inst.Text) then
-- Walk up to the parent container that holds both the VICTORY! ribbon and the guns/knives on the sides
local p = inst.Parent
local bestContainer = p
local depth = 0
while p and p ~= playerGui and depth < 5 do
if p:IsA("GuiObject") then
local sz = p.AbsoluteSize
if sz.X >= 280 and sz.Y >= 24 and sz.Y <= 480 then
bestContainer = p
end
end
p = p.Parent
depth += 1
end
if bestContainer and bestContainer ~= playerGui then
collectAndRecolourBannerAndGuns(bestContainer, currentCol)
end
else
local n = string.lower(inst.Name)
if (string.find(n, "victory") or string.find(n, "roundend") or string.find(n, "endround") or string.find(n, "winbanner")) and inst:IsA("GuiObject") then
collectAndRecolourBannerAndGuns(inst, currentCol)
end
end
end
local watchedObjects = setmetatable({}, { __mode = "k" })
local function hookBannerCandidate(inst)
if watchedObjects[inst] or inst:IsDescendantOf(screenGui) then return end
watchedObjects[inst] = true
local n = string.lower(inst.Name)
if (string.find(n, "victory") or string.find(n, "roundend") or string.find(n, "endround") or string.find(n, "winbanner")) and inst:IsA("GuiObject") then
local c = inst:GetPropertyChangedSignal("Visible"):Connect(function()
if inst.Visible and (activeColor or isRainbow) then
task.defer(findAndApplyBanner, inst)
end
end)
table.insert(connections, c)
elseif inst:IsA("TextLabel") then
local c = inst:GetPropertyChangedSignal("Text"):Connect(function()
if activeColor or isRainbow then
task.defer(findAndApplyBanner, inst)
end
end)
table.insert(connections, c)
end
end
local function scanOnce()
if isScriptDestroyed or (not activeColor and not isRainbow) then return end
table.clear(activeBannerTargets)
for _, desc in ipairs(playerGui:GetDescendants()) do
if not desc:IsDescendantOf(screenGui) then
hookBannerCandidate(desc)
findAndApplyBanner(desc)
end
end
end
task.spawn(function()
for _, desc in ipairs(playerGui:GetDescendants()) do
hookBannerCandidate(desc)
end
end)
-- ==========================================
-- BUILD COLOUR BUTTONS (ON: / OFF:)
-- ==========================================
local function refreshButtons()
local theme = MENU_THEMES[currentThemeIdx]
for _, item in ipairs(buttonRefs) do
local isSelected = (item.ColorValue == "RAINBOW" and isRainbow) or (not isRainbow and activeColor == item.ColorValue)
if isSelected then
item.Button.Text = item.LabelName .. " [ ON: ]"
item.Button.BackgroundColor3 = theme.Active
item.Stroke.Color = Color3.fromRGB(255, 240, 240)
item.Stroke.Thickness = 2
else
item.Button.Text = item.LabelName .. " [ OFF: ]"
item.Button.BackgroundColor3 = theme.Btn
item.Stroke.Color = theme.Stroke
item.Stroke.Thickness = 1.5
end
end
end
for i, info in ipairs(COLORS) do
local btn = Instance.new("TextButton")
btn.Name = info.Name
btn.Size = UDim2.new(1, -6, 0, 35)
btn.LayoutOrder = i
btn.BackgroundColor3 = defaultTheme.Btn
btn.Text = info.Name .. " [ OFF: ]"
btn.TextColor3 = Color3.fromRGB(255, 245, 245)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 13
btn.Parent = scrollFrame
local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 9)
btnCorner.Parent = btn
local btnStroke = Instance.new("UIStroke")
btnStroke.Color = defaultTheme.Stroke
btnStroke.Thickness = 1.5
btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
btnStroke.Parent = btn
local swatch = Instance.new("Frame")
swatch.Size = UDim2.fromOffset(18, 18)
swatch.Position = UDim2.new(0, 10, 0.5, -9)
swatch.BackgroundColor3 = (info.Color == "RAINBOW") and Color3.fromRGB(255, 255, 255) or info.Color
swatch.BorderSizePixel = 0
swatch.Parent = btn
if info.Color == "RAINBOW" then
local rbGrad = Instance.new("UIGradient")
rbGrad.Rotation = 35
rbGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 30, 30)),
ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 165, 0)),
ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 235, 30)),
ColorSequenceKeypoint.new(0.6, Color3.fromRGB(30, 225, 85)),
ColorSequenceKeypoint.new(0.8, Color3.fromRGB(35, 135, 255)),
ColorSequenceKeypoint.new(1.0, Color3.fromRGB(195, 45, 255))
})
rbGrad.Parent = swatch
end
local swatchCorner = Instance.new("UICorner")
swatchCorner.CornerRadius = UDim.new(1, 0)
swatchCorner.Parent = swatch
local swatchStroke = Instance.new("UIStroke")
swatchStroke.Color = Color3.fromRGB(35, 5, 10)
swatchStroke.Thickness = 1.5
swatchStroke.Parent = swatch
table.insert(buttonRefs, {
Button = btn,
Stroke = btnStroke,
LabelName = info.Name,
ColorValue = info.Color
})
btn.MouseButton1Click:Connect(function()
if info.Color == "RAINBOW" then
if isRainbow then
isRainbow = false
activeColor = nil
else
isRainbow = true
activeColor = nil
scanOnce()
end
else
isRainbow = false
if activeColor == info.Color then
activeColor = nil
else
activeColor = info.Color
scanOnce()
end
end
refreshButtons()
end)
end
-- ==========================================
-- CHANGE MENU COLOUR THEME BUTTON (BOTTOM)
-- ==========================================
local function applyMenuTheme(theme)
mainFrame.BackgroundColor3 = theme.Main
mainStroke.Color = theme.Stroke
header.BackgroundColor3 = theme.Dark
headerCover.BackgroundColor3 = theme.Dark
headerDivider.BackgroundColor3 = theme.Stroke
minBtn.BackgroundColor3 = theme.Btn
minStroke.Color = theme.Stroke
closeBtn.BackgroundColor3 = theme.Dark
closeStroke.Color = theme.Stroke
scrollFrame.ScrollBarImageColor3 = theme.Stroke
bottomBar.BackgroundColor3 = theme.Dark
bottomCover.BackgroundColor3 = theme.Dark
bottomDivider.BackgroundColor3 = theme.Stroke
menuColorBtn.BackgroundColor3 = theme.Btn
menuColorStroke.Color = theme.Stroke
menuColorBtn.Text = "Menu Colour: " .. theme.Name .. " 🎨"
miniFrame.BackgroundColor3 = theme.Main
miniStroke.Color = theme.Stroke
plusBtn.BackgroundColor3 = theme.Btn
plusStroke.Color = theme.Stroke
miniCloseBtn.BackgroundColor3 = theme.Dark
miniCloseStroke.Color = theme.Stroke
refreshButtons()
end
menuColorBtn.MouseButton1Click:Connect(function()
currentThemeIdx = (currentThemeIdx % #MENU_THEMES) + 1
applyMenuTheme(MENU_THEMES[currentThemeIdx])
end)
-- ==========================================
-- WINDOW CONTROLS (MINIMIZE, +, X)
-- ==========================================
minBtn.MouseButton1Click:Connect(function()
mainFrame.Visible = false
miniFrame.Visible = true
end)
plusBtn.MouseButton1Click:Connect(function()
miniFrame.Visible = false
mainFrame.Visible = true
end)
local function destroyMenu()
isScriptDestroyed = true
activeColor = nil
isRainbow = false
for _, conn in ipairs(connections) do
if conn and conn.Connected then
conn:Disconnect()
end
end
table.clear(connections)
table.clear(activeBannerTargets)
if screenGui then
screenGui:Destroy()
end
end
closeBtn.MouseButton1Click:Connect(destroyMenu)
miniCloseBtn.MouseButton1Click:Connect(destroyMenu)
-- Listen for new victory banners
local descConn = playerGui.DescendantAdded:Connect(function(desc)
if isScriptDestroyed then return end
hookBannerCandidate(desc)
if activeColor or isRainbow then
task.defer(findAndApplyBanner, desc)
end
end)
table.insert(connections, descConn)
-- Lightweight Rainbow Updater
local rainbowConn = RunService.Heartbeat:Connect(function()
if isScriptDestroyed then return end
if isRainbow and #activeBannerTargets > 0 then
local rbCol = Color3.fromHSV((os.clock() * 0.35) % 1, 0.85, 0.95)
for i = #activeBannerTargets, 1, -1 do
local obj = activeBannerTargets[i]
if obj and obj.Parent then
paintSingleTarget(obj, rbCol)
else
table.remove(activeBannerTargets, i)
end
end
end
end)
table.insert(connections, rainbowConn)
