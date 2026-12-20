-- CaseUI
-- Displays the case information, clues, and accusation controls.
-- Listens to CaseController events and updates the screen accordingly.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)
local CaseController = require(script.Parent.Parent.Controllers.CaseController)

-- ============================================================
-- State
-- ============================================================

local selectedSuspectId: string? = nil
local selectedWeaponId: string? = nil
local selectedLocationId: string? = nil

-- ============================================================
-- Root ScreenGui
-- ============================================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CaseUI"
screenGui.ResetOnSpawn = false
screenGui.Enabled = false -- Hidden by default, shown only during investigation
screenGui.Parent = playerGui

-- ============================================================
-- Main panel — full height scrollable
-- ============================================================

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 720, 0.9, 0)
mainFrame.Position = UDim2.new(0.5, -360, 0.05, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

-- ============================================================
-- Header
-- ============================================================

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 8)
headerCorner.Parent = header

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, -20, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(220, 195, 130)
titleLabel.TextSize = 20
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "THE LAST CLUE"
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.Parent = header

-- ============================================================
-- Case description
-- ============================================================

local descLabel = Instance.new("TextLabel")
descLabel.Name = "DescLabel"
descLabel.Size = UDim2.new(1, -24, 0, 50)
descLabel.Position = UDim2.new(0, 12, 0, 56)
descLabel.BackgroundTransparency = 1
descLabel.TextColor3 = Color3.fromRGB(160, 160, 175)
descLabel.TextSize = 13
descLabel.Font = Enum.Font.Gotham
descLabel.Text = "Waiting for case..."
descLabel.TextWrapped = true
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.Parent = mainFrame

-- ============================================================
-- Clues section
-- ============================================================

local cluesHeaderLabel = Instance.new("TextLabel")
cluesHeaderLabel.Size = UDim2.new(1, -24, 0, 24)
cluesHeaderLabel.Position = UDim2.new(0, 12, 0, 112)
cluesHeaderLabel.BackgroundTransparency = 1
cluesHeaderLabel.TextColor3 = Color3.fromRGB(220, 195, 130)
cluesHeaderLabel.TextSize = 13
cluesHeaderLabel.Font = Enum.Font.GothamBold
cluesHeaderLabel.Text = "CLUES"
cluesHeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
cluesHeaderLabel.Parent = mainFrame

local cluesFrame = Instance.new("ScrollingFrame")
cluesFrame.Name = "CluesFrame"
cluesFrame.Size = UDim2.new(1, -24, 0, 160)
cluesFrame.Position = UDim2.new(0, 12, 0, 138)
cluesFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
cluesFrame.BorderSizePixel = 0
cluesFrame.ScrollBarThickness = 5
cluesFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
cluesFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
cluesFrame.Parent = mainFrame

local cluesPadding = Instance.new("UIPadding")
cluesPadding.PaddingTop = UDim.new(0, 6)
cluesPadding.PaddingLeft = UDim.new(0, 8)
cluesPadding.PaddingRight = UDim.new(0, 8)
cluesPadding.Parent = cluesFrame

local cluesLayout = Instance.new("UIListLayout")
cluesLayout.SortOrder = Enum.SortOrder.LayoutOrder
cluesLayout.Padding = UDim.new(0, 5)
cluesLayout.Parent = cluesFrame

-- ============================================================
-- Accusation section
-- ============================================================

local accusationY = 310

local accusationHeader = Instance.new("TextLabel")
accusationHeader.Size = UDim2.new(1, -24, 0, 24)
accusationHeader.Position = UDim2.new(0, 12, 0, accusationY)
accusationHeader.BackgroundTransparency = 1
accusationHeader.TextColor3 = Color3.fromRGB(220, 195, 130)
accusationHeader.TextSize = 13
accusationHeader.Font = Enum.Font.GothamBold
accusationHeader.Text = "SUBMIT ACCUSATION"
accusationHeader.TextXAlignment = Enum.TextXAlignment.Left
accusationHeader.Parent = mainFrame

-- Three column headers
local COL_X = { 12, 252, 492 }
local COL_W = 216

local function makeColumnHeader(text: string, x: number)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, COL_W, 0, 20)
	lbl.Position = UDim2.new(0, x, 0, accusationY + 28)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(140, 160, 200)
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.Text = text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = mainFrame
end

makeColumnHeader("SUSPECT", COL_X[1])
makeColumnHeader("WEAPON", COL_X[2])
makeColumnHeader("LOCATION", COL_X[3])

