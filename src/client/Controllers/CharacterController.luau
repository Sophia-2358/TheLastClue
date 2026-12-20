-- CharacterController
-- Handles player movement in the lobby and crime scene.
-- Uses Roblox's built-in character controls as a base,
-- then adds custom adjustments for The Last Clue's gameplay feel.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local player = Players.LocalPlayer

local CharacterController = {}

-- Movement settings
local WALK_SPEED = 16
local SPRINT_SPEED = 24
local SPRINT_KEY = Enum.KeyCode.LeftShift

local isSprinting = false

-- Waits for the character to load, then applies settings
local function onCharacterAdded(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid

	-- Set default walk speed
	humanoid.WalkSpeed = WALK_SPEED

	-- Disable auto-rotate so camera controls rotation instead
	humanoid.AutoRotate = false

	print("CharacterController: character loaded for " .. player.Name)
end

-- Sprint logic — hold Shift to sprint
local function onSprintAction(actionName: string, inputState: Enum.UserInputState)
	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid?
	if not humanoid then return end

	if inputState == Enum.UserInputState.Begin then
		isSprinting = true
		humanoid.WalkSpeed = SPRINT_SPEED
	elseif inputState == Enum.UserInputState.End then
		isSprinting = false
		humanoid.WalkSpeed = WALK_SPEED
	end
end

-- Rotate the character to face the direction of movement
-- This runs every frame while the player is moving
RunService.Heartbeat:Connect(function()
	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChild("Humanoid") :: Humanoid?
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not humanoid or not rootPart then return end

	-- Get movement direction from camera
	local camera = workspace.CurrentCamera
	local moveDirection = humanoid.MoveDirection

	if moveDirection.Magnitude > 0.1 then
		-- Rotate character to face movement direction
		local targetCFrame = CFrame.lookAt(rootPart.Position, rootPart.Position + Vector3.new(moveDirection.X, 0, moveDirection.Z))
		rootPart.CFrame = rootPart.CFrame:Lerp(targetCFrame, 0.2)
	end
end)

-- Register sprint action for both keyboard and mobile
ContextActionService:BindAction(
	"Sprint",
	onSprintAction,
	true, -- Create a mobile button
	SPRINT_KEY
)

-- Connect character added event
player.CharacterAdded:Connect(onCharacterAdded)

-- Apply settings if character already exists
if player.Character then
	onCharacterAdded(player.Character)
end

print("CharacterController: ready")

return CharacterController
