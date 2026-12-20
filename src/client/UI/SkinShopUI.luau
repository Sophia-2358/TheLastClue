-- SkinShopUI
-- Victorian wardrobe shop interface for The Last Clue.
-- Three-panel layout: skin list (left), 3D preview (center), details (right).
-- Uses ViewportFrame for 3D character previews.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkinConfig = require(Shared.Config.SkinConfig)
local SkinShopController = require(script.Parent.Parent.Controllers.SkinShopController)

-- ============================================================
-- Color palette — Victorian wardrobe
-- ============================================================

local BG_DARK      = Color3.fromRGB(18, 14, 12)
local BG_PANEL     = Color3.fromRGB(28, 22, 18)
local BG_CARD      = Color3.fromRGB(38, 30, 24)
local BG_CARD_SEL  = Color3.fromRGB(55, 42, 30)
local GOLD         = Color3.fromRGB(200, 160, 60)
local GOLD_LIGHT   = Color3.fromRGB(230, 195, 100)
local TEXT_PRIMARY = Color3.fromRGB(230, 220, 200)
local TEXT_MUTED   = Color3.fromRGB(150, 140, 125)
local TEXT_GOLD    = Color3.fromRGB(220, 180, 80)
local BTN_BUY      = Color3.fromRGB(140, 100, 20)
local BTN_EQUIP    = Color3.fromRGB(30, 80, 50)
local BTN_EQUIPPED = Color3.fromRGB(20, 55, 35)
local BTN_AVATAR   = Color3.fromRGB(50, 45, 40)
local BTN_CLOSE    = Color3.fromRGB(80, 25, 20)

-- ============================================================
-- Root ScreenGui
-- ============================================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SkinShopUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 50
screenGui.Enabled = false
screenGui.Parent = playerGui

-- Dark overlay
local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.45
overlay.BorderSizePixel = 0
overlay.Parent = screenGui

-- ============================================================
-- Main window
-- ============================================================

local window = Instance.new("Frame")
window.Name = "ShopWindow"
window.Size = UDim2.new(0, 920, 0, 580)
window.Position = UDim2.new(0.5, -460, 0.5, -290)
window.BackgroundColor3 = BG_DARK
window.BorderSizePixel = 0
window.Parent = screenGui

local windowCorner = Instance.new("UICorner")
windowCorner.CornerRadius = UDim.new(0, 10)
windowCorner.Parent = window

-- Gold border stroke
local windowStroke = Instance.new("UIStroke")
windowStroke.Color = GOLD
windowStroke.Thickness = 1.5
windowStroke.Transparency = 0.5
windowStroke.Parent = window

-- ============================================================
-- Header
-- ============================================================

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 52)
header.BackgroundColor3 = BG_PANEL
header.BorderSizePixel = 0
header.Parent = window

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 10)
headerCorner.Parent = header

local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(1, -60, 1, 0)
headerTitle.Position = UDim2.new(0, 20, 0, 0)
headerTitle.BackgroundTransparency = 1
headerTitle.TextColor3 = GOLD_LIGHT
headerTitle.TextSize = 18
headerTitle.Font = Enum.Font.GothamBold
headerTitle.Text = "THE LAST CLUE  —  CHARACTER COLLECTION"
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 36, 0, 36)
closeBtn.Position = UDim2.new(1, -46, 0, 8)
closeBtn.BackgroundColor3 = BTN_CLOSE
closeBtn.TextColor3 = TEXT_PRIMARY
closeBtn.TextSize = 16
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "✕"
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0, 6)
closeBtnCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
	SkinShopController.closeShop()
end)

-- ============================================================
-- Left panel — skin list
-- ============================================================

local leftPanel = Instance.new("ScrollingFrame")
leftPanel.Name = "SkinList"
leftPanel.Size = UDim2.new(0, 220, 0, 510)
leftPanel.Position = UDim2.new(0, 10, 0, 60)
leftPanel.BackgroundColor3 = BG_PANEL
leftPanel.BorderSizePixel = 0
leftPanel.ScrollBarThickness = 4
leftPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
leftPanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
leftPanel.Parent = window

