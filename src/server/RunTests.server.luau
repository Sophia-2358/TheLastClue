-- RunTests
-- Runs all unit tests when the server starts.
-- Remove this file before publishing the game.

local ServerScriptService = game:GetService("ServerScriptService")
local Tests = ServerScriptService:WaitForChild("Tests")

local ok, err = pcall(function()
	require(Tests:WaitForChild("TestCaseGeneration"))
end)

if not ok then
	warn("RunTests: " .. tostring(err))
end
