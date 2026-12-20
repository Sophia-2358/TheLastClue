-- SkinShopService
-- Handles all server-side skin shop operations.
-- Validates ownership, processes equip requests, and triggers purchase prompts.
-- Clients never determine ownership or apply appearances directly.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkinConfig = require(Shared.Config.SkinConfig)

local remotes = ReplicatedStorage:WaitForChild("Remotes")

-- Create shop remotes
local RequestOwnedSkins = Instance.new("RemoteFunction")
RequestOwnedSkins.Name = "RequestOwnedSkins"
RequestOwnedSkins.Parent = remotes

local RequestEquipSkin = Instance.new("RemoteEvent")
RequestEquipSkin.Name = "RequestEquipSkin"
RequestEquipSkin.Parent = remotes

local RequestPurchaseSkin = Instance.new("RemoteEvent")
RequestPurchaseSkin.Name = "RequestPurchaseSkin"
RequestPurchaseSkin.Parent = remotes

local SkinEquipped = Instance.new("RemoteEvent")
SkinEquipped.Name = "SkinEquipped"
SkinEquipped.Parent = remotes

local SkinPurchaseResult = Instance.new("RemoteEvent")
SkinPurchaseResult.Name = "SkinPurchaseResult"
SkinPurchaseResult.Parent = remotes

-- Lazy-require services to avoid circular dependencies
local function getSkinOwnershipService()
	return require(script.Parent.SkinOwnershipService)
end

local function getCharacterAppearanceService()
	return require(script.Parent.CharacterAppearanceService)
end

-- Tracks currently equipped skin per player
local equippedSkins: { [number]: string } = {}

-- Rate limiting — prevent spam requests
local lastRequestTime: { [number]: number } = {}
local REQUEST_COOLDOWN = 0.5

local function isRateLimited(player: Player): boolean
	local now = tick()
	local last = lastRequestTime[player.UserId] or 0
	if now - last < REQUEST_COOLDOWN then
		return true
	end
	lastRequestTime[player.UserId] = now
	return false
end

-- ============================================================
-- RemoteFunction: Client requests list of owned skins
-- ============================================================

RequestOwnedSkins.OnServerInvoke = function(player: Player)
	local ownershipService = getSkinOwnershipService()
	local owned = ownershipService.getOwnedSkins(player)
	local equipped = equippedSkins[player.UserId] or "rookie"

	return {
		owned = owned,
		equipped = equipped,
	}
end

-- ============================================================
-- RemoteEvent: Client requests to equip a skin
-- ============================================================

RequestEquipSkin.OnServerEvent:Connect(function(player: Player, skinId: any)
	if isRateLimited(player) then return end

	-- Validate skinId type
	if typeof(skinId) ~= "string" then
		warn("SkinShopService: invalid skinId from " .. player.Name)
		return
	end

	-- Validate skinId exists in config
	if not SkinConfig.getSkin(skinId) then
		warn("SkinShopService: unknown skinId '" .. skinId .. "' from " .. player.Name)
		return
	end

	-- Verify ownership
	local ownershipService = getSkinOwnershipService()
	if not ownershipService.playerOwnsSkin(player, skinId) then
		warn("SkinShopService: " .. player.Name .. " tried to equip unowned skin '" .. skinId .. "'")
		return
	end

	-- Apply the skin
	local appearanceService = getCharacterAppearanceService()
	local success = appearanceService.applySkin(player, skinId)

	if success then
		equippedSkins[player.UserId] = skinId
		SkinEquipped:FireClient(player, skinId)
		print("SkinShopService: " .. player.Name .. " equipped skin '" .. skinId .. "'")
	end
end)

-- ============================================================
-- RemoteEvent: Client requests to purchase a skin
-- ============================================================

RequestPurchaseSkin.OnServerEvent:Connect(function(player: Player, skinId: any)
	if isRateLimited(player) then return end

	if typeof(skinId) ~= "string" then return end

	local skin = SkinConfig.getSkin(skinId)
	if not skin then
		warn("SkinShopService: unknown skinId '" .. skinId .. "' purchase request from " .. player.Name)
		return
	end

	-- Free skins cannot be purchased
	if SkinConfig.isFree(skinId) then
		warn("SkinShopService: " .. player.Name .. " tried to purchase free skin '" .. skinId .. "'")
		return
	end

	-- Game Pass must be configured
	if skin.gamePassId == 0 then
		SkinPurchaseResult:FireClient(player, {
			success = false,
			skinId = skinId,
			message = "This skin is not yet available for purchase.",
		})
		return
	end

	-- Prompt the player to purchase the Game Pass
	-- The actual purchase is handled by Roblox — we just trigger the prompt
	local success, err = pcall(function()
		MarketplaceService:PromptGamePassPurchase(player, skin.gamePassId)
	end)

	if not success then
		warn("SkinShopService: failed to prompt purchase for '" .. skinId .. "' — " .. tostring(err))
	end
end)

-- ============================================================
-- Handle Game Pass purchase completion
-- ============================================================

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, gamePassId: number, wasPurchased: boolean)
	if not wasPurchased then return end

	-- Find which skin this Game Pass belongs to
	local purchasedSkinId: string? = nil
	for skinId, skin in pairs(SkinConfig.Skins) do
		if skin.gamePassId == gamePassId then
			purchasedSkinId = skinId
			break
		end
	end

	if not purchasedSkinId then
		warn("SkinShopService: purchased unknown gamePassId " .. gamePassId)
		return
	end

	-- Invalidate cache so ownership is re-checked
	local ownershipService = getSkinOwnershipService()
	ownershipService.invalidateCache(player, purchasedSkinId)

	-- Notify client of successful purchase
	SkinPurchaseResult:FireClient(player, {
		success = true,
		skinId = purchasedSkinId,
		message = "Purchase successful. " .. SkinConfig.getSkin(purchasedSkinId).name .. " is now yours.",
	})

	print("SkinShopService: " .. player.Name .. " purchased skin '" .. purchasedSkinId .. "'")
end)

-- ============================================================
-- Clean up on player leave
-- ============================================================

Players.PlayerRemoving:Connect(function(player: Player)
	equippedSkins[player.UserId] = nil
	lastRequestTime[player.UserId] = nil
end)

print("SkinShopService: ready")
