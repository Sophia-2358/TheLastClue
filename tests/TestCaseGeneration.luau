-- TestCaseGeneration
-- Unit tests for the core case generation system.
-- Tests SolutionGenerator, ClueGenerator, DeductionSolver, CaseValidator, and CaseGenerator.
-- Run this file in Roblox Studio by placing it in ServerScriptService and pressing Play.
-- Check the Output window for results.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local GameTypes = require(Shared.Types.GameTypes)
local GameConfig = require(Shared.Config.GameConfig)
local SolutionGenerator = require(Shared.Modules.SolutionGenerator)
local ClueGenerator = require(Shared.Modules.ClueGenerator)
local DeductionSolver = require(Shared.Modules.DeductionSolver)
local CaseValidator = require(Shared.Modules.CaseValidator)
local CaseGenerator = require(Shared.Modules.CaseGenerator)

-- Test runner helpers

local passed = 0
local failed = 0

local function check(label: string, condition: boolean)
	if condition then
		print("  ✓ " .. label)
		passed += 1
	else
		warn("  ✗ FAILED: " .. label)
		failed += 1
	end
end

local function section(title: string)
	print("\n[ " .. title .. " ]")
end

-- Shared test data

local TEST_SUSPECTS: { GameTypes.Suspect } = {
	{ id = "s1", name = "Alpha", description = "Suspect one", isAlive = true, isCompanion = false },
	{ id = "s2", name = "Beta",  description = "Suspect two", isAlive = true, isCompanion = false },
	{ id = "s3", name = "Gamma", description = "Suspect three", isAlive = true, isCompanion = false },
}

local TEST_WEAPONS: { GameTypes.Weapon } = {
	{ id = "w1", name = "Knife",  description = "Weapon one" },
	{ id = "w2", name = "Rope",   description = "Weapon two" },
}

local TEST_LOCATIONS: { GameTypes.Location } = {
	{ id = "l1", name = "Library",  description = "Location one" },
	{ id = "l2", name = "Rooftop",  description = "Location two" },
}

-- ============================================================
-- SolutionGenerator Tests
-- ============================================================

section("SolutionGenerator")

do
	local solution = SolutionGenerator.generate(TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)

	check("generate() returns a non-nil solution", solution ~= nil)

	if solution then
		check("solution has a suspectId", typeof(solution.suspectId) == "string" and solution.suspectId ~= "")
		check("solution has a weaponId",  typeof(solution.weaponId)  == "string" and solution.weaponId  ~= "")
		check("solution has a locationId",typeof(solution.locationId)== "string" and solution.locationId~= "")

		local valid = SolutionGenerator.validate(solution, TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)
		check("validate() returns true for a valid solution", valid == true)

		-- validate() should catch an invalid suspectId
		local badSolution: GameTypes.Solution = {
			suspectId  = "NONEXISTENT",
			weaponId   = solution.weaponId,
			locationId = solution.locationId,
		}
		local badValid = SolutionGenerator.validate(badSolution, TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)
		check("validate() returns false for an unknown suspectId", badValid == false)
	end
end

do
	-- generate() with empty lists should return nil
	local nilSolution = SolutionGenerator.generate({}, TEST_WEAPONS, TEST_LOCATIONS)
	check("generate() returns nil when suspects list is empty", nilSolution == nil)
end

-- ============================================================
-- ClueGenerator Tests
-- ============================================================

section("ClueGenerator")

