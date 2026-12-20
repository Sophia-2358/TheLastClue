-- LobbyController
-- Handles the client-side lobby experience.
-- Shows the game mode selection UI when the player approaches the PLAY area,
-- and manages transitions between lobby and investigation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local GameModeSelected = remotes:WaitForChild("GameModeSelected")
local TransitionToLobby = remotes:WaitForChild("TransitionToLobby")
local TransitionToInvestigation = remotes:WaitForChild("TransitionToInvestigation")

local LobbyController = {}

-- ============================================================
-- Game Mode Selection UI
-- ============================================================

local selectionGui = Instance.new("ScreenGui")
selectionGui.Name = "GameModeSelectionUI"
selectionGui.ResetOnSpawn = false
selectionGui.Enabled = false
selectionGui.Parent = playerGui

-- Dark overlay
local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 0.5
overlay.BorderSizePixel = 0
overlay.Parent = selectionGui

-- Main panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 480, 0, 320)
panel.Position = UDim2.new(0.5, -240, 0.5, -160)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
panel.BorderSizePixel = 0
panel.Parent = selectionGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = panel

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 50)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
titleLabel.TextColor3 = Color3.fromRGB(220, 195, 130)
titleLabel.TextSize = 20
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "SELECT GAME MODE"
titleLabel.BorderSizePixel = 0
titleLabel.Parent = panel

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleLabel

-- Helper to create a mode button
local function makeModeButton(
	label: string,
	description: string,
	posY: number,
	color: Color3,
	onClick: () -> ()
)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 420, 0, 60)
	btn.Position = UDim2.new(0, 30, 0, posY)
	btn.BackgroundColor3 = color
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.Parent = panel

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -20, 0, 28)
	nameLabel.Position = UDim2.new(0, 10, 0, 6)
	nameLabel.BackgroundTransparency = 1
	nameLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
	nameLabel.TextSize = 16
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Text = label
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = btn

	local descLabel = Instance.new("TextLabel")
	descLabel.Size = UDim2.new(1, -20, 0, 20)
	descLabel.Position = UDim2.new(0, 10, 0, 34)
	descLabel.BackgroundTransparency = 1
	descLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	descLabel.TextSize = 12
	descLabel.Font = Enum.Font.Gotham
	descLabel.Text = description
	descLabel.TextXAlignment = Enum.TextXAlignment.Left
	descLabel.Parent = btn

	btn.MouseButton1Click:Connect(onClick)
	return btn
end

makeModeButton(
	"SOLO",
	"Investigate alone. No time pressure unless you choose it.",
	60,
	Color3.fromRGB(40, 60, 100),
	function()
		LobbyController.selectMode("solo")
	end
)

makeModeButton(
	"COOPERATIVE",
	"2–5 players share clues and solve together.",
	132,
	Color3.fromRGB(40, 90, 60),
	function()
		LobbyController.selectMode("cooperative")
	end
)

makeModeButton(
	"COMPETITIVE",
	"Same case, solve it faster than everyone else.",
	204,
	Color3.fromRGB(90, 40, 40),
	function()
		LobbyController.selectMode("competitive")
	end
)

-- Back button
local backButton = Instance.new("TextButton")
backButton.Size = UDim2.new(0, 100, 0, 30)
backButton.Position = UDim2.new(0, 30, 0, 278)
backButton.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
backButton.TextColor3 = Color3.fromRGB(180, 180, 180)
backButton.TextSize = 13
backButton.Font = Enum.Font.Gotham
backButton.Text = "← Back"
backButton.BorderSizePixel = 0
backButton.Parent = panel

local backCorner = Instance.new("UICorner")
backCorner.CornerRadius = UDim.new(0, 6)
backCorner.Parent = backButton

backButton.MouseButton1Click:Connect(function()
	LobbyController.hideGameModeSelection()
end)

-- ============================================================
-- Public functions
-- ============================================================

-- Shows the game mode selection UI
function LobbyController.showGameModeSelection()
	selectionGui.Enabled = true
end

-- Hides the game mode selection UI
function LobbyController.hideGameModeSelection()
	selectionGui.Enabled = false
end

-- Called when player selects a game mode
function LobbyController.selectMode(mode: string)
	selectionGui.Enabled = false
	GameModeSelected:FireServer(mode)
	print("LobbyController: selected mode — " .. mode)
end

-- ============================================================
-- Server event handlers
-- ============================================================

-- Server tells client to return to lobby
TransitionToLobby.OnClientEvent:Connect(function()
	print("LobbyController: returning to lobby")
	LobbyController.hideGameModeSelection()
end)

-- Server tells client to transition to investigation
TransitionToInvestigation.OnClientEvent:Connect(function(data: any)
	print("LobbyController: transitioning to investigation — " .. tostring(data.mode))
	-- CaseController will handle the actual case start
	-- This is where we will trigger the scene transition in Phase 8
end)

-- ============================================================
-- PLAY button proximity detection
-- Detects when the player walks near the PLAY area in the lobby
-- and shows the game mode selection UI.
-- The PLAY part must be named "PlayButton" in the workspace.
-- ============================================================

local PLAY_TRIGGER_DISTANCE = 12

task.spawn(function()
	-- Wait for the workspace PlayButton part to exist
	local playButton = workspace:WaitForChild("PlayButton", 10)
	if not playButton then
		print("LobbyController: no PlayButton found in workspace — skipping proximity detection")
		print("LobbyController: to enable PLAY button, add a Part named 'PlayButton' to the lobby map")
		return
	end

-- Poll player distance to interactive buttons every 0.2 seconds
	local wasNearPlay = false
	local wasNearShop = false

	while true do
		task.wait(0.2)
		local character = player.Character
		if not character then continue end

		local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not rootPart then continue end

		local playerPos = rootPart.Position

		-- PLAY button
		local playButton = workspace:FindFirstChild("PlayButton")
		if playButton then
			local distance = (playerPos - playButton.Position).Magnitude
			local isNearPlay = distance <= PLAY_TRIGGER_DISTANCE

			if isNearPlay and not wasNearPlay then
				LobbyController.showGameModeSelection()
			elseif not isNearPlay and wasNearPlay then
				LobbyController.hideGameModeSelection()
			end
			wasNearPlay = isNearPlay
		end

		-- SHOP button
		local shopButton = workspace:FindFirstChild("ShopButton")
		if shopButton then
			local distance = (playerPos - shopButton.Position).Magnitude
			if distance <= PLAY_TRIGGER_DISTANCE and not wasNearShop then
				wasNearShop = true
				print("LobbyController: player near shop — shop system coming in next phase")
			elseif distance > PLAY_TRIGGER_DISTANCE then
				wasNearShop = false
			end
		end
	end
end)

print("LobbyController: ready")

return LobbyController
