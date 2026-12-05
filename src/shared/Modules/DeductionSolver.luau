-- DeductionSolver
-- Determines which combinations of suspect, weapon, and location
-- are still possible given the available clues.
-- Used by the CaseValidator to confirm exactly one solution exists,
-- and by the client to power the deduction grid.

local Types = require(script.Parent.Parent.Types.GameTypes)

local DeductionSolver = {}

-- A grid entry tracks whether a specific combination is still possible.
export type GridEntry = {
	suspectId: string,
	weaponId: string,
	locationId: string,
	isPossible: boolean,
}

-- Builds a full grid of every possible combination of suspects, weapons, and locations.
-- Every combination starts as possible — clues will eliminate entries.
function DeductionSolver.buildGrid(
	suspects: { Types.Suspect },
	weapons: { Types.Weapon },
	locations: { Types.Location }
): { GridEntry }

	local grid: { GridEntry } = {}

	for _, suspect in ipairs(suspects) do
		for _, weapon in ipairs(weapons) do
			for _, location in ipairs(locations) do
				table.insert(grid, {
					suspectId = suspect.id,
					weaponId = weapon.id,
					locationId = location.id,
					isPossible = true,
				})
			end
		end
	end

	return grid
end

-- Applies a single clue to the grid by eliminating combinations
-- that are inconsistent with what the clue reveals.
-- Positive clues (isElimination = false) eliminate all entries that do NOT include targetId.
-- Elimination clues (isElimination = true) eliminate all entries that DO include targetId.
local function applyClue(grid: { GridEntry }, clue: Types.Clue)
	for _, entry in ipairs(grid) do
		if not entry.isPossible then
			continue
		end

		if clue.revealsAbout == "suspect" then
			if clue.isElimination then
				-- This suspect is ruled out — eliminate all entries that include them
				if entry.suspectId == clue.targetId then
					entry.isPossible = false
				end
			else
				-- This suspect is the culprit — eliminate all entries that do not include them
				if entry.suspectId ~= clue.targetId then
					entry.isPossible = false
				end
			end

		elseif clue.revealsAbout == "weapon" then
			if clue.isElimination then
				if entry.weaponId == clue.targetId then
					entry.isPossible = false
				end
			else
				if entry.weaponId ~= clue.targetId then
					entry.isPossible = false
				end
			end

		elseif clue.revealsAbout == "location" then
			if clue.isElimination then
				if entry.locationId == clue.targetId then
					entry.isPossible = false
				end
			else
				if entry.locationId ~= clue.targetId then
					entry.isPossible = false
				end
			end
		end
	end
end

-- Applies all discovered clues to the grid and returns the updated grid.
-- Only clues where isDiscovered = true are applied.
-- Call this whenever the player discovers a new clue.
function DeductionSolver.applyClues(
	grid: { GridEntry },
	clues: { Types.Clue }
): { GridEntry }

	for _, clue in ipairs(clues) do
		if clue.isDiscovered then
			applyClue(grid, clue)
		end
	end

	return grid
end

-- Counts how many combinations remain possible in the grid.
function DeductionSolver.countPossible(grid: { GridEntry }): number
	local count = 0
	for _, entry in ipairs(grid) do
		if entry.isPossible then
			count += 1
		end
	end
	return count
end

-- Returns all entries that are still marked as possible.
function DeductionSolver.getPossibleEntries(grid: { GridEntry }): { GridEntry }
	local possible: { GridEntry } = {}
	for _, entry in ipairs(grid) do
		if entry.isPossible then
			table.insert(possible, entry)
		end
	end
	return possible
end

-- Checks whether a specific combination matches the solution.
function DeductionSolver.matchesSolution(entry: GridEntry, solution: Types.Solution): boolean
	return entry.suspectId == solution.suspectId
		and entry.weaponId == solution.weaponId
		and entry.locationId == solution.locationId
end

return DeductionSolver
