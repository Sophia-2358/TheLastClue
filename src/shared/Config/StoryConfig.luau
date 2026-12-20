-- StoryConfig
-- Contains all narration text, timing, and scene data for cinematics.
-- Edit this file to change the story without touching the cinematic logic.

local StoryConfig = {}

-- ============================================================
-- Main Introduction Cinematic
-- Plays on first visit. Can be replayed from Settings.
-- Total duration: ~80 seconds
-- Tone: Sherlock Holmes — deductive, Victorian, mysterious
-- ============================================================

StoryConfig.MainIntro = {
	scenes = {

		-- Scene 1 — A world of secrets
		{
			id = "scene_01",
			startTime = 0,
			duration = 14,
			lines = {
				{
					text = "In this world, appearances are deceiving.",
					delay = 1,
					typeSpeed = 0.05,
				},
				{
					text = "Behind every welcoming smile lies a hidden intention.",
					delay = 4,
					typeSpeed = 0.04,
				},
				{
					text = "Behind every closed door, a secret waiting to be uncovered.",
					delay = 8,
					typeSpeed = 0.04,
				},
			},
			cameraPosition = Vector3.new(0, 8, 60),
			cameraLookAt = Vector3.new(0, 8, 0),
			cameraMoveTo = Vector3.new(0, 8, 30),
		},

		-- Scene 2 — The nature of deduction (Sherlock touch)
		{
			id = "scene_02",
			startTime = 14,
			duration = 14,
			lines = {
				{
					text = "A great detective once said...",
					delay = 0.5,
					typeSpeed = 0.06,
				},
				{
					text = "\"When you have eliminated the impossible, whatever remains — however improbable — must be the truth.\"",
					delay = 3.5,
					typeSpeed = 0.03,
				},
				{
					text = "But in this world, nothing is ever that simple.",
					delay = 11,
					typeSpeed = 0.04,
				},
			},
			cameraPosition = Vector3.new(20, 5, 10),
			cameraLookAt = Vector3.new(0, 5, 0),
			cameraMoveTo = Vector3.new(10, 5, 5),
		},

		-- Scene 3 — The evidence
		{
			id = "scene_03",
			startTime = 28,
			duration = 14,
			lines = {
				{
					text = "A letter left unread.",
					delay = 0.5,
					typeSpeed = 0.07,
				},
				{
					text = "A pocket watch stopped at the wrong hour.",
					delay = 3,
					typeSpeed = 0.055,
				},
				{
					text = "A witness who remembers just a little too much.",
					delay = 6,
					typeSpeed = 0.045,
				},
				{
					text = "Every detail tells a story. But not every story tells the truth.",
					delay = 10,
					typeSpeed = 0.04,
				},
			},
			cameraPosition = Vector3.new(-15, 4, -10),
			cameraLookAt = Vector3.new(0, 4, -10),
			cameraMoveTo = Vector3.new(-5, 4, -10),
		},

		-- Scene 4 — The crime (Sherlock touch)
		{
			id = "scene_04",
			startTime = 42,
			duration = 13,
			lines = {
				{
					text = "And when a life is taken...",
					delay = 0.5,
					typeSpeed = 0.06,
				},
				{
					text = "the game, as they say, is afoot.",
					delay = 3.5,
					typeSpeed = 0.055,
				},
				{
					text = "Five suspects. Countless secrets. One truth.",
					delay = 7,
					typeSpeed = 0.055,
				},
				{
					text = "But only one of them knows exactly what happened.",
					delay = 10.5,
					typeSpeed = 0.045,
				},
			},
			cameraPosition = Vector3.new(0, 15, -20),
			cameraLookAt = Vector3.new(0, 5, 0),
			cameraMoveTo = Vector3.new(0, 10, -10),
		},

		-- Scene 5 — The detective's calling (Sherlock touch)
		{
			id = "scene_05",
			startTime = 55,
			duration = 15,
			lines = {
				{
					text = "You are not here to believe what you are told.",
					delay = 0.5,
					typeSpeed = 0.045,
				},
				{
					text = "You are here to observe what others overlook.",
					delay = 4,
					typeSpeed = 0.045,
				},
				{
					text = "To deduce what others cannot imagine.",
					delay = 7.5,
					typeSpeed = 0.05,
				},
				{
					text = "And to see — truly see — what is hiding in plain sight.",
					delay = 11,
					typeSpeed = 0.04,
				},
			},
			cameraPosition = Vector3.new(5, 6, -5),
			cameraLookAt = Vector3.new(0, 6, -15),
			cameraMoveTo = Vector3.new(2, 6, -10),
		},

		-- Scene 6 — Title reveal
		{
			id = "scene_06_title",
			startTime = 70,
			duration = 12,
			lines = {
				{
					text = "Remember, Detective...",
					delay = 0.5,
					typeSpeed = 0.07,
				},
				{
					text = "The truth is never lost.",
					delay = 3.5,
					typeSpeed = 0.07,
				},
				{
					text = "It is simply waiting to be found.",
					delay = 7,
					typeSpeed = 0.055,
				},
			},
			showTitle = true,
			titleDelay = 9,
			cameraPosition = Vector3.new(0, 10, 20),
			cameraLookAt = Vector3.new(0, 8, 0),
			cameraMoveTo = Vector3.new(0, 10, 15),
		},
	},

	totalDuration = 82,
	endMessage = "YOUR INVESTIGATION BEGINS NOW.",
	endSubMessage = "Press any key to continue",
}

