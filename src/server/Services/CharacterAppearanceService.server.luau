-- CharacterAppearanceService
-- Applies a skin's appearance to a player's character.
-- Only called after SkinOwnershipService confirms the player owns the skin.
-- Preserves R15 rig and existing movement/animation compatibility.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SkinConfig = require(Shared.Config.SkinConfig)

local CharacterAppearanceService = {}

-- Stores each player's original appearance description so we can restore it
local originalAppearances: { [number]: { bodyColors: { [string]: Color3 } } } = {}

-- Saves the player's original body colors before any skin is applied
local function saveOriginalAppearance(player: Player, character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if not bodyColors then return end

	originalAppearances[player.UserId] = {
		bodyColors = {
			head      = bodyColors.HeadColor3,
			torso     = bodyColors.TorsoColor3,
			leftArm   = bodyColors.LeftArmColor3,
			rightArm  = bodyColors.RightArmColor3,
			leftLeg   = bodyColors.LeftLegColor3,
			rightLeg  = bodyColors.RightLegColor3,
		}
	}
end

-- Applies body colors from a skin to the character
local function applyBodyColors(character: Model, colors: { [string]: Color3 })
	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if not bodyColors then
		bodyColors = Instance.new("BodyColors")
		bodyColors.Parent = character
	end

	bodyColors.HeadColor3     = colors.head
	bodyColors.TorsoColor3    = colors.torso
	bodyColors.LeftArmColor3  = colors.leftArm
	bodyColors.RightArmColor3 = colors.rightArm
	bodyColors.LeftLegColor3  = colors.leftLeg
	bodyColors.RightLegColor3 = colors.rightLeg
end

-- Removes all currently equipped accessories from the character
local function clearAccessories(character: Model)
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") then
			child:Destroy()
		end
	end
end

-- Applies a skin to a player's character
-- Returns true if successful, false otherwise
function CharacterAppearanceService.applySkin(player: Player, skinId: string): boolean
	local character = player.Character
	if not character then
		warn("CharacterAppearanceService: no character for " .. player.Name)
		return false
	end

	local skin = SkinConfig.getSkin(skinId)
	if not skin then
		warn("CharacterAppearanceService: unknown skinId '" .. skinId .. "'")
		return false
	end

	-- Save original appearance on first application
	if not originalAppearances[player.UserId] then
		saveOriginalAppearance(player, character)
	end

	-- Apply body colors
	applyBodyColors(character, skin.bodyColors)

	-- Clear existing accessories before applying new ones
	clearAccessories(character)

	-- Apply shirt if asset exists
	if skin.shirtAssetId ~= 0 then
		local existingShirt = character:FindFirstChildOfClass("Shirt")
		if existingShirt then
			existingShirt.ShirtTemplate = "rbxassetid://" .. skin.shirtAssetId
		else
			local shirt = Instance.new("Shirt")
			shirt.ShirtTemplate = "rbxassetid://" .. skin.shirtAssetId
			shirt.Parent = character
		end
	end

	-- Apply pants if asset exists
	if skin.pantsAssetId ~= 0 then
		local existingPants = character:FindFirstChildOfClass("Pants")
		if existingPants then
			existingPants.PantsTemplate = "rbxassetid://" .. skin.pantsAssetId
		else
			local pants = Instance.new("Pants")
			pants.PantsTemplate = "rbxassetid://" .. skin.pantsAssetId
			pants.Parent = character
		end
	end

	print("CharacterAppearanceService: applied skin '" .. skinId .. "' to " .. player.Name)
	return true
end

-- Restores the player's original Roblox avatar appearance
function CharacterAppearanceService.restoreOriginal(player: Player): boolean
	local character = player.Character
	if not character then return false end

	local original = originalAppearances[player.UserId]
	if not original then
		warn("CharacterAppearanceService: no saved original appearance for " .. player.Name)
		return false
	end

	applyBodyColors(character, original.bodyColors)
	clearAccessories(character)

	-- Remove custom shirt and pants
	local shirt = character:FindFirstChildOfClass("Shirt")
	if shirt then shirt:Destroy() end

	local pants = character:FindFirstChildOfClass("Pants")
	if pants then pants:Destroy() end

	print("CharacterAppearanceService: restored original appearance for " .. player.Name)
	return true
end

-- Save original appearance when character spawns
Players.PlayerAdded:Connect(function(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		task.wait(1) -- Wait for character to fully load
		saveOriginalAppearance(player, character)
	end)
end)

-- Clean up when player leaves
Players.PlayerRemoving:Connect(function(player: Player)
	originalAppearances[player.UserId] = nil
end)

print("CharacterAppearanceService: ready")

return CharacterAppearanceService