local leftCorner = Instance.new("UICorner")
leftCorner.CornerRadius = UDim.new(0, 8)
leftCorner.Parent = leftPanel

local leftLayout = Instance.new("UIListLayout")
leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
leftLayout.Padding = UDim.new(0, 4)
leftLayout.Parent = leftPanel

local leftPadding = Instance.new("UIPadding")
leftPadding.PaddingTop = UDim.new(0, 6)
leftPadding.PaddingLeft = UDim.new(0, 6)
leftPadding.PaddingRight = UDim.new(0, 6)
leftPadding.Parent = leftPanel

-- ============================================================
-- Center panel — 3D viewport preview
-- ============================================================

local centerPanel = Instance.new("Frame")
centerPanel.Name = "PreviewPanel"
centerPanel.Size = UDim2.new(0, 340, 0, 510)
centerPanel.Position = UDim2.new(0, 238, 0, 60)
centerPanel.BackgroundColor3 = BG_PANEL
centerPanel.BorderSizePixel = 0
centerPanel.Parent = window

local centerCorner = Instance.new("UICorner")
centerCorner.CornerRadius = UDim.new(0, 8)
centerCorner.Parent = centerPanel

-- ViewportFrame for 3D preview
local viewport = Instance.new("ViewportFrame")
viewport.Name = "Viewport"
viewport.Size = UDim2.new(1, -20, 1, -60)
viewport.Position = UDim2.new(0, 10, 0, 10)
viewport.BackgroundColor3 = Color3.fromRGB(12, 10, 8)
viewport.BorderSizePixel = 0
viewport.LightDirection = Vector3.new(-1, -2, -1)
viewport.LightColor = Color3.fromRGB(255, 210, 160)
viewport.Ambient = Color3.fromRGB(60, 50, 40)
viewport.Parent = centerPanel

local viewportCorner = Instance.new("UICorner")
viewportCorner.CornerRadius = UDim.new(0, 6)
viewportCorner.Parent = viewport

-- Preview camera
local previewCamera = Instance.new("Camera")
previewCamera.FieldOfView = 45
previewCamera.Parent = viewport
viewport.CurrentCamera = previewCamera

-- Preview label at bottom of center panel
local previewLabel = Instance.new("TextLabel")
previewLabel.Size = UDim2.new(1, -20, 0, 40)
previewLabel.Position = UDim2.new(0, 10, 1, -50)
previewLabel.BackgroundTransparency = 1
previewLabel.TextColor3 = TEXT_GOLD
previewLabel.TextSize = 13
previewLabel.Font = Enum.Font.GothamMedium
previewLabel.Text = ""
previewLabel.TextXAlignment = Enum.TextXAlignment.Center
previewLabel.Parent = centerPanel

-- ============================================================
-- Right panel — skin details and actions
-- ============================================================

local rightPanel = Instance.new("Frame")
rightPanel.Name = "DetailsPanel"
rightPanel.Size = UDim2.new(0, 310, 0, 510)
rightPanel.Position = UDim2.new(0, 586, 0, 60)
rightPanel.BackgroundColor3 = BG_PANEL
rightPanel.BorderSizePixel = 0
rightPanel.Parent = window

local rightCorner = Instance.new("UICorner")
rightCorner.CornerRadius = UDim.new(0, 8)
rightCorner.Parent = rightPanel

local function makeDetailLabel(name: string, posY: number, size: number, color: Color3, font: Enum.Font, text: string): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Name = name
	lbl.Size = UDim2.new(1, -24, 0, size + 10)
	lbl.Position = UDim2.new(0, 12, 0, posY)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color
	lbl.TextSize = size
	lbl.Font = font
	lbl.Text = text
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.Parent = rightPanel
	return lbl
end

