-- ClueGenerator
-- Generates clues for a case based on the correct solution.
-- Never call this before the solution has been generated and validated.
-- All clues are derived from the solution — they are never generated independently.

local Types = require(script.Parent.Parent.Types.GameTypes)
local GameConfig = require(script.Parent.Parent.Config.GameConfig)

local ClueGenerator = {}

-- Clue templates for each category.
-- {name} is replaced with the actual suspect, weapon, or location name.
-- Each template produces a clue that is true given the solution.

local SUSPECT_CLUES = {
	"A witness saw {name} near the scene shortly before the incident.",
	"Traces of {name}'s belongings were found at the crime scene.",
	"{name} was the last person seen with the victim.",
	"Someone matching {name}'s description was spotted leaving in a hurry.",
	"{name} had a known conflict with the victim in recent weeks.",
}

local SUSPECT_ELIMINATION_CLUES = {
	"{name} has a confirmed alibi for the time of the incident.",
	"Multiple witnesses place {name} far from the scene.",
	"{name} had no known motive or connection to the victim.",
}

local WEAPON_CLUES = {
	"The coroner's report is consistent with an injury caused by {name}.",
	"Marks found on the scene suggest {name} was involved.",
	"A {name} was reported missing from the premises the day before.",
	"Residue matching a {name} was found near the victim.",
}

local WEAPON_ELIMINATION_CLUES = {
	"The {name} was found untouched and accounted for.",
	"The nature of the injuries rules out the use of {name}.",
}

local LOCATION_CLUES = {
	"Evidence of a struggle was found at {name}.",
	"The victim was last seen heading toward {name}.",
	"A trail of evidence leads directly to {name}.",
	"An anonymous tip points to {name} as the site of the crime.",
}

local LOCATION_ELIMINATION_CLUES = {
	"{name} was locked and undisturbed — no incident occurred there.",
	"Security records confirm nothing unusual happened at {name}.",
}

-- Replaces {name} in a template string with the given name.
local function fillTemplate(template: string, name: string): string
	return template:gsub("{name}", name)
end

-- Picks one random item from a list.
local function pickRandom(list: { any }): any
	return list[math.random(1, #list)]
end

-- Finds the name of a suspect, weapon, or location by its id.
local function findName(list: { any }, id: string): string?
	for _, item in ipairs(list) do
		if item.id == id then
			return item.name
		end
	end
	return nil
end

-- Generates a unique clue id.
local function makeClueId(index: number): string
	return "clue_" .. string.format("%02d", index)
end

-- Generates a set of clues for a case.
-- Produces both positive clues (pointing toward the solution)
-- and elimination clues (ruling out incorrect suspects, weapons, locations).
-- Returns a list of Clue objects ready to be attached to a case.
function ClueGenerator.generate(
	solution: Types.Solution,
	suspects: { Types.Suspect },
	weapons: { Types.Weapon },
	locations: { Types.Location }
): { Types.Clue }

	local clues: { Types.Clue } = {}
	local clueIndex = 1

	-- Find the names of the correct culprit, weapon, and location
	local culpritName = findName(suspects, solution.suspectId)
	local weaponName = findName(weapons, solution.weaponId)
	local locationName = findName(locations, solution.locationId)

	if not culpritName or not weaponName or not locationName then
		warn("ClueGenerator: solution references an id not found in the provided lists")
		return clues
	end

	-- Generate one positive clue for the culprit
	local suspectClueText = fillTemplate(pickRandom(SUSPECT_CLUES), culpritName)
	table.insert(clues, {
		id = makeClueId(clueIndex),
		text = suspectClueText,
		revealsAbout = "suspect",
		targetId = solution.suspectId,
		isElimination = false,
		isDiscovered = false,
	})
	clueIndex += 1

	-- Generate one positive clue for the weapon
	local weaponClueText = fillTemplate(pickRandom(WEAPON_CLUES), weaponName)
	table.insert(clues, {
		id = makeClueId(clueIndex),
		text = weaponClueText,
		revealsAbout = "weapon",
		targetId = solution.weaponId,
		isElimination = false,
		isDiscovered = false,
	})
	clueIndex += 1

	-- Generate one positive clue for the location
	local locationClueText = fillTemplate(pickRandom(LOCATION_CLUES), locationName)
	table.insert(clues, {
		id = makeClueId(clueIndex),
		text = locationClueText,
		revealsAbout = "location",
		targetId = solution.locationId,
		isElimination = false,
		isDiscovered = false,
	})
	clueIndex += 1

	-- Generate elimination clues for incorrect suspects
	for _, suspect in ipairs(suspects) do
		if suspect.id ~= solution.suspectId then
			local text = fillTemplate(pickRandom(SUSPECT_ELIMINATION_CLUES), suspect.name)
			table.insert(clues, {
				id = makeClueId(clueIndex),
				text = text,
				revealsAbout = "suspect",
				targetId = suspect.id,
				isElimination = true,
				isDiscovered = false,
			})
			clueIndex += 1
		end
	end

	-- Generate elimination clues for incorrect weapons
	for _, weapon in ipairs(weapons) do
		if weapon.id ~= solution.weaponId then
			local text = fillTemplate(pickRandom(WEAPON_ELIMINATION_CLUES), weapon.name)
			table.insert(clues, {
				id = makeClueId(clueIndex),
				text = text,
				revealsAbout = "weapon",
				targetId = weapon.id,
				isElimination = true,
				isDiscovered = false,
			})
			clueIndex += 1
		end
	end

	-- Generate elimination clues for incorrect locations
	for _, location in ipairs(locations) do
		if location.id ~= solution.locationId then
			local text = fillTemplate(pickRandom(LOCATION_ELIMINATION_CLUES), location.name)
			table.insert(clues, {
				id = makeClueId(clueIndex),
				text = text,
				revealsAbout = "location",
				targetId = location.id,
				isElimination = true,
				isDiscovered = false,
			})
			clueIndex += 1
		end
	end

	-- Warn if clue count falls outside configured limits
	if #clues < GameConfig.MIN_CLUES then
		warn("ClueGenerator: generated only " .. #clues .. " clues — below minimum of " .. GameConfig.MIN_CLUES)
	end

	if #clues > GameConfig.MAX_CLUES then
		warn("ClueGenerator: generated " .. #clues .. " clues — above maximum of " .. GameConfig.MAX_CLUES)
	end

	return clues
end

return ClueGenerator
