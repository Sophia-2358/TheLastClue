-- StoryController
-- Manages cinematic playback for the main introduction and per-case intros.
-- Controls camera movement, narration timing, and scene transitions.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StoryConfig = require(Shared.Config.StoryConfig)
local StoryIntro = require(script.Parent.Parent.UI.StoryIntro)

local StoryController = {}

local hasSeenIntro = false
local isPlaying = false
local skipRequested = false
local inputConnection: RBXScriptConnection? = nil

-- ============================================================
-- Camera helpers
-- ============================================================

local function setCameraScriptable()
	camera.CameraType = Enum.CameraType.Scriptable
end

local function restoreCameraDefault()
	camera.CameraType = Enum.CameraType.Custom
end

local function moveCameraTo(position: Vector3, lookAt: Vector3, duration: number)
	local targetCFrame = CFrame.lookAt(position, lookAt)
	local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local t = TweenService:Create(camera, info, { CFrame = targetCFrame })
	t:Play()
	return t
end

-- ============================================================
-- Skip system — single connection, never duplicated
-- ============================================================

local function enableSkip()
	skipRequested = false

	-- Disconnect old connection if any
	if inputConnection then
		inputConnection:Disconnect()
		inputConnection = nil
	end

	inputConnection = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then return end
		if skipRequested then return end

		local validInput = input.UserInputType == Enum.UserInputType.Keyboard
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch

		if validInput then
			skipRequested = true
			if inputConnection then
				inputConnection:Disconnect()
				inputConnection = nil
			end
		end
	end)
end

local function disableSkip()
	if inputConnection then
		inputConnection:Disconnect()
		inputConnection = nil
	end
end

-- ============================================================
-- Line player
-- ============================================================

local function playLine(line: { text: string, delay: number, typeSpeed: number }, sceneStartTime: number)
	if skipRequested then return end

	local elapsed = tick() - sceneStartTime
	local remaining = line.delay - elapsed
	if remaining > 0 then
		task.wait(remaining)
	end

	if skipRequested then return end

	StoryIntro.clearText()
	StoryIntro.typewriterLine(line.text, line.typeSpeed)
end

-- ============================================================
-- Scene player
-- ============================================================

local function playScene(scene: { [string]: any })
	if skipRequested then return end

	StoryIntro.fadeToBlack(StoryConfig.Fade.sceneTransitionDuration)
	task.wait(0.3)

	setCameraScriptable()
	camera.CFrame = CFrame.lookAt(scene.cameraPosition, scene.cameraLookAt)

	StoryIntro.fadeFromBlack(StoryConfig.Fade.fadeInDuration)
	moveCameraTo(scene.cameraMoveTo, scene.cameraLookAt, scene.duration * 0.9)

	local sceneStartTime = tick()

	for _, line in ipairs(scene.lines) do
		if skipRequested then break end
		playLine(line, sceneStartTime)
	end

	if scene.showTitle and not skipRequested then
		local elapsed = tick() - sceneStartTime
		local wait = scene.titleDelay - elapsed
		if wait > 0 then task.wait(wait) end
		if not skipRequested then
			StoryIntro.showTitle()
		end
	end

	local remaining = scene.duration - (tick() - sceneStartTime)
	if remaining > 0 and not skipRequested then
		task.wait(remaining)
	end
end

-- ============================================================
-- Wait for continue (press any key after end message)
-- ============================================================

local function waitForContinue(): ()
	local continued = false

	-- Listen for any input
	local conn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then return end
		local valid = input.UserInputType == Enum.UserInputType.Keyboard
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		if valid then
			continued = true
		end
	end)

	-- Timeout after 60 seconds
	local elapsed = 0
	while not continued and elapsed < 60 do
		task.wait(0.1)
		elapsed += 0.1
	end

	conn:Disconnect()
end

-- ============================================================
-- Main introduction cinematic
-- ============================================================

function StoryController.playMainIntro(onComplete: () -> ())
	if isPlaying then return end
	isPlaying = true
	skipRequested = false

	StoryIntro.show()
	StoryIntro.clearText()
	StoryIntro.hideTitle()

	-- Enable skip from the start
	enableSkip()

	-- Connect skip button in StoryIntro UI
	StoryIntro.onSkip(function()
		skipRequested = true
		disableSkip()
	end)

	task.spawn(function()
		task.wait(1.5)

		for _, scene in ipairs(StoryConfig.MainIntro.scenes) do
			if skipRequested then break end
			playScene(scene)
		end

		-- Done with scenes — disable skip listener
		disableSkip()

		StoryIntro.fadeToBlack(StoryConfig.Fade.fadeOutDuration)
		task.wait(0.5)
		StoryIntro.clearText()

		-- Show end message then wait for key press
		StoryIntro.showEndMessage(
			StoryConfig.MainIntro.endMessage,
			StoryConfig.MainIntro.endSubMessage
		)

		waitForContinue()

		-- Transition out
		StoryIntro.fadeToBlack(1)
		task.wait(1)
		StoryIntro.hide()
		restoreCameraDefault()

		isPlaying = false
		hasSeenIntro = true

		if onComplete then
			onComplete()
		end
	end)
end

-- ============================================================
-- Case-specific introduction cinematic
-- ============================================================

function StoryController.playCaseIntro(caseId: string, onComplete: () -> ())
	if isPlaying then
		if onComplete then onComplete() end
		return
	end

	local caseData = StoryConfig.CaseIntros[caseId] or StoryConfig.CaseIntros["case_prototype"]
	isPlaying = true
	skipRequested = false

	StoryIntro.show()
	StoryIntro.clearText()
	StoryIntro.hideTitle()

	enableSkip()

	StoryIntro.onSkip(function()
		skipRequested = true
		disableSkip()
	end)

	task.spawn(function()
		StoryIntro.fadeFromBlack(1)
		task.wait(0.5)

		if not skipRequested then
			StoryIntro.showCaseTitle(caseData.title)
		end

		if not skipRequested then
			local startTime = tick()
			for _, line in ipairs(caseData.lines) do
				if skipRequested then break end
				playLine(line, startTime)
				if not skipRequested then task.wait(2) end
			end
		end

		if not skipRequested then task.wait(2) end

		disableSkip()
		StoryIntro.fadeToBlack(1)
		task.wait(0.8)
		StoryIntro.hide()
		restoreCameraDefault()

		isPlaying = false

		if onComplete then onComplete() end
	end)
end

-- ============================================================
-- Utility
-- ============================================================

function StoryController.hasSeenIntro(): boolean
	return hasSeenIntro
end

function StoryController.resetIntro()
	hasSeenIntro = false
end

print("StoryController: ready")

return StoryController
