-- CaseValidator
-- Confirms that a generated case has exactly one valid solution.
-- Always call this after ClueGenerator and before marking a case as ready.
-- If validation fails, the case must be regenerated — never show an invalid case to players.

local Types = require(script.Parent.Parent.Types.GameTypes)
local DeductionSolver = require(script.Parent.DeductionSolver)

local CaseValidator = {}

export type ValidationResult = {
	isValid: boolean,
	possibleCount: number, -- Number of combinations still possible after all clues are applied
	message: string,       -- Description of why validation passed or failed
}

-- Validates a case by applying all clues to the deduction grid
-- and checking that exactly one combination remains possible.
-- All clues are marked as discovered for this check — the validator
-- assumes the player has access to every clue.
function CaseValidator.validate(
	suspects: { Types.Suspect },
	weapons: { Types.Weapon },
	locations: { Types.Location },
	clues: { Types.Clue },
	solution: Types.Solution
): ValidationResult

	if #suspects == 0 or #weapons == 0 or #locations == 0 then
		return {
			isValid = false,
			possibleCount = 0,
			message = "CaseValidator: case is missing suspects, weapons, or locations",
		}
	end

	if #clues == 0 then
		return {
			isValid = false,
			possibleCount = 0,
			message = "CaseValidator: case has no clues — cannot validate",
		}
	end

	-- Build the full grid of all possible combinations
	local grid = DeductionSolver.buildGrid(suspects, weapons, locations)

	-- Mark all clues as discovered for validation purposes
	-- We are checking whether the full clue set produces exactly one solution
	local discoveredClues: { Types.Clue } = {}
	for _, clue in ipairs(clues) do
		local discovered = {
			id = clue.id,
			text = clue.text,
			revealsAbout = clue.revealsAbout,
			targetId = clue.targetId,
			isElimination = clue.isElimination,
			isDiscovered = true, -- Force all clues to discovered for this check
		}
		table.insert(discoveredClues, discovered)
	end

	-- Apply all clues to the grid
	local solvedGrid = DeductionSolver.applyClues(grid, discoveredClues)

	-- Count how many combinations remain possible
	local possibleCount = DeductionSolver.countPossible(solvedGrid)

	if possibleCount == 0 then
		return {
			isValid = false,
			possibleCount = 0,
			message = "CaseValidator: no valid solution remains after applying all clues — clues are too restrictive",
		}
	end

	if possibleCount > 1 then
		-- Check if the actual solution is among the remaining possibilities
		local possibleEntries = DeductionSolver.getPossibleEntries(solvedGrid)
		local solutionFound = false
		for _, entry in ipairs(possibleEntries) do
			if DeductionSolver.matchesSolution(entry, solution) then
				solutionFound = true
				break
			end
		end

		if not solutionFound then
			return {
				isValid = false,
				possibleCount = possibleCount,
				message = "CaseValidator: " .. possibleCount .. " combinations remain possible but the actual solution is not among them — clues are inconsistent with the solution",
			}
		end

		return {
			isValid = false,
			possibleCount = possibleCount,
			message = "CaseValidator: " .. possibleCount .. " combinations remain possible — puzzle is ambiguous and has no unique solution",
		}
	end

	-- Exactly one combination remains — confirm it matches the solution
	local possibleEntries = DeductionSolver.getPossibleEntries(solvedGrid)
	local remaining = possibleEntries[1]

	if not DeductionSolver.matchesSolution(remaining, solution) then
		return {
			isValid = false,
			possibleCount = 1,
			message = "CaseValidator: exactly one combination remains but it does not match the generated solution — logic error in clue generation",
		}
	end

	return {
		isValid = true,
		possibleCount = 1,
		message = "CaseValidator: valid — exactly one solution exists and it matches the generated solution",
	}
end

return CaseValidator