-- Selection labels showing current choice
local suspectLabel = Instance.new("TextLabel")
suspectLabel.Size = UDim2.new(0, COL_W, 0, 20)
suspectLabel.Position = UDim2.new(0, COL_X[1], 0, accusationY + 50)
suspectLabel.BackgroundTransparency = 1
suspectLabel.TextColor3 = Color3.fromRGB(220, 195, 130)
suspectLabel.TextSize = 11
suspectLabel.Font = Enum.Font.Gotham
suspectLabel.Text = "Selected: —"
suspectLabel.TextXAlignment = Enum.TextXAlignment.Left
suspectLabel.Parent = mainFrame

local weaponLabel = Instance.new("TextLabel")
weaponLabel.Size = UDim2.new(0, COL_W, 0, 20)
weaponLabel.Position = UDim2.new(0, COL_X[2], 0, accusationY + 50)
weaponLabel.BackgroundTransparency = 1
weaponLabel.TextColor3 = Color3.fromRGB(220, 195, 130)
weaponLabel.TextSize = 11
weaponLabel.Font = Enum.Font.Gotham
weaponLabel.Text = "Selected: —"
weaponLabel.TextXAlignment = Enum.TextXAlignment.Left
weaponLabel.Parent = mainFrame

local locationLabel = Instance.new("TextLabel")
locationLabel.Size = UDim2.new(0, COL_W, 0, 20)
locationLabel.Position = UDim2.new(0, COL_X[3], 0, accusationY + 50)
locationLabel.BackgroundTransparency = 1
locationLabel.TextColor3 = Color3.fromRGB(220, 195, 130)
locationLabel.TextSize = 11
locationLabel.Font = Enum.Font.Gotham
locationLabel.Text = "Selected: —"
locationLabel.TextXAlignment = Enum.TextXAlignment.Left
locationLabel.Parent = mainFrame

-- Buttons will be built dynamically when the case arrives
-- buttonStartY is the Y position where buttons begin
local BUTTON_START_Y = accusationY + 74
local BUTTON_H = 26
local BUTTON_GAP = 4

local function makeChoiceButton(
	label: string,
	colX: number,
	rowIndex: number,
	onClick: () -> ()
): TextButton
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, COL_W, 0, BUTTON_H)
	btn.Position = UDim2.new(0, colX, 0, BUTTON_START_Y + (rowIndex * (BUTTON_H + BUTTON_GAP)))
	btn.BackgroundColor3 = Color3.fromRGB(38, 38, 58)
	btn.TextColor3 = Color3.fromRGB(210, 210, 210)
	btn.TextSize = 12
	btn.Font = Enum.Font.Gotham
	btn.Text = label
	btn.BorderSizePixel = 0
	btn.Parent = mainFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 4)
	btnCorner.Parent = btn

	btn.MouseButton1Click:Connect(onClick)
	return btn
end

-- Submit button and result label are placed after the choice buttons
-- Their Y positions are set dynamically after buttons are created

local submitButton = Instance.new("TextButton")
submitButton.Name = "SubmitButton"
submitButton.Size = UDim2.new(0, 160, 0, 36)
submitButton.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
submitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
submitButton.TextSize = 14
submitButton.Font = Enum.Font.GothamBold
submitButton.Text = "ACCUSE"
submitButton.BorderSizePixel = 0
submitButton.Parent = mainFrame

local submitCorner = Instance.new("UICorner")
submitCorner.CornerRadius = UDim.new(0, 6)
submitCorner.Parent = submitButton

local resultLabel = Instance.new("TextLabel")
resultLabel.Name = "ResultLabel"
resultLabel.Size = UDim2.new(1, -24, 0, 36)
resultLabel.BackgroundTransparency = 1
resultLabel.TextColor3 = Color3.fromRGB(220, 220, 100)
resultLabel.TextSize = 13
resultLabel.Font = Enum.Font.Gotham
resultLabel.Text = ""
resultLabel.TextWrapped = true
resultLabel.TextXAlignment = Enum.TextXAlignment.Left
resultLabel.Parent = mainFrame

-- ============================================================
-- Clue entry helper
-- ============================================================

local function addClueEntry(clue: GameTypes.Clue)
	if cluesFrame:FindFirstChild(clue.id) then return end

	local entry = Instance.new("TextLabel")
	entry.Name = clue.id
	entry.Size = UDim2.new(1, 0, 0, 0)
	entry.AutomaticSize = Enum.AutomaticSize.Y
	entry.BackgroundTransparency = 1
	entry.TextColor3 = Color3.fromRGB(195, 195, 205)
	entry.TextSize = 12
	entry.Font = Enum.Font.Gotham
	entry.Text = "• " .. clue.text
	entry.TextWrapped = true
	entry.TextXAlignment = Enum.TextXAlignment.Left
	entry.LayoutOrder = tonumber(clue.id:match("%d+")) or 0
	entry.Parent = cluesFrame