do
	local solution = SolutionGenerator.generate(TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)
	assert(solution, "SolutionGenerator must work for ClueGenerator tests to run")

	local clues = ClueGenerator.generate(solution, TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)

	check("generate() returns at least one clue", #clues > 0)
	check("clue count meets minimum", #clues >= GameConfig.MIN_CLUES)

	-- Every clue must have required fields
	local allValid = true
	for _, clue in ipairs(clues) do
		if typeof(clue.id) ~= "string" or clue.id == "" then allValid = false end
		if typeof(clue.text) ~= "string" or clue.text == "" then allValid = false end
		if clue.revealsAbout ~= "suspect" and clue.revealsAbout ~= "weapon" and clue.revealsAbout ~= "location" then allValid = false end
		if typeof(clue.targetId) ~= "string" or clue.targetId == "" then allValid = false end
		if typeof(clue.isElimination) ~= "boolean" then allValid = false end
		if typeof(clue.isDiscovered) ~= "boolean" then allValid = false end
	end
	check("every clue has all required fields", allValid)

	-- There must be at least one positive clue for each category
	local hasPositiveSuspect   = false
	local hasPositiveWeapon    = false
	local hasPositiveLocation  = false
	for _, clue in ipairs(clues) do
		if not clue.isElimination then
			if clue.revealsAbout == "suspect"  then hasPositiveSuspect  = true end
			if clue.revealsAbout == "weapon"   then hasPositiveWeapon   = true end
			if clue.revealsAbout == "location" then hasPositiveLocation = true end
		end
	end
	check("at least one positive suspect clue exists",  hasPositiveSuspect)
	check("at least one positive weapon clue exists",   hasPositiveWeapon)
	check("at least one positive location clue exists", hasPositiveLocation)

	-- Positive clues must reference the solution
	local positiveTargetsMatchSolution = true
	for _, clue in ipairs(clues) do
		if not clue.isElimination then
			if clue.revealsAbout == "suspect"  and clue.targetId ~= solution.suspectId  then positiveTargetsMatchSolution = false end
			if clue.revealsAbout == "weapon"   and clue.targetId ~= solution.weaponId   then positiveTargetsMatchSolution = false end
			if clue.revealsAbout == "location" and clue.targetId ~= solution.locationId then positiveTargetsMatchSolution = false end
		end
	end
	check("positive clues reference the correct solution ids", positiveTargetsMatchSolution)

	-- Elimination clues must NOT reference the solution
	local eliminationTargetsDontMatchSolution = true
	for _, clue in ipairs(clues) do
		if clue.isElimination then
			if clue.revealsAbout == "suspect"  and clue.targetId == solution.suspectId  then eliminationTargetsDontMatchSolution = false end
			if clue.revealsAbout == "weapon"   and clue.targetId == solution.weaponId   then eliminationTargetsDontMatchSolution = false end
			if clue.revealsAbout == "location" and clue.targetId == solution.locationId then eliminationTargetsDontMatchSolution = false end
		end
	end
	check("elimination clues do not reference the solution ids", eliminationTargetsDontMatchSolution)
end

-- ============================================================
-- DeductionSolver Tests
-- ============================================================

section("DeductionSolver")

do
	-- Build grid: 3 suspects × 2 weapons × 2 locations = 12 combinations
	local grid = DeductionSolver.buildGrid(TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)
	check("buildGrid() produces 12 combinations for 3×2×2", #grid == 12)
	check("countPossible() returns 12 on fresh grid", DeductionSolver.countPossible(grid) == 12)

	-- Apply one elimination clue for suspect s2
	local eliminationClue: GameTypes.Clue = {
		id = "test_clue_01",
		text = "Beta has an alibi.",
		revealsAbout = "suspect",
		targetId = "s2",
		isElimination = true,
		isDiscovered = true,
	}
	local updatedGrid = DeductionSolver.applyClues(grid, { eliminationClue })
	-- All entries with s2 should be eliminated: 2 weapons × 2 locations = 4 eliminated
	check("eliminating one suspect removes 4 entries (2w×2l)", DeductionSolver.countPossible(updatedGrid) == 8)

	-- Apply one positive clue for weapon w1
	local positiveClue: GameTypes.Clue = {
		id = "test_clue_02",
		text = "The Knife was used.",
		revealsAbout = "weapon",
		targetId = "w1",
		isElimination = false,
		isDiscovered = true,
	}
	local updatedGrid2 = DeductionSolver.applyClues(updatedGrid, { positiveClue })
	-- After eliminating s2 (8 remain) and keeping only w1 (half of 8 = 4):
	check("positive weapon clue halves remaining entries", DeductionSolver.countPossible(updatedGrid2) == 4)

	-- matchesSolution check
	local testSolution: GameTypes.Solution = { suspectId = "s1", weaponId = "w1", locationId = "l1" }
	local entries = DeductionSolver.getPossibleEntries(updatedGrid2)
	local matchFound = false
	for _, entry in ipairs(entries) do
		if DeductionSolver.matchesSolution(entry, testSolution) then
			matchFound = true
			break
		end
	end
	check("matchesSolution() finds the correct entry in the grid", matchFound)
end

-- ============================================================
-- CaseValidator Tests
-- ============================================================

section("CaseValidator")

do
	local solution = SolutionGenerator.generate(TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)
	assert(solution)
	local clues = ClueGenerator.generate(solution, TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS)

	-- A fully generated case should be valid
	local result = CaseValidator.validate(TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS, clues, solution)
	check("valid case passes validation", result.isValid == true)
	check("valid case has possibleCount of 1", result.possibleCount == 1)

	-- A case with no clues should fail
	local noClueResult = CaseValidator.validate(TEST_SUSPECTS, TEST_WEAPONS, TEST_LOCATIONS, {}, solution)
	check("case with no clues fails validation", noClueResult.isValid == false)

	-- A case with empty suspects should fail
	local noSuspectResult = CaseValidator.validate({}, TEST_WEAPONS, TEST_LOCATIONS, clues, solution)
	check("case with no suspects fails validation", noSuspectResult.isValid == false)
end

-- ============================================================
-- CaseGenerator Tests
-- ============================================================

section("CaseGenerator")

do
	local config: GameTypes.SessionConfig = {
		mode = "solo",
		timeLimitEnabled = false,
		timeLimitSeconds = nil,
		maxPlayers = 1,
	}

	local serverCase = CaseGenerator.generatePrototype(config)
	check("generatePrototype() returns a non-nil case", serverCase ~= nil)

	if serverCase then
		check("case has an id",          typeof(serverCase.id) == "string" and serverCase.id ~= "")
		check("case has a title",        typeof(serverCase.title) == "string" and serverCase.title ~= "")
		check("case has suspects",       #serverCase.suspects > 0)
		check("case has weapons",        #serverCase.weapons > 0)
		check("case has locations",      #serverCase.locations > 0)
		check("case has clues",          #serverCase.clues > 0)
		check("case has a solution",     serverCase.solution ~= nil)
		check("case is active",          serverCase.isActive == true)
		check("case is not solved",      serverCase.isSolved == false)
		check("time limit is nil when disabled", serverCase.timeLimitSeconds == nil)

		-- toClientCase() must strip the solution
		local clientCase = CaseGenerator.toClientCase(serverCase)
		check("toClientCase() removes solution field", (clientCase :: any).solution == nil)
		check("toClientCase() preserves suspects",     #clientCase.suspects == #serverCase.suspects)
		check("toClientCase() preserves clues",        #clientCase.clues == #serverCase.clues)
	end
end

do
	-- Test with time limit enabled
	local timedConfig: GameTypes.SessionConfig = {
		mode = "solo",
		timeLimitEnabled = true,
		timeLimitSeconds = GameConfig.DEFAULT_TIME_LIMIT_SECONDS,
		maxPlayers = 1,
	}
	local timedCase = CaseGenerator.generatePrototype(timedConfig)
	check("generatePrototype() works with time limit enabled", timedCase ~= nil)
	if timedCase then
		check("timed case has timeLimitSeconds set", timedCase.timeLimitSeconds == GameConfig.DEFAULT_TIME_LIMIT_SECONDS)
	end
end

-- ============================================================
-- Summary
-- ============================================================

print("\n========================================")
print("Test Results: " .. passed .. " passed, " .. failed .. " failed")
if failed == 0 then
	print("All tests passed. Case generation system is ready.")
else
	warn(failed .. " test(s) failed. Review warnings above before proceeding.")
end
print("========================================\n")

return {
	passed = passed,
	failed = failed,
}
