-- SolutionGenerator
-- Picks the correct culprit, weapon, and location for a case.
-- Always call this first before generating clues or building the full case.
-- The solution returned here must never be sent to the client.

local Types = require(script.Parent.Parent.Types.GameTypes)

local SolutionGenerator = {}

-- Picks one random item from a list.
-- Returns nil if the list is empty.
local function pickRandom(list: { any }): any
	if #list == 0 then
		return nil
	end
	return list[math.random(1, #list)]
end

-- Generates a solution by randomly selecting one suspect, one weapon,
-- and one location from the provided lists.
-- Returns nil if any of the lists are empty.
function SolutionGenerator.generate(
	suspects: { Types.Suspect },
	weapons: { Types.Weapon },
	locations: { Types.Location }
): Types.Solution?

	if #suspects == 0 then
		warn("SolutionGenerator: suspects list is empty — cannot generate solution")
		return nil
	end

	if #weapons == 0 then
		warn("SolutionGenerator: weapons list is empty — cannot generate solution")
		return nil
	end

	if #locations == 0 then
		warn("SolutionGenerator: locations list is empty — cannot generate solution")
		return nil
	end

	local chosenSuspect: Types.Suspect = pickRandom(suspects)
	local chosenWeapon: Types.Weapon = pickRandom(weapons)
	local chosenLocation: Types.Location = pickRandom(locations)

	local solution: Types.Solution = {
		suspectId = chosenSuspect.id,
		weaponId = chosenWeapon.id,
		locationId = chosenLocation.id,
	}

	return solution
end

-- Checks whether a solution is complete and refers to valid entries
-- in the provided suspect, weapon, and location lists.
-- Use this to catch generation errors before building clues.
function SolutionGenerator.validate(
	solution: Types.Solution,
	suspects: { Types.Suspect },
	weapons: { Types.Weapon },
	locations: { Types.Location }
): boolean

	local suspectFound = false
	for _, suspect in ipairs(suspects) do
		if suspect.id == solution.suspectId then
			suspectFound = true
			break
		end
	end

	if not suspectFound then
		warn("SolutionGenerator: solution suspectId '" .. solution.suspectId .. "' not found in suspects list")
		return false
	end

	local weaponFound = false
	for _, weapon in ipairs(weapons) do
		if weapon.id == solution.weaponId then
			weaponFound = true
			break
		end
	end

	if not weaponFound then
		warn("SolutionGenerator: solution weaponId '" .. solution.weaponId .. "' not found in weapons list")
		return false
	end

	local locationFound = false
	for _, location in ipairs(locations) do
		if location.id == solution.locationId then
			locationFound = true
			break
		end
	end

	if not locationFound then
		warn("SolutionGenerator: solution locationId '" .. solution.locationId .. "' not found in locations list")
		return false
	end

	return true
end

return SolutionGenerator