local detailName        = makeDetailLabel("DetailName",        16,  20, GOLD_LIGHT,   Enum.Font.GothamBold,   "")
local detailRarity      = makeDetailLabel("DetailRarity",      46,  13, TEXT_MUTED,   Enum.Font.GothamMedium, "")
local detailGender      = makeDetailLabel("DetailGender",      66,  13, TEXT_MUTED,   Enum.Font.Gotham,       "")
local detailDescription = makeDetailLabel("DetailDescription", 92,  13, TEXT_PRIMARY, Enum.Font.Gotham,       "")
local detailPersonality = makeDetailLabel("DetailPersonality", 200, 12, TEXT_MUTED,   Enum.Font.GothamMedium, "")

-- Divider
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 310)
divider.BackgroundColor3 = GOLD
divider.BackgroundTransparency = 0.7
divider.BorderSizePixel = 0
divider.Parent = rightPanel

-- Price display
local priceLabel = makeDetailLabel("PriceLabel", 320, 22, GOLD_LIGHT, Enum.Font.GothamBold, "")

-- Status label (OWNED / NOT OWNED)
local statusLabel = makeDetailLabel("StatusLabel", 352, 13, TEXT_MUTED, Enum.Font.GothamMedium, "")

-- Action buttons
local function makeActionButton(name: string, posY: number, color: Color3, text: string): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, -24, 0, 40)
	btn.Position = UDim2.new(0, 12, 0, posY)
	btn.BackgroundColor3 = color
	btn.TextColor3 = TEXT_PRIMARY
	btn.TextSize = 14
	btn.Font = Enum.Font.GothamBold
	btn.Text = text
	btn.BorderSizePixel = 0
	btn.Parent = rightPanel

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn

	return btn
end

local buyButton     = makeActionButton("BuyButton",     385, BTN_BUY,     "BUY")
local equipButton   = makeActionButton("EquipButton",   433, BTN_EQUIP,   "EQUIP")
local avatarButton  = makeActionButton("AvatarButton",  481, BTN_AVATAR,  "USE MY AVATAR")

-- ============================================================
-- Preview model management
-- ============================================================

local currentPreviewModel: Model? = nil
local previewRotation = 0
local isRotating = true

local function clearPreview()
	if currentPreviewModel then
		currentPreviewModel:Destroy()
		currentPreviewModel = nil
	end
end

-- Creates a simple character model in the viewport using skin colors
local function buildPreviewModel(skin: SkinConfig.Skin): Model
	local model = Instance.new("Model")
	model.Name = "PreviewCharacter"

	local function addPart(name: string, size: Vector3, cframe: CFrame, color: Color3): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = cframe
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.Parent = model
		return part
	end

	local c = skin.bodyColors
	local origin = CFrame.new(0, 0, 0)

	-- Body parts (simplified humanoid proportions)
	local torso  = addPart("Torso",    Vector3.new(2, 2, 1),     origin * CFrame.new(0, 3, 0),    c.torso)
	local head   = addPart("Head",     Vector3.new(1.3, 1.3, 1.3), origin * CFrame.new(0, 4.8, 0), c.head)
	addPart("LeftArm",  Vector3.new(1, 2, 1),    origin * CFrame.new(-1.5, 3, 0),  c.leftArm)
	addPart("RightArm", Vector3.new(1, 2, 1),    origin * CFrame.new(1.5, 3, 0),   c.rightArm)
	addPart("LeftLeg",  Vector3.new(1, 2, 1),    origin * CFrame.new(-0.5, 1, 0),  c.leftLeg)
	addPart("RightLeg", Vector3.new(1, 2, 1),    origin * CFrame.new(0.5, 1, 0),   c.rightLeg)

	-- Simple face dots
	addPart("EyeL", Vector3.new(0.2, 0.2, 0.2), origin * CFrame.new(-0.3, 4.9, -0.6), Color3.fromRGB(30, 30, 30))
	addPart("EyeR", Vector3.new(0.2, 0.2, 0.2), origin * CFrame.new(0.3, 4.9, -0.6),  Color3.fromRGB(30, 30, 30))

	model.PrimaryPart = torso
	model.Parent = viewport

	return model
end

-- Updates the viewport camera to frame the model
local function frameModel()
	previewCamera.CFrame = CFrame.lookAt(
		Vector3.new(0, 3, 7),
		Vector3.new(0, 3, 0)
	)
