-- GameConfig
-- Defines all constants and settings for The Last Clue.
-- Change values here to adjust game balance without touching game logic.
-- Never hardcode these values directly in other modules.

local GameConfig = {}

-- Case generation limits
GameConfig.MIN_SUSPECTS = 3
GameConfig.MAX_SUSPECTS = 6
GameConfig.MIN_WEAPONS = 2
GameConfig.MAX_WEAPONS = 4
GameConfig.MIN_LOCATIONS = 2
GameConfig.MAX_LOCATIONS = 4

-- The number of suspects, weapons, and locations used in the first prototype
-- These will be replaced by dynamic values in later phases
GameConfig.PROTOTYPE_SUSPECT_COUNT = 4
GameConfig.PROTOTYPE_WEAPON_COUNT = 3
GameConfig.PROTOTYPE_LOCATION_COUNT = 4

-- Clue generation
-- Minimum number of clues a case must have to be considered valid
GameConfig.MIN_CLUES = 3
GameConfig.MAX_CLUES = 15

-- Time limit settings
GameConfig.DEFAULT_TIME_LIMIT_SECONDS = 300  -- 5 minutes
GameConfig.MIN_TIME_LIMIT_SECONDS = 60       -- 1 minute
GameConfig.MAX_TIME_LIMIT_SECONDS = 600      -- 10 minutes

-- Multiplayer settings
GameConfig.MIN_PLAYERS_COOPERATIVE = 2
GameConfig.MAX_PLAYERS_COOPERATIVE = 5

-- Accusation settings
-- How many wrong accusations a player can submit before the case ends
GameConfig.MAX_WRONG_ACCUSATIONS = 3

-- Companion settings
-- Maximum number of NPC companions a player can have
GameConfig.MAX_COMPANIONS = 3

-- Scoring
GameConfig.SCORE_CORRECT_ACCUSATION = 100
GameConfig.SCORE_TIME_BONUS_PER_SECOND = 1  -- Bonus points for time remaining
GameConfig.SCORE_HINT_PENALTY = 10          -- Points deducted per hint used
GameConfig.SCORE_WRONG_ACCUSATION_PENALTY = 25

-- Rojo server port (for reference only — do not change here, change in default.project.json)
GameConfig.ROJO_PORT = 34872

return GameConfig
