-- SkinShopController
-- Handles client-side skin shop logic.
-- Communicates with SkinShopService on the server for ownership and equip requests.
-- Opens the shop when the player approaches the SHOP sign in the lobby.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkinConfig = require(Shared.Config.SkinConfig)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local RequestOwnedSkins  = remotes:WaitForChild("RequestOwnedSkins")
local RequestEquipSkin   = remotes:WaitForChild("RequestEquipSkin")
local RequestPurchaseSkin = remotes:WaitForChild("RequestPurchaseSkin")
local SkinEquipped       = remotes:WaitForChild("SkinEquipped")
local SkinPurchaseResult = remotes:WaitForChild("SkinPurchaseResult")

local SkinShopController = {}

-- ============================================================
-- State
-- ============================================================

local ownedSkins: { string } = { "rookie" }
local equippedSkinId: string = "rookie"
local isShopOpen = false

-- BindableEvents for UI to listen to
local onShopOpenedEvent  = Instance.new("BindableEvent")
local onShopClosedEvent  = Instance.new("BindableEvent")
local onOwnershipUpdated = Instance.new("BindableEvent")
local onSkinEquippedEvent = Instance.new("BindableEvent")
local onPurchaseResultEvent = Instance.new("BindableEvent")

SkinShopController.onShopOpened      = onShopOpenedEvent
SkinShopController.onShopClosed      = onShopClosedEvent
SkinShopController.onOwnershipUpdated = onOwnershipUpdated
SkinShopController.onSkinEquipped    = onSkinEquippedEvent
SkinShopController.onPurchaseResult  = onPurchaseResultEvent

-- ============================================================
-- Ownership helpers
-- ============================================================

function SkinShopController.playerOwnsSkin(skinId: string): boolean
	for _, id in ipairs(ownedSkins) do
		if id == skinId then return true end
	end
	return false
end

function SkinShopController.getEquippedSkin(): string
	return equippedSkinId
end

function SkinShopController.getOwnedSkins(): { string }
	return ownedSkins
end

-- ============================================================
-- Fetch ownership from server
-- ============================================================

function SkinShopController.refreshOwnership()
	local result = RequestOwnedSkins:InvokeServer()
	if result then
		ownedSkins = result.owned or { "rookie" }
		equippedSkinId = result.equipped or "rookie"
		onOwnershipUpdated:Fire(ownedSkins, equippedSkinId)
	end
end

-- ============================================================
-- Shop open / close
-- ============================================================

function SkinShopController.openShop()
	if isShopOpen then return end
	isShopOpen = true

	-- Refresh ownership every time the shop opens
	SkinShopController.refreshOwnership()

	onShopOpenedEvent:Fire()
	print("SkinShopController: shop opened")
end

function SkinShopController.closeShop()
	if not isShopOpen then return end
	isShopOpen = false
	onShopClosedEvent:Fire()
	print("SkinShopController: shop closed")
end

function SkinShopController.isOpen(): boolean
	return isShopOpen
end

-- ============================================================
-- Equip request
-- ============================================================

function SkinShopController.requestEquip(skinId: string)
	if not SkinShopController.playerOwnsSkin(skinId) then
		warn("SkinShopController: cannot equip unowned skin '" .. skinId .. "'")
		return
	end
	RequestEquipSkin:FireServer(skinId)
	print("SkinShopController: requested equip '" .. skinId .. "'")
end

-- ============================================================
-- Purchase request
-- ============================================================

function SkinShopController.requestPurchase(skinId: string)
	local skin = SkinConfig.getSkin(skinId)
	if not skin then return end

	if SkinConfig.isFree(skinId) then
		warn("SkinShopController: '" .. skinId .. "' is free, no purchase needed")
		return
	end

	RequestPurchaseSkin:FireServer(skinId)
	print("SkinShopController: requested purchase '" .. skinId .. "'")
end

-- ============================================================
-- Restore original avatar
-- ============================================================

function SkinShopController.requestRestoreAvatar()
	RequestEquipSkin:FireServer("rookie")
	print("SkinShopController: requested avatar restore")
end

-- ============================================================
-- Server event handlers
-- ============================================================

SkinEquipped.OnClientEvent:Connect(function(skinId: string)
	equippedSkinId = skinId
	onSkinEquippedEvent:Fire(skinId)
	print("SkinShopController: skin equipped — " .. skinId)
end)

SkinPurchaseResult.OnClientEvent:Connect(function(result: any)
	if result.success then
		-- Refresh ownership after successful purchase
		SkinShopController.refreshOwnership()
	end
	onPurchaseResultEvent:Fire(result)
	print("SkinShopController: purchase result — " .. tostring(result.success) .. " | " .. result.message)
end)

-- ============================================================
-- Proximity detection — open shop when near SHOP sign
-- ============================================================

local SHOP_TRIGGER_DISTANCE = 12

task.spawn(function()
	local shopButton = workspace:WaitForChild("ShopButton", 15)
	if not shopButton then
		print("SkinShopController: no ShopButton found in workspace")
		return
	end

	-- Also handle ProximityPrompt if it exists
	local prompt = shopButton:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Triggered:Connect(function()
			SkinShopController.openShop()
		end)
		return
	end

	-- Fallback: distance-based detection
	local wasNearby = false
	while true do
		task.wait(0.2)
		local character = player.Character
		if not character then continue end

		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then continue end

		local distance = (root.Position - shopButton.Position).Magnitude
		local isNearby = distance <= SHOP_TRIGGER_DISTANCE

		if isNearby and not wasNearby then
			SkinShopController.openShop()
		elseif not isNearby and wasNearby and isShopOpen then
			SkinShopController.closeShop()
		end

		wasNearby = isNearby
	end
end)

print("SkinShopController: ready")

return SkinShopController
