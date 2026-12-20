-- Main
-- Entry point for all client scripts.
-- Loads all controllers and UI modules in the correct order.
-- Plays the main intro cinematic on first visit.

local Controllers = script.Parent.Controllers

-- Load controllers
require(Controllers.CharacterController)
require(Controllers.CameraController)
require(Controllers.StoryController)
require(Controllers.LobbyController)
require(Controllers.SkinShopController)
require(Controllers.CaseController)

-- Load UI
local UI = script.Parent.UI
require(UI.SkinShopUI)
require(UI.CaseUI)

-- Play intro cinematic on join
local StoryController = require(Controllers.StoryController)
task.spawn(function()
	task.wait(1)
	StoryController.playMainIntro(function()
		print("Main: intro complete — lobby is now active")
	end)
end)
