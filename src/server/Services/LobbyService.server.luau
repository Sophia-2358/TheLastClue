-- LobbyService
-- Manages the lobby state for all players.
-- Handles player spawning in the lobby, game mode selection,
-- and transitioning players from lobby to investigation and back.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local remotes = ReplicatedStorage:WaitForChild("Remotes")

-- Wait for CaseService to be available
local Server = ServerScriptService:WaitForChild("Server")

-- RemoteEvents for lobby
local GameModeSelected = Instance.new("RemoteEvent")
GameModeSelected.Name = "GameModeSelected"
GameModeSelected.Parent = remotes

local TransitionToLobby = Instance.new("RemoteEvent")
TransitionToLobby.Name = "TransitionToLobby"
TransitionToLobby.Parent = remotes

local TransitionToInvestigation = Instance.new("RemoteEvent")
TransitionToInvestigation.Name = "TransitionToInvestigation"
TransitionToInvestigation.Parent = remotes

-- Player state tracking
-- "lobby" = player is in the lobby
-- "selecting" = player is choosing game mode
-- "investigation" = player is in a case
export type PlayerState = "lobby" | "selecting" | "investigation"

local playerStates: { [number]: PlayerState } = {}

local LobbyService = {}

-- Sets the state of a player
local function setPlayerState(player: Player, state: PlayerState)
	playerStates[player.UserId] = state
	print("LobbyService: " .. player.Name .. " state → " .. state)
end

-- Returns a player to the lobby
local function returnToLobby(player: Player)
	setPlayerState(player, "lobby")
	TransitionToLobby:FireClient(player)
end

-- Handles game mode selection from client
local function onGameModeSelected(player: Player, mode: any)
	-- Validate input
	if typeof(mode) ~= "string" then
		warn("LobbyService: invalid mode from " .. player.Name)
		return
	end
	if mode ~= "solo" and mode ~= "cooperative" and mode ~= "competitive" then
		warn("LobbyService: unknown mode '" .. mode .. "' from " .. player.Name)
		return
	end

	local currentState = playerStates[player.UserId]
	if currentState ~= "selecting" then
		warn("LobbyService: " .. player.Name .. " selected mode but is not in selecting state")
		return
	end

	setPlayerState(player, "investigation")

	-- Notify client to transition to investigation
	TransitionToInvestigation:FireClient(player, { mode = mode })

	-- Start the case for the player
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local CaseGenerator = require(Shared.Modules.CaseGenerator)
	local GameTypes = require(Shared.Types.GameTypes)
	local GameConfig = require(Shared.Config.GameConfig)

	local config: GameTypes.SessionConfig = {
		mode = mode,
		timeLimitEnabled = false,
		timeLimitSeconds = nil,
		maxPlayers = if mode == "solo" then 1 else GameConfig.MAX_PLAYERS_COOPERATIVE,
	}

	-- Fire the StartCase remote so CaseService handles it
	local StartCase = remotes:FindFirstChild("StartCase")
	if StartCase then
		StartCase:FireServer(player, config)
	end

	print("LobbyService: " .. player.Name .. " starting " .. mode .. " investigation")
end

-- Clean up when player leaves
local function onPlayerRemoving(player: Player)
	playerStates[player.UserId] = nil
end

-- Connect events
GameModeSelected.OnServerEvent:Connect(onGameModeSelected)
Players.PlayerRemoving:Connect(onPlayerRemoving)

-- Set initial state when player joins
Players.PlayerAdded:Connect(function(player: Player)
	setPlayerState(player, "lobby")
end)

-- Set state for players already in game
for _, player in ipairs(Players:GetPlayers()) do
	setPlayerState(player, "lobby")
end

print("LobbyService: ready")
