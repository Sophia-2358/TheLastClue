-- CaseController
-- Handles all client-side case logic.
-- Receives case data from the server, tracks discovered clues,
-- and sends player actions (accusation submissions) back to the server.
-- Never holds or guesses the solution — all validation is server-side.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)

-- Wait for remotes to be created by RemoteSetup on the server
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local CaseStarted = remotes:WaitForChild("CaseStarted")
local AccusationSubmitted = remotes:WaitForChild("AccusationSubmitted")
local AccusationResult = remotes:WaitForChild("AccusationResult")
local ClueDiscovered = remotes:WaitForChild("ClueDiscovered")
local CaseEnded = remotes:WaitForChild("CaseEnded")

local CaseController = {}

-- The current case data received from the server
local currentCase: GameTypes.Case? = nil

-- Called when the server sends a new case
local function onCaseStarted(caseData: GameTypes.Case)
	currentCase = caseData

	-- Show the case UI
	local caseUiGui = player:WaitForChild("PlayerGui"):FindFirstChild("CaseUI")
	if caseUiGui then
		caseUiGui.Enabled = true
	end

	print("CaseController: case received — " .. caseData.title)
	print("CaseController: " .. #caseData.suspects .. " suspects, " .. #caseData.weapons .. " weapons, " .. #caseData.locations .. " locations")
	print("CaseController: " .. #caseData.clues .. " clues available")

	-- Notify the UI that a new case has started
	-- UI scripts listen for this event to update the display
	CaseController.onCaseReceived:Fire(caseData)
end

-- Called when the server confirms a clue has been discovered
local function onClueDiscovered(clue: GameTypes.Clue)
	if not currentCase then return end

	-- Update the local clue to mark it as discovered
	for _, c in ipairs(currentCase.clues) do
		if c.id == clue.id then
			c.isDiscovered = true
			c.text = clue.text
			break
		end
	end

	print("CaseController: clue discovered — " .. clue.text)
	CaseController.onClueUpdated:Fire(clue)
end

-- Called when the server returns the result of an accusation
local function onAccusationResult(result: GameTypes.AccusationResult)
	print("CaseController: accusation result — " .. result.message)
	CaseController.onResultReceived:Fire(result)
end

-- Called when the server ends the case
local function onCaseEnded(data: any)
	print("CaseController: case ended — " .. tostring(data.reason))
	currentCase = nil
	CaseController.onCaseEnded:Fire(data)
end

-- Public: Submit an accusation to the server
function CaseController.submitAccusation(suspectId: string, weaponId: string, locationId: string)
	if not currentCase then
		warn("CaseController: cannot submit accusation — no active case")
		return
	end

	local accusation: GameTypes.Accusation = {
		suspectId = suspectId,
		weaponId = weaponId,
		locationId = locationId,
	}

	AccusationSubmitted:FireServer(accusation)
	print("CaseController: accusation submitted — " .. suspectId .. ", " .. weaponId .. ", " .. locationId)
end

-- Public: Request to discover a clue by its id
function CaseController.discoverClue(clueId: string)
	if not currentCase then
		warn("CaseController: cannot discover clue — no active case")
		return
	end
	ClueDiscovered:FireServer(clueId)
end

-- Public: Get the current case data
function CaseController.getCurrentCase(): GameTypes.Case?
	return currentCase
end

-- Public: Check if a case is already loaded and fire the event immediately
-- Call this from UI scripts after they finish setting up their listeners
function CaseController.requestCurrentCase()
	if currentCase then
		CaseController.onCaseReceived:Fire(currentCase)
	end
end

-- Simple event system for UI scripts to listen to
-- Usage: CaseController.onCaseReceived:Connect(function(caseData) ... end)
local BindableEvent = Instance.new("BindableEvent")

local onCaseReceivedEvent = Instance.new("BindableEvent")
local onClueUpdatedEvent = Instance.new("BindableEvent")
local onResultReceivedEvent = Instance.new("BindableEvent")
local onCaseEndedEvent = Instance.new("BindableEvent")

CaseController.onCaseReceived = onCaseReceivedEvent
CaseController.onClueUpdated = onClueUpdatedEvent
CaseController.onResultReceived = onResultReceivedEvent
CaseController.onCaseEnded = onCaseEndedEvent

-- Connect server events
CaseStarted.OnClientEvent:Connect(onCaseStarted)
ClueDiscovered.OnClientEvent:Connect(onClueDiscovered)
AccusationResult.OnClientEvent:Connect(onAccusationResult)
CaseEnded.OnClientEvent:Connect(onCaseEnded)

print("CaseController: ready")

return CaseController
