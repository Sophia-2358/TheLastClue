-- StoryIntro
-- Renders the cinematic UI — black screen, narration text, title reveal,
-- typewriter effect, fade transitions, and skip button.
-- Called by StoryController. Never manages its own timing.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local StoryConfig = require(Shared.Config.StoryConfig)

local StoryIntro = {}

-- ============================================================
-- Sounds
-- ============================================================

local keyClickSound = Instance.new("Sound")
keyClickSound.Name = "KeyClickSound"
keyClickSound.SoundId = "rbxassetid://72826565018765" -- Keyboard Clicked ASMR
keyClickSound.Volume = 0.4
keyClickSound.RollOffMaxDistance = 100
keyClickSound.Parent = SoundService

local bgMusicSound = Instance.new("Sound")
bgMusicSound.Name = "IntroBGMusic"
bgMusicSound.SoundId = "rbxassetid://1835519286" -- Church Organ
bgMusicSound.Volume = 0.25
bgMusicSound.Looped = true
bgMusicSound.Parent = SoundService

-- ============================================================
-- Root ScreenGui
-- ============================================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StoryIntroUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 100 -- Above all other UI
screenGui.Enabled = false
screenGui.Parent = playerGui

-- Full black background
local blackBg = Instance.new("Frame")
blackBg.Name = "BlackBackground"
blackBg.Size = UDim2.new(1, 0, 1, 0)
blackBg.Position = UDim2.new(0, 0, 0, 0)
blackBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
blackBg.BackgroundTransparency = 0
blackBg.BorderSizePixel = 0
blackBg.Parent = screenGui

-- Narration text container (bottom third of screen)
local textContainer = Instance.new("Frame")
textContainer.Name = "TextContainer"
textContainer.Size = UDim2.new(0.7, 0, 0.3, 0)
textContainer.Position = UDim2.new(0.15, 0, 0.62, 0)
textContainer.BackgroundTransparency = 1
textContainer.Parent = screenGui

-- Main narration label
local narrationLabel = Instance.new("TextLabel")
narrationLabel.Name = "NarrationLabel"
narrationLabel.Size = UDim2.new(1, 0, 1, 0)
narrationLabel.BackgroundTransparency = 1
narrationLabel.TextColor3 = Color3.fromRGB(230, 220, 200)
narrationLabel.TextSize = 22
narrationLabel.Font = Enum.Font.GothamMedium
narrationLabel.Text = ""
narrationLabel.TextWrapped = true
narrationLabel.TextXAlignment = Enum.TextXAlignment.Center
narrationLabel.TextYAlignment = Enum.TextYAlignment.Center
narrationLabel.TextTransparency = 1
narrationLabel.Parent = textContainer