end

-- ============================================================
-- Skin card management
-- ============================================================

local skinCards: { [string]: Frame } = {}
local selectedSkinId: string = "rookie"

local function updateCardSelection(skinId: string)
	for id, card in pairs(skinCards) do
		card.BackgroundColor3 = if id == skinId then BG_CARD_SEL else BG_CARD
	end
end

local function updateDetailsPanel(skinId: string)
	local skin = SkinConfig.getSkin(skinId)
	if not skin then return end

	local owned = SkinShopController.playerOwnsSkin(skinId)
	local equipped = SkinShopController.getEquippedSkin() == skinId

	detailName.Text        = skin.name
	detailRarity.Text      = skin.rarity:upper() .. "  ·  " .. skin.gender:upper()
	detailRarity.TextColor3 = SkinConfig.getRarityColor(skin.rarity)
	detailGender.Text      = skin.gender
	detailDescription.Text = skin.description
	detailPersonality.Text = "\"" .. skin.personality .. "\""
	previewLabel.Text      = skin.previewLabel

	if skin.price == 0 then
		priceLabel.Text = "FREE"
		priceLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
	else
		priceLabel.Text = "R$  " .. skin.price
		priceLabel.TextColor3 = GOLD_LIGHT
	end

	if owned then
		statusLabel.Text = "✓  You own this skin"
		statusLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
	else
		statusLabel.Text = "✗  Not in your collection"
		statusLabel.TextColor3 = Color3.fromRGB(200, 100, 100)
	end

	-- Button states
	buyButton.Visible   = not owned and skin.price > 0
	equipButton.Visible = owned and not equipped
	equipButton.Text    = "EQUIP"
	equipButton.BackgroundColor3 = BTN_EQUIP

	if equipped then
		equipButton.Visible = true
		equipButton.Text = "✓  EQUIPPED"
		equipButton.BackgroundColor3 = BTN_EQUIPPED
	end

	avatarButton.Visible = skinId ~= "rookie"
end

local function selectSkin(skinId: string)
	selectedSkinId = skinId
	updateCardSelection(skinId)
	updateDetailsPanel(skinId)

	-- Update preview
	clearPreview()
	local skin = SkinConfig.getSkin(skinId)
	if skin then
		currentPreviewModel = buildPreviewModel(skin)
		frameModel()
		isRotating = true
		previewRotation = 0
	end
end

-- ============================================================
-- Build skin cards in left panel
-- ============================================================

