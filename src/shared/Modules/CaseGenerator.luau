-- CaseGenerator
-- Assembles a complete, validated mystery case.
-- This is the only module the server needs to call to get a ready-to-use case.
-- Internally calls SolutionGenerator, ClueGenerator, and CaseValidator in the correct order.
-- Never returns a case that has not passed validation.

local Types = require(script.Parent.Parent.Types.GameTypes)
local GameConfig = require(script.Parent.Parent.Config.GameConfig)
local SolutionGenerator = require(script.Parent.SolutionGenerator)
local ClueGenerator = require(script.Parent.ClueGenerator)
local CaseValidator = require(script.Parent.CaseValidator)

local CaseGenerator = {}

-- Maximum number of times to retry generation if validation fails.
local MAX_RETRIES = 10

-- Generates a unique case id.
local function makeCaseId(): string
	return "case_" .. tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999))
end

-- The prototype case data used in Phase 6.
-- Four suspects, three weapons, four locations — as defined in GameConfig.
-- In later phases this will be replaced by dynamic story-driven data.
local PROTOTYPE_SUSPECTS: { Types.Suspect } = {
	{
		id = "suspect_01",
		name = "Detective Reyes",
		description = "A retired detective who returned to the city after years abroad. Calm under pressure.",
		isAlive = true,
		isCompanion = false,
	},
	{
		id = "suspect_02",
		name = "Mayor Santos",
		description = "The city's most powerful figure. Known for charm and secrets in equal measure.",
		isAlive = true,
		isCompanion = false,
	},
	{
		id = "suspect_03",
		name = "Teacher Cruz",
		description = "A respected teacher at Westbridge Academy. Quiet, observant, and rarely surprised.",
		isAlive = true,
		isCompanion = false,
	},
	{
		id = "suspect_04",
		name = "Doctor Lim",
		description = "The city's only forensic physician. Has access to information others cannot reach.",
		isAlive = true,
		isCompanion = false,
	},
}

local PROTOTYPE_WEAPONS: { Types.Weapon } = {
	{
		id = "weapon_01",
		name = "Letter Opener",
		description = "A sharp silver tool found on the victim's desk.",
	},
	{
		id = "weapon_02",
		name = "Rope",
		description = "A length of braided rope. Origin unknown.",
	},
	{
		id = "weapon_03",
		name = "Poison",
		description = "An odorless compound. Difficult to detect without specialized equipment.",
	},
}

local PROTOTYPE_LOCATIONS: { Types.Location } = {
	{
		id = "location_01",
		name = "The Library",
		description = "Floor-to-ceiling shelves, dim lighting, and the smell of old paper.",
	},
	{
		id = "location_02",
		name = "The Rooftop",
		description = "An unlocked access door, a city view, and no witnesses.",
	},
	{
		id = "location_03",
		name = "The Kitchen",
		description = "Industrial equipment, sharp tools, and evidence of a recent struggle.",
	},
	{
		id = "location_04",
		name = "The Garden",
		description = "Overgrown hedges, hidden corners, and disturbed soil near the east wall.",
	},
}

-- Generates a complete, validated ServerCase using the prototype data.
-- Returns nil if validation fails after MAX_RETRIES attempts.
function CaseGenerator.generatePrototype(config: Types.SessionConfig): Types.ServerCase?
	local suspects = PROTOTYPE_SUSPECTS
	local weapons = PROTOTYPE_WEAPONS
	local locations = PROTOTYPE_LOCATIONS

	for attempt = 1, MAX_RETRIES do
		-- Step 1: Generate the solution
		local solution = SolutionGenerator.generate(suspects, weapons, locations)
		if not solution then
			warn("CaseGenerator: SolutionGenerator returned nil on attempt " .. attempt)
			continue
		end

		-- Step 2: Validate the solution references valid entries
		local solutionIsValid = SolutionGenerator.validate(solution, suspects, weapons, locations)
		if not solutionIsValid then
			warn("CaseGenerator: solution failed reference validation on attempt " .. attempt)
			continue
		end

		-- Step 3: Generate clues from the solution
		local clues = ClueGenerator.generate(solution, suspects, weapons, locations)
		if #clues == 0 then
			warn("CaseGenerator: ClueGenerator returned no clues on attempt " .. attempt)
			continue
		end

		-- Step 4: Validate the puzzle has exactly one solution
		local validation = CaseValidator.validate(suspects, weapons, locations, clues, solution)
		if not validation.isValid then
			warn("CaseGenerator: " .. validation.message .. " (attempt " .. attempt .. ")")
			continue
		end

		-- Step 5: Assemble the complete ServerCase
		local serverCase: Types.ServerCase = {
			id = makeCaseId(),
			title = "The Vanishing at Westbridge",
			description = "A prominent figure has been found dead in the city. No witnesses. No obvious motive. Only the evidence remains — and it is pointing in several directions at once.",
			suspects = suspects,
			weapons = weapons,
			locations = locations,
			clues = clues,
			timeLimitSeconds = if config.timeLimitEnabled then config.timeLimitSeconds else nil,
			isActive = true,
			isSolved = false,
			solution = solution,
		}

		return serverCase
	end

	warn("CaseGenerator: failed to generate a valid case after " .. MAX_RETRIES .. " attempts")
	return nil
end

-- Strips the solution from a ServerCase before sending it to clients.
-- Always call this before replicating case data to any client.
function CaseGenerator.toClientCase(serverCase: Types.ServerCase): Types.Case
	return {
		id = serverCase.id,
		title = serverCase.title,
		description = serverCase.description,
		suspects = serverCase.suspects,
		weapons = serverCase.weapons,
		locations = serverCase.locations,
		clues = serverCase.clues,
		timeLimitSeconds = serverCase.timeLimitSeconds,
		isActive = serverCase.isActive,
		isSolved = serverCase.isSolved,
	}
end

return CaseGenerator