-- ============================================================
-- Case-specific intro cinematics
-- ============================================================

StoryConfig.CaseIntros = {

	["case_prototype"] = {
		title = "THE VANISHING AT WESTBRIDGE",
		lines = {
			{
				text = "A prominent figure. Found dead in the city.",
				delay = 0.5,
				typeSpeed = 0.05,
			},
			{
				text = "No witnesses. No obvious motive.",
				delay = 3.5,
				typeSpeed = 0.06,
			},
			{
				text = "Only the evidence remains...",
				delay = 6,
				typeSpeed = 0.055,
			},
			{
				text = "and it is pointing in several directions at once.",
				delay = 9,
				typeSpeed = 0.045,
			},
		},
		duration = 14,
	},

	["case_001"] = {
		title = "CASE 001 — THE MANSION MURDER",
		lines = {
			{
				text = "An invitation to an evening gathering.",
				delay = 0.5,
				typeSpeed = 0.05,
			},
			{
				text = "Five guests, one host, and a night that would end in tragedy.",
				delay = 3.5,
				typeSpeed = 0.04,
			},
			{
				text = "The game is afoot.",
				delay = 8,
				typeSpeed = 0.07,
			},
		},
		duration = 14,
	},

	["case_002"] = {
		title = "CASE 002 — THE MIDNIGHT PASSENGER",
		lines = {
			{
				text = "Somewhere between departure and arrival, a passenger disappeared.",
				delay = 0.5,
				typeSpeed = 0.04,
			},
			{
				text = "But the truth never left the train.",
				delay = 5,
				typeSpeed = 0.055,
			},
		},
		duration = 12,
	},

	["case_003"] = {
		title = "CASE 003 — THE LAST GUEST",
		lines = {
			{
				text = "The hotel was fully booked. Every room had a guest.",
				delay = 0.5,
				typeSpeed = 0.045,
			},
			{
				text = "Yet one room held a secret no one wanted uncovered.",
				delay = 4.5,
				typeSpeed = 0.045,
			},
		},
		duration = 12,
	},
}

-- ============================================================
-- Typewriter settings
-- ============================================================

StoryConfig.Typewriter = {
	defaultSpeed = 0.05,
	pauseAfterComma = 0.15,
	pauseAfterPeriod = 0.4,
	pauseAfterEllipsis = 0.6,
}

-- ============================================================
-- Fade settings
-- ============================================================

StoryConfig.Fade = {
	fadeInDuration = 1.5,
	fadeOutDuration = 1.0,
	sceneTransitionDuration = 0.8,
}

return StoryConfig
