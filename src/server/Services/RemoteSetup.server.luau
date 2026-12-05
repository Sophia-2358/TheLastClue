-- RemoteSetup
-- Creates all RemoteEvents used for client-server communication.
-- This script runs first so that remotes exist before any client script tries to use them.
-- Clients access remotes via ReplicatedStorage.Remotes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create the Remotes folder if it does not exist
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

-- CaseStarted: Server → Client
-- Fired when a new case is ready. Carries the ClientCase data.
local CaseStarted = Instance.new("RemoteEvent")
CaseStarted.Name = "CaseStarted"
CaseStarted.Parent = remotes

-- AccusationSubmitted: Client → Server
-- Fired when a player submits their accusation guess.
local AccusationSubmitted = Instance.new("RemoteEvent")
AccusationSubmitted.Name = "AccusationSubmitted"
AccusationSubmitted.Parent = remotes

-- AccusationResult: Server → Client
-- Fired after the server validates an accusation. Carries AccusationResult data.
local AccusationResult = Instance.new("RemoteEvent")
AccusationResult.Name = "AccusationResult"
AccusationResult.Parent = remotes

-- ClueDiscovered: Client → Server (request) and Server → Client (confirmation)
-- Client fires this to request discovering a clue.
-- Server fires this back with the full clue data once confirmed.
local ClueDiscovered = Instance.new("RemoteEvent")
ClueDiscovered.Name = "ClueDiscovered"
ClueDiscovered.Parent = remotes

-- CaseEnded: Server → Client
-- Fired when a case ends due to exhausted accusations or other server-side conditions.
local CaseEnded = Instance.new("RemoteEvent")
CaseEnded.Name = "CaseEnded"
CaseEnded.Parent = remotes

print("RemoteSetup: all remotes created")