end

-- ============================================================
-- Case received handler
-- ============================================================

CaseController.onCaseReceived.Event:Connect(function(caseData: GameTypes.Case)
	titleLabel.Text = caseData.title:upper()
	descLabel.Text = caseData.description

	-- Clear old clue entries
	for _, child in ipairs(cluesFrame:GetChildren()) do
		if child:IsA("TextLabel") then child:Destroy() end
	end

	-- Show already-discovered clues
	for _, clue in ipairs(caseData.clues) do
		if clue.isDiscovered then addClueEntry(clue) end
	end

	-- Clear old choice buttons
	for _, child in ipairs(mainFrame:GetChildren()) do
		if child.Name == "ChoiceBtn" then child:Destroy() end
	end

	selectedSuspectId = nil
	selectedWeaponId = nil
	selectedLocationId = nil
	suspectLabel.Text = "Selected: —"
	weaponLabel.Text = "Selected: —"
	locationLabel.Text = "Selected: —"

	-- Build suspect buttons (column 1)
	for i, suspect in ipairs(caseData.suspects) do
		local btn = makeChoiceButton(suspect.name, COL_X[1], i - 1, function()
			selectedSuspectId = suspect.id
			suspectLabel.Text = "✓ " .. suspect.name
		end)
		btn.Name = "ChoiceBtn"
	end

	-- Build weapon buttons (column 2)
	for i, weapon in ipairs(caseData.weapons) do
		local btn = makeChoiceButton(weapon.name, COL_X[2], i - 1, function()
			selectedWeaponId = weapon.id
			weaponLabel.Text = "✓ " .. weapon.name
		end)
		btn.Name = "ChoiceBtn"
	end

	-- Build location buttons (column 3)
	for i, location in ipairs(caseData.locations) do
		local btn = makeChoiceButton(location.name, COL_X[3], i - 1, function()
			selectedLocationId = location.id
			locationLabel.Text = "✓ " .. location.name
		end)
		btn.Name = "ChoiceBtn"
	end

	-- Position submit button and result label below the tallest column
	local maxRows = math.max(#caseData.suspects, #caseData.weapons, #caseData.locations)
	local submitY = BUTTON_START_Y + (maxRows * (BUTTON_H + BUTTON_GAP)) + 12
	submitButton.Position = UDim2.new(0, 12, 0, submitY)
	resultLabel.Position = UDim2.new(0, 12, 0, submitY + 44)

	-- Auto-discover all clues for the prototype
	for _, clue in ipairs(caseData.clues) do
		CaseController.discoverClue(clue.id)
	end

	resultLabel.Text = ""
end)

-- ============================================================
-- Clue discovered
-- ============================================================

CaseController.onClueUpdated.Event:Connect(function(clue: GameTypes.Clue)
	addClueEntry(clue)
end)

-- ============================================================
-- Accusation result
-- ============================================================

CaseController.onResultReceived.Event:Connect(function(result: GameTypes.AccusationResult)
	resultLabel.TextColor3 = if result.isCorrect
		then Color3.fromRGB(100, 220, 100)
		else Color3.fromRGB(220, 100, 100)
	resultLabel.Text = result.message
end)

-- ============================================================
-- Case ended
-- ============================================================

CaseController.onCaseEnded.Event:Connect(function(data: any)
	resultLabel.TextColor3 = Color3.fromRGB(220, 220, 100)
	if data.solution then
		local sol = data.solution
		resultLabel.Text = "Case closed. The culprit was " .. sol.suspectId .. " with " .. sol.weaponId .. " at " .. sol.locationId .. "."
	end
end)

-- ============================================================
-- Submit button
-- ============================================================

submitButton.MouseButton1Click:Connect(function()
	if not selectedSuspectId or not selectedWeaponId or not selectedLocationId then
		resultLabel.TextColor3 = Color3.fromRGB(220, 180, 50)
		resultLabel.Text = "Select a suspect, weapon, and location first."
		return
	end
	CaseController.submitAccusation(selectedSuspectId, selectedWeaponId, selectedLocationId)
end)

print("CaseUI: ready")

CaseController.requestCurrentCase()

return {}