local function buildSkinCards()
	-- Clear existing cards
	for _, child in ipairs(leftPanel:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextButton") then
			child:Destroy()
		end
	end
	skinCards = {}

	for order, skinId in ipairs(SkinConfig.DisplayOrder) do
		local skin = SkinConfig.getSkin(skinId)
		if not skin then continue end

		local owned = SkinShopController.playerOwnsSkin(skinId)
		local equipped = SkinShopController.getEquippedSkin() == skinId

		local card = Instance.new("TextButton")
		card.Name = "Card_" .. skinId
		card.Size = UDim2.new(1, 0, 0, 68)
		card.BackgroundColor3 = BG_CARD
		card.Text = ""
		card.LayoutOrder = order
		card.BorderSizePixel = 0
		card.Parent = leftPanel

		local cardCorner = Instance.new("UICorner")
		cardCorner.CornerRadius = UDim.new(0, 6)
		cardCorner.Parent = card

		-- Color swatch
		local swatch = Instance.new("Frame")
		swatch.Size = UDim2.new(0, 8, 1, -16)
		swatch.Position = UDim2.new(0, 8, 0, 8)
		swatch.BackgroundColor3 = SkinConfig.getRarityColor(skin.rarity)
		swatch.BorderSizePixel = 0
		swatch.Parent = card

		local swatchCorner = Instance.new("UICorner")
		swatchCorner.CornerRadius = UDim.new(1, 0)
		swatchCorner.Parent = swatch

		-- Name
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, -50, 0, 22)
		nameLabel.Position = UDim2.new(0, 24, 0, 8)
		nameLabel.BackgroundTransparency = 1
		nameLabel.TextColor3 = TEXT_PRIMARY
		nameLabel.TextSize = 13
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.Text = skin.name
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		nameLabel.Parent = card

		-- Rarity
		local rarityLabel = Instance.new("TextLabel")
		rarityLabel.Size = UDim2.new(1, -50, 0, 16)
		rarityLabel.Position = UDim2.new(0, 24, 0, 30)
		rarityLabel.BackgroundTransparency = 1
		rarityLabel.TextColor3 = SkinConfig.getRarityColor(skin.rarity)
		rarityLabel.TextSize = 11
		rarityLabel.Font = Enum.Font.GothamMedium
		rarityLabel.Text = skin.rarity:upper()
		rarityLabel.TextXAlignment = Enum.TextXAlignment.Left
		rarityLabel.Parent = card

		-- Price or owned badge
		local badgeLabel = Instance.new("TextLabel")
		badgeLabel.Size = UDim2.new(1, -24, 0, 16)
		badgeLabel.Position = UDim2.new(0, 24, 0, 48)
		badgeLabel.BackgroundTransparency = 1
		badgeLabel.TextSize = 11
		badgeLabel.Font = Enum.Font.Gotham
		badgeLabel.TextXAlignment = Enum.TextXAlignment.Left
		badgeLabel.Parent = card

		if equipped then
			badgeLabel.Text = "✓ Equipped"
			badgeLabel.TextColor3 = Color3.fromRGB(100, 220, 100)
		elseif owned then
			badgeLabel.Text = "✓ Owned"
			badgeLabel.TextColor3 = Color3.fromRGB(80, 180, 80)
		elseif skin.price == 0 then
			badgeLabel.Text = "Free"
			badgeLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
		else
			badgeLabel.Text = "R$ " .. skin.price
			badgeLabel.TextColor3 = GOLD
		end

		card.MouseButton1Click:Connect(function()
			selectSkin(skinId)
		end)

		skinCards[skinId] = card
	end
end

-- ============================================================
-- Button handlers
-- ============================================================

buyButton.MouseButton1Click:Connect(function()
	SkinShopController.requestPurchase(selectedSkinId)
end)

equipButton.MouseButton1Click:Connect(function()
	if SkinShopController.getEquippedSkin() ~= selectedSkinId then
		SkinShopController.requestEquip(selectedSkinId)
	end
end)

avatarButton.MouseButton1Click:Connect(function()
	SkinShopController.requestRestoreAvatar()
end)

-- ============================================================
-- Preview rotation loop
-- ============================================================

RunService.RenderStepped:Connect(function(dt: number)
	if not isRotating then return end
	if not currentPreviewModel then return end
	if not currentPreviewModel.PrimaryPart then return end

	previewRotation += dt * 30 -- degrees per second
	currentPreviewModel:SetPrimaryPartCFrame(
		CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(previewRotation), 0)
	)
end)

-- ============================================================
-- Shop open / close handlers
-- ============================================================

SkinShopController.onShopOpened.Event:Connect(function()
	screenGui.Enabled = true
	buildSkinCards()
	selectSkin(selectedSkinId)
end)

SkinShopController.onShopClosed.Event:Connect(function()
	screenGui.Enabled = false
	clearPreview()
end)

-- Refresh UI when ownership updates
SkinShopController.onOwnershipUpdated.Event:Connect(function()
	buildSkinCards()
	updateDetailsPanel(selectedSkinId)
end)

-- Update equipped state in UI
SkinShopController.onSkinEquipped.Event:Connect(function(skinId: string)
	buildSkinCards()
	if selectedSkinId == skinId then
		updateDetailsPanel(skinId)
	end
end)

-- Show purchase result
SkinShopController.onPurchaseResult.Event:Connect(function(result: any)
	statusLabel.Text = result.message
	statusLabel.TextColor3 = if result.success
		then Color3.fromRGB(100, 220, 100)
		else Color3.fromRGB(220, 100, 100)
end)

print("SkinShopUI: ready")

return {}
