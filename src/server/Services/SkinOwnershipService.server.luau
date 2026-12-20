-- SkinOwnershipService
-- Checks whether a player owns a skin using Roblox Game Pass verification.
-- This is the single source of truth for skin ownership.
-- Clients never determine ownership — only this service does.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkinConfig = require(Shared.Config.SkinConfig)

local SkinOwnershipService = {}

-- Cache ownership per player per skin to avoid repeated API calls
-- Format: { [userId]: { [skinId]: boolean } }
local ownershipCache: { [number]: { [string]: boolean } } = {}

-- Clears cache when player leaves
Players.PlayerRemoving:Connect(function(player: Player)
	ownershipCache[player.UserId] = nil
end)

-- Returns true if the player owns the given skin.
-- Free skins are always owned. Paid skins require Game Pass ownership.
function SkinOwnershipService.playerOwnsSkin(player: Player, skinId: string): boolean
	local skin = SkinConfig.getSkin(skinId)
	if not skin then
		warn("SkinOwnershipService: unknown skinId '" .. skinId .. "'")
		return false
	end

	-- Free skins are always owned
	if SkinConfig.isFree(skinId) then
		return true
	end

	-- Check cache first
	if ownershipCache[player.UserId] and ownershipCache[player.UserId][skinId] ~= nil then
		return ownershipCache[player.UserId][skinId]
	end

	-- Game Pass ID must be set before purchase works
	if skin.gamePassId == 0 then
		-- Game Pass not yet created — treat as not owned in production
		-- During development, return false so the UI shows BUY correctly
		warn("SkinOwnershipService: gamePassId for '" .. skinId .. "' is not set — returning false")
		return false
	end

	-- Check Roblox Game Pass ownership
	local success, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, skin.gamePassId)
	end)

	if not success then
		warn("SkinOwnershipService: failed to check ownership for '" .. skinId .. "' — " .. tostring(owns))
		return false
	end

	-- Cache the result
	if not ownershipCache[player.UserId] then
		ownershipCache[player.UserId] = {}
	end
	ownershipCache[player.UserId][skinId] = owns

	return owns
end

-- Returns a table of all skin IDs that the player owns
function SkinOwnershipService.getOwnedSkins(player: Player): { string }
	local owned = {}

	for _, skinId in ipairs(SkinConfig.DisplayOrder) do
		if SkinOwnershipService.playerOwnsSkin(player, skinId) then
			table.insert(owned, skinId)
		end
	end

	return owned
end

-- Invalidates the cache for a specific skin after a purchase
function SkinOwnershipService.invalidateCache(player: Player, skinId: string)
	if ownershipCache[player.UserId] then
		ownershipCache[player.UserId][skinId] = nil
	end
end

print("SkinOwnershipService: ready")

return SkinOwnershipService
