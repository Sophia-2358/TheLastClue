-- Main
-- Entry point for all client scripts.
-- Loads all controllers and UI modules in the correct order.
-- Plays the main intro cinematic on first visit.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local Controllers = script.Parent.Controllers

-- Load controllers
local CharacterController = require(Controllers.CharacterController)
local CameraController = require(Controllers.CameraController)
local StoryController = require(Controllers.StoryController)
local LobbyController = require(Controllers.LobbyController)
local CaseController = require(Controllers.CaseController)

-- Load UI
local UI = script.Parent.UI
require(UI.CaseUI)

-- Play the main introduction cinematic when the player first joins
-- After the cinematic, the lobby becomes interactive
task.spawn(function()
	task.wait(1) -- Wait for everything to load

	-- Always play intro in Studio for testing
	-- In production, check hasSeenIntro() to skip for returning players
	StoryController.playMainIntro(function()
		print("Main: intro complete — lobby is now active")
	end)
end)
