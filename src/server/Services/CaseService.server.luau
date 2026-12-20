-- CaseService
-- Manages the lifecycle of mystery cases on the server.
-- Generates cases, holds solutions, distributes case data to clients,
-- and validates player accusations.
-- The solution is never sent to any client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseGenerator = require(Shared.Modules.CaseGenerator)
local GameTypes = require(Shared.Types.GameTypes)
local GameConfig = require(Shared.Config.GameConfig)

-- Storage for active server cases, keyed by player UserId
-- This never leaves the server
local activeCases: { [number]: GameTypes.ServerCase } = {}

-- Storage for wrong accusation counts, keyed by player UserId
local wrongAccusations: { [number]: number } = {}

-- RemoteEvents — created here on the server, referenced by clients
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local CaseStarted = remotes:WaitForChild("CaseStarted")
local AccusationSubmitted = remotes:WaitForChild("AccusationSubmitted")
local AccusationResult = remotes:WaitForChild("AccusationResult")
local ClueDiscovered = remotes:WaitForChild("ClueDiscovered")
local CaseEnded = remotes:WaitForChild("CaseEnded")

local StartCase = Instance.new("RemoteEvent")
StartCase.Name = "StartCase"
StartCase.Parent = remotes

-- Starts a new case for a player.
-- Generates a validated case and sends the client-safe version to the player.
local function startCaseForPlayer(player: Player, config: GameTypes.SessionConfig?)
	local sessionConfig: GameTypes.SessionConfig = config or {
		mode = "solo",
		timeLimitEnabled = false,
		timeLimitSeconds = nil,
		maxPlayers = 1,
	}

	local serverCase = CaseGenerator.generatePrototype(sessionConfig)
	if not serverCase then
		warn("CaseService: failed to generate a case for player " .. player.Name)
		return
	end

	-- Store the server case (with solution) on the server only
	activeCases[player.UserId] = serverCase
	wrongAccusations[player.UserId] = 0

	-- Debug: print the solution so we can verify during testing
	-- Remove this before publishing
	print("CaseService DEBUG solution for " .. player.Name .. ": suspectId=" .. serverCase.solution.suspectId .. " weaponId=" .. serverCase.solution.weaponId .. " locationId=" .. serverCase.solution.locationId)

	-- Send only the client-safe version to the player
	local clientCase = CaseGenerator.toClientCase(serverCase)
	CaseStarted:FireClient(player, clientCase)

	print("CaseService: started case '" .. serverCase.title .. "' for " .. player.Name)
end

-- Handles an accusation submitted by a player.
-- Validates the guess against the stored solution and sends the result back.
local function onAccusationSubmitted(player: Player, guess: any)
	-- Validate that the guess has the correct structure
	if typeof(guess) ~= "table" then
		warn("CaseService: invalid accusation from " .. player.Name .. " — not a table")
		return
	end
	if typeof(guess.suspectId) ~= "string" or guess.suspectId == "" then
		warn("CaseService: invalid accusation from " .. player.Name .. " — missing suspectId")
		return
	end
	if typeof(guess.weaponId) ~= "string" or guess.weaponId == "" then
		warn("CaseService: invalid accusation from " .. player.Name .. " — missing weaponId")
		return
	end
	if typeof(guess.locationId) ~= "string" or guess.locationId == "" then
		warn("CaseService: invalid accusation from " .. player.Name .. " — missing locationId")
		return
	end

	-- Check that the player has an active case
	local serverCase = activeCases[player.UserId]
	if not serverCase then
		warn("CaseService: " .. player.Name .. " submitted an accusation but has no active case")
		return
	end

	if serverCase.isSolved then
		warn("CaseService: " .. player.Name .. " submitted an accusation on an already solved case")
		return
	end

	-- Compare the guess to the solution
	local solution = serverCase.solution
	local isCorrect = guess.suspectId == solution.suspectId
		and guess.weaponId == solution.weaponId
		and guess.locationId == solution.locationId

	if isCorrect then
		serverCase.isSolved = true
		activeCases[player.UserId] = serverCase

		local result: GameTypes.AccusationResult = {
			isCorrect = true,
			message = "Correct. The case is solved.",
		}
		AccusationResult:FireClient(player, result)
		print("CaseService: " .. player.Name .. " solved the case correctly")

	else
		wrongAccusations[player.UserId] = (wrongAccusations[player.UserId] or 0) + 1
		local attempts = wrongAccusations[player.UserId]
		local remaining = GameConfig.MAX_WRONG_ACCUSATIONS - attempts

		if remaining <= 0 then
			-- Player has used all their accusations
			local result: GameTypes.AccusationResult = {
				isCorrect = false,
				message = "Wrong. You have no more accusations remaining. The case is closed.",
			}
			AccusationResult:FireClient(player, result)
			CaseEnded:FireClient(player, { reason = "accusations_exhausted", solution = solution })
			activeCases[player.UserId] = nil
			wrongAccusations[player.UserId] = nil
			print("CaseService: " .. player.Name .. " exhausted all accusations")
		else
			local result: GameTypes.AccusationResult = {
				isCorrect = false,
				message = "Wrong. " .. remaining .. " accusation(s) remaining.",
			}
			AccusationResult:FireClient(player, result)
			print("CaseService: " .. player.Name .. " submitted a wrong accusation — " .. remaining .. " remaining")
		end
	end
end

-- Handles a player requesting to discover a clue by its id.
local function onClueDiscovered(player: Player, clueId: any)
	if typeof(clueId) ~= "string" or clueId == "" then
		warn("CaseService: invalid clueId from " .. player.Name)
		return
	end

	local serverCase = activeCases[player.UserId]
	if not serverCase then
		warn("CaseService: " .. player.Name .. " tried to discover a clue but has no active case")
		return
	end

	-- Find and mark the clue as discovered
	for _, clue in ipairs(serverCase.clues) do
		if clue.id == clueId then
			if clue.isDiscovered then
				return -- Already discovered, no action needed
			end
			clue.isDiscovered = true
			-- Send the discovered clue back to the client
			ClueDiscovered:FireClient(player, clue)
			print("CaseService: " .. player.Name .. " discovered clue '" .. clueId .. "'")
			return
		end
	end

	warn("CaseService: clue '" .. clueId .. "' not found in active case for " .. player.Name)
end

-- Clean up when a player leaves
local function onPlayerRemoving(player: Player)
	activeCases[player.UserId] = nil
	wrongAccusations[player.UserId] = nil
end

-- Connect events
AccusationSubmitted.OnServerEvent:Connect(onAccusationSubmitted)
ClueDiscovered.OnServerEvent:Connect(onClueDiscovered)
StartCase.OnServerEvent:Connect(function(player: Player, config: any)
	startCaseForPlayer(player, config)
end)
Players.PlayerRemoving:Connect(onPlayerRemoving)

-- Start a case for each player when they join
-- NOTE: In Phase 8, this will be triggered by LobbyController when player selects a mode
-- For now, cases only start when explicitly requested
-- Players.PlayerAdded:Connect(function(player: Player)
-- 	task.wait(2)
-- 	startCaseForPlayer(player)
-- end)

-- Uncomment below only for prototype testing without lobby
-- for _, player in ipairs(Players:GetPlayers()) do
-- 	task.wait(2)
-- 	startCaseForPlayer(player)
-- end

print("CaseService: ready")
