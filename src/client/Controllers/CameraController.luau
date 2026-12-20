-- CameraController
-- Third person rotatable camera for The Last Clue.
-- PC/Laptop: hold right mouse button and drag to rotate.
-- Mobile/Tablet: one finger drag on the right side of the screen to rotate.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local CameraController = {}

-- Camera settings
local CAMERA_DISTANCE = 18        -- Distance from character
local CAMERA_MIN_Y = -20          -- Minimum vertical angle (degrees)
local CAMERA_MAX_Y = 70           -- Maximum vertical angle (degrees)
local CAMERA_SENSITIVITY_X = 0.4  -- Horizontal rotation speed
local CAMERA_SENSITIVITY_Y = 0.3  -- Vertical rotation speed
local CAMERA_SMOOTHING = 0.15     -- Camera lag (0 = instant, 1 = no movement)

-- Camera state
local cameraAngleX = 0   -- Horizontal angle (around Y axis)
local cameraAngleY = 20  -- Vertical angle

local isRightMouseDown = false
local lastMousePosition = Vector2.new(0, 0)

-- Mobile touch state
local activeTouchId: number? = nil
local lastTouchPosition = Vector2.new(0, 0)

-- Current smoothed camera CFrame
local targetCameraPosition = Vector3.new(0, 0, 0)

-- Set Roblox camera to scriptable so we control it
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable

-- ============================================================
-- Input handlers — PC
-- ============================================================

UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isRightMouseDown = true
		lastMousePosition = Vector2.new(input.Position.X, input.Position.Y)
		-- Lock and hide mouse while rotating
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
	end
end)

UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		isRightMouseDown = false
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end)

UserInputService.InputChanged:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseMovement and isRightMouseDown then
		local delta = UserInputService:GetMouseDelta()
		cameraAngleX -= delta.X * CAMERA_SENSITIVITY_X
		cameraAngleY = math.clamp(
			cameraAngleY + delta.Y * CAMERA_SENSITIVITY_Y,
			CAMERA_MIN_Y,
			CAMERA_MAX_Y
		)
	end
end)

-- ============================================================
-- Input handlers — Mobile
-- ============================================================

UserInputService.TouchStarted:Connect(function(touch: InputObject, gameProcessed: boolean)
	if gameProcessed then return end

	-- Only use touches on the right half of the screen for camera rotation
	local screenSize = camera.ViewportSize
	if touch.Position.X > screenSize.X * 0.5 then
		activeTouchId = touch.Position.Z -- Use Z as touch ID in Roblox
		lastTouchPosition = Vector2.new(touch.Position.X, touch.Position.Y)
	end
end)

UserInputService.TouchMoved:Connect(function(touch: InputObject, gameProcessed: boolean)
	if gameProcessed then return end
	if activeTouchId == nil then return end

	local currentPosition = Vector2.new(touch.Position.X, touch.Position.Y)
	local delta = currentPosition - lastTouchPosition
	lastTouchPosition = currentPosition

	cameraAngleX -= delta.X * CAMERA_SENSITIVITY_X * 0.5
	cameraAngleY = math.clamp(
		cameraAngleY - delta.Y * CAMERA_SENSITIVITY_Y * 0.5,
		CAMERA_MIN_Y,
		CAMERA_MAX_Y
	)
end)

UserInputService.TouchEnded:Connect(function(touch: InputObject)
	activeTouchId = nil
end)

-- ============================================================
-- Camera update — runs every frame
-- ============================================================

RunService.RenderStepped:Connect(function()
	local character = player.Character
	if not character then return end

	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not rootPart then return end

	-- Calculate camera offset from character using angles
	local angleX = math.rad(cameraAngleX)
	local angleY = math.rad(cameraAngleY)

	local offsetX = math.sin(angleX) * math.cos(angleY) * CAMERA_DISTANCE
	local offsetY = math.sin(angleY) * CAMERA_DISTANCE
	local offsetZ = math.cos(angleX) * math.cos(angleY) * CAMERA_DISTANCE

	local characterPosition = rootPart.Position + Vector3.new(0, 2, 0)
	local desiredPosition = characterPosition + Vector3.new(offsetX, offsetY, offsetZ)

	-- Smooth camera movement
	targetCameraPosition = targetCameraPosition:Lerp(desiredPosition, 1 - CAMERA_SMOOTHING)

	-- Set camera CFrame to look at the character
	camera.CFrame = CFrame.lookAt(targetCameraPosition, characterPosition)
end)

-- Reset camera type when character spawns
player.CharacterAdded:Connect(function()
	camera.CameraType = Enum.CameraType.Scriptable
	print("CameraController: camera reset for new character")
end)

print("CameraController: ready")

return CameraController