-- Title label (THE LAST CLUE)
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(0.8, 0, 0.15, 0)
titleLabel.Position = UDim2.new(0.1, 0, 0.35, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(220, 190, 110)
titleLabel.TextSize = 48
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "THE LAST CLUE"
titleLabel.TextTransparency = 1
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.Parent = screenGui

-- Subtitle label (tagline)
local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Name = "SubtitleLabel"
subtitleLabel.Size = UDim2.new(0.8, 0, 0.06, 0)
subtitleLabel.Position = UDim2.new(0.1, 0, 0.5, 0)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.TextColor3 = Color3.fromRGB(180, 170, 150)
subtitleLabel.TextSize = 16
subtitleLabel.Font = Enum.Font.Gotham
subtitleLabel.Text = "EVERY DETAIL MATTERS. EVERYONE IS A SUSPECT."
subtitleLabel.TextTransparency = 1
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
subtitleLabel.Parent = screenGui

-- End message label
local endLabel = Instance.new("TextLabel")
endLabel.Name = "EndLabel"
endLabel.Size = UDim2.new(0.8, 0, 0.1, 0)
endLabel.Position = UDim2.new(0.1, 0, 0.72, 0)
endLabel.BackgroundTransparency = 1
endLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
endLabel.TextSize = 18
endLabel.Font = Enum.Font.GothamMedium
endLabel.Text = ""
endLabel.TextTransparency = 1
endLabel.TextXAlignment = Enum.TextXAlignment.Center
endLabel.Parent = screenGui

-- Skip button
local skipButton = Instance.new("TextButton")
skipButton.Name = "SkipButton"
skipButton.Size = UDim2.new(0, 120, 0, 36)
skipButton.Position = UDim2.new(1, -140, 1, -56)
skipButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
skipButton.BackgroundTransparency = 0.3
skipButton.TextColor3 = Color3.fromRGB(180, 180, 180)
skipButton.TextSize = 13
skipButton.Font = Enum.Font.Gotham
skipButton.Text = "Skip ▶"
skipButton.BorderSizePixel = 0
skipButton.Parent = screenGui

local skipCorner = Instance.new("UICorner")
skipCorner.CornerRadius = UDim.new(0, 6)
skipCorner.Parent = skipButton

-- ============================================================
-- Active typewriter thread tracking
-- ============================================================

local activeTypeThread: thread? = nil

-- ============================================================
-- Utility functions
-- ============================================================

local function tween(instance: Instance, properties: { [string]: any }, duration: number, style: Enum.EasingStyle?, direction: Enum.EasingDirection?)
	local info = TweenInfo.new(
		duration,
		style or Enum.EasingStyle.Quad,
		direction or Enum.EasingDirection.Out
	)
	local t = TweenService:Create(instance, info, properties)
	t:Play()
	return t
end

local function fadeLabel(label: TextLabel, targetTransparency: number, duration: number)
	tween(label, { TextTransparency = targetTransparency }, duration)
end

-- ============================================================
-- Public API
-- ============================================================

-- Show or hide the entire cinematic UI
function StoryIntro.show()
	screenGui.Enabled = true
	blackBg.BackgroundTransparency = 0
	bgMusicSound:Play()
end

function StoryIntro.hide()
	screenGui.Enabled = false
	bgMusicSound:Stop()
	keyClickSound:Stop()
end

-- Fade the black background in (black screen)
function StoryIntro.fadeToBlack(duration: number)
	tween(blackBg, { BackgroundTransparency = 0 }, duration)
	task.wait(duration)
end

-- Fade the black background out (reveal scene)
function StoryIntro.fadeFromBlack(duration: number)
	tween(blackBg, { BackgroundTransparency = 0.15 }, duration)
	task.wait(duration)
end

-- Clear all narration text
function StoryIntro.clearText()
	if activeTypeThread then
		task.cancel(activeTypeThread)
		activeTypeThread = nil
	end
	narrationLabel.Text = ""
	narrationLabel.TextTransparency = 1
end

-- Display a line of narration with typewriter effect
function StoryIntro.typewriterLine(text: string, typeSpeed: number, onComplete: (() -> ())?)
	if activeTypeThread then
		task.cancel(activeTypeThread)
	end

	narrationLabel.Text = ""
	narrationLabel.TextTransparency = 0

	activeTypeThread = task.spawn(function()
		local config = StoryConfig.Typewriter
		local displayed = ""

		for i = 1, #text do
			local char = text:sub(i, i)
			displayed = displayed .. char
			narrationLabel.Text = displayed

			-- Play key click sound on every character except spaces
			if char ~= " " and char ~= "." and char ~= "," and char ~= "!" and char ~= "?" then
				keyClickSound:Play()
			end

			-- Pause longer on punctuation
			if char == "." or char == "!" or char == "?" then
				task.wait(config.pauseAfterPeriod)
			elseif char == "," then
				task.wait(config.pauseAfterComma)
			elseif char == "…" then
				task.wait(config.pauseAfterEllipsis)
			else
				task.wait(typeSpeed or config.defaultSpeed)
			end
		end

		if onComplete then
			onComplete()
		end
	end)
end

-- Fade out the current narration line
function StoryIntro.fadeOutText(duration: number)
	fadeLabel(narrationLabel, 1, duration)
	task.wait(duration)
end

-- Reveal THE LAST CLUE title
function StoryIntro.showTitle()
	tween(titleLabel, { TextTransparency = 0 }, 2, Enum.EasingStyle.Quad)
	task.wait(1)
	tween(subtitleLabel, { TextTransparency = 0 }, 1.5, Enum.EasingStyle.Quad)
end

-- Hide title
function StoryIntro.hideTitle()
	titleLabel.TextTransparency = 1
	subtitleLabel.TextTransparency = 1
end

-- Show end message
function StoryIntro.showEndMessage(message: string, subMessage: string)
	endLabel.Text = message
	endLabel.TextTransparency = 1
	tween(endLabel, { TextTransparency = 0 }, 1.5)
	task.wait(2)

	-- Blinking press any key prompt
	task.spawn(function()
		local subLabel = Instance.new("TextLabel")
		subLabel.Size = UDim2.new(0.8, 0, 0.06, 0)
		subLabel.Position = UDim2.new(0.1, 0, 0.82, 0)
		subLabel.BackgroundTransparency = 1
		subLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
		subLabel.TextSize = 14
		subLabel.Font = Enum.Font.Gotham
		subLabel.Text = subMessage
		subLabel.TextXAlignment = Enum.TextXAlignment.Center
		subLabel.Parent = screenGui

		-- Blink effect
		while subLabel.Parent do
			tween(subLabel, { TextTransparency = 0 }, 0.5)
			task.wait(0.8)
			tween(subLabel, { TextTransparency = 1 }, 0.5)
			task.wait(0.8)
		end
	end)
end

-- Connect skip button
function StoryIntro.onSkip(callback: () -> ())
	skipButton.MouseButton1Click:Connect(callback)
end

-- Case intro title display
function StoryIntro.showCaseTitle(title: string)
	narrationLabel.Text = title
	narrationLabel.TextSize = 26
	narrationLabel.Font = Enum.Font.GothamBold
	narrationLabel.TextColor3 = Color3.fromRGB(220, 190, 110)
	tween(narrationLabel, { TextTransparency = 0 }, 1)
	task.wait(2)
	tween(narrationLabel, { TextTransparency = 1 }, 0.8)
	task.wait(1)
	-- Reset
	narrationLabel.TextSize = 22
	narrationLabel.Font = Enum.Font.GothamMedium
	narrationLabel.TextColor3 = Color3.fromRGB(230, 220, 200)
end

return StoryIntro
