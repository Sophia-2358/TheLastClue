-- GameTypes
-- Defines all data structures used across The Last Clue.
-- Every module that handles cases, suspects, clues, or solutions must use these types.
-- Never define game data structures outside of this file.

local GameTypes = {}

-- A suspect is a character who could be the murderer.
export type Suspect = {
	id: string,        -- Unique identifier, e.g. "suspect_01"
	name: string,      -- Display name, e.g. "Detective Reyes"
	description: string, -- Short background shown to the player
	isAlive: boolean,  -- False if this NPC companion has died
	isCompanion: boolean, -- True if this character is a player companion
}

-- A location is a place where the crime could have occurred.
export type Location = {
	id: string,        -- Unique identifier, e.g. "location_01"
	name: string,      -- Display name, e.g. "The Old Theater"
	description: string, -- Short description shown to the player
}

-- A weapon is an object that could have been used in the crime.
export type Weapon = {
	id: string,        -- Unique identifier, e.g. "weapon_01"
	name: string,      -- Display name, e.g. "Letter Opener"
	description: string, -- Short description shown to the player
}

-- The solution is the correct answer to a case.
-- This type is used only on the server. It is never sent to the client.
export type Solution = {
	suspectId: string,  -- The id of the murderer
	weaponId: string,   -- The id of the weapon used
	locationId: string, -- The id of the location where the crime occurred
}

-- A clue is a piece of evidence that helps the player narrow down the solution.
export type Clue = {
	id: string,                                      -- Unique identifier
	text: string,                                    -- The clue text shown to the player
	revealsAbout: "suspect" | "weapon" | "location", -- What category this clue concerns
	targetId: string,                                -- The id of the suspect, weapon, or location this clue refers to
	isElimination: boolean,                          -- True if this clue rules out targetId; false if it points toward targetId
	isDiscovered: boolean,                           -- True if the player has found this clue
}

-- A case is one complete mystery.
-- The solution field is excluded here — it exists only in ServerCase (below).
export type Case = {
	id: string,            -- Unique identifier for this case
	title: string,         -- Display title, e.g. "The Vanishing at Westbridge"
	description: string,   -- Opening narrative shown to the player
	suspects: { Suspect }, -- List of suspects in this case
	weapons: { Weapon },   -- List of weapons in this case
	locations: { Location }, -- List of locations in this case
	clues: { Clue },       -- List of clues available to the player
	timeLimitSeconds: number?, -- Optional time limit; nil means no limit
	isActive: boolean,     -- True while the case is being investigated
	isSolved: boolean,     -- True after the player submits a correct accusation
}

-- ServerCase extends Case with the solution.
-- This type exists only on the server and is never replicated to clients.
export type ServerCase = Case & {
	solution: Solution,
}

-- A player's accusation is their submitted answer.
export type Accusation = {
	suspectId: string,
	weaponId: string,
	locationId: string,
}

-- The result returned to the player after submitting an accusation.
export type AccusationResult = {
	isCorrect: boolean,
	message: string, -- Feedback message shown to the player
}

-- GameMode defines how the session is played.
export type GameMode = "solo" | "cooperative" | "competitive"

-- SessionConfig holds the settings chosen before a case begins.
export type SessionConfig = {
	mode: GameMode,
	timeLimitEnabled: boolean,
	timeLimitSeconds: number?, -- Only present when timeLimitEnabled is true
	maxPlayers: number,        -- 1 for solo, 2–5 for cooperative, any for competitive
}

return GameTypes
