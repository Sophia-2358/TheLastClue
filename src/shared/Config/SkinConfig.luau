-- SkinConfig
-- Central data for all character skins in The Last Clue.
-- Edit this file to add, remove, or update skins.
-- Never hardcode skin data outside of this file.

local SkinConfig = {}

-- ============================================================
-- Rarity definitions
-- ============================================================

export type Rarity = "Free" | "Uncommon" | "Rare" | "Epic"

SkinConfig.RarityColors = {
	Free     = Color3.fromRGB(160, 160, 160),
	Uncommon = Color3.fromRGB(80, 160, 255),
	Rare     = Color3.fromRGB(160, 80, 255),
	Epic     = Color3.fromRGB(255, 160, 30),
}

-- ============================================================
-- Skin type definition
-- ============================================================

export type Skin = {
	id: string,
	name: string,
	description: string,
	personality: string,
	gender: "Male" | "Female",
	rarity: Rarity,
	price: number,
	gamePassId: number,
	bodyColors: {
		head: Color3,
		torso: Color3,
		leftArm: Color3,
		rightArm: Color3,
		leftLeg: Color3,
		rightLeg: Color3,
	},
	shirtAssetId: number,
	pantsAssetId: number,
	accessoryIds: { number },
	previewLabel: string,
}

-- ============================================================
-- Skin collection
-- ============================================================

SkinConfig.Skins: { [string]: Skin } = {

	["rookie"] = {
		id = "rookie",
		name = "The Rookie Detective",
		description = "Every great detective starts somewhere. Simple, practical, and ready for the work ahead.",
		personality = "Determined and observant. Still learning the trade.",
		gender = "Male",
		rarity = "Free",
		price = 0,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(255, 220, 177),
			torso     = Color3.fromRGB(90, 70, 50),
			leftArm   = Color3.fromRGB(90, 70, 50),
			rightArm  = Color3.fromRGB(90, 70, 50),
			leftLeg   = Color3.fromRGB(40, 35, 30),
			rightLeg  = Color3.fromRGB(40, 35, 30),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "FREE — Available to all detectives",
	},

	["vander_holmes"] = {
		id = "vander_holmes",
		name = "Vander Holmes",
		description = "Dark charcoal Victorian overcoat. Black waistcoat, white dress shirt, and a deep burgundy cravat. A pocket watch rests in his breast pocket.",
		personality = "Calm, analytical, and experienced. Known for his patience and his attention to details others overlook.",
		gender = "Male",
		rarity = "Uncommon",
		price = 250,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(220, 185, 150),
			torso     = Color3.fromRGB(35, 32, 35),
			leftArm   = Color3.fromRGB(35, 32, 35),
			rightArm  = Color3.fromRGB(35, 32, 35),
			leftLeg   = Color3.fromRGB(20, 18, 20),
			rightLeg  = Color3.fromRGB(20, 18, 20),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "250 Robux — Uncommon",
	},

	["violet_holmes"] = {
		id = "violet_holmes",
		name = "Violet Holmes",
		description = "Deep burgundy fitted Victorian coat over an ivory high-neck blouse. Dark skirt with lace details, a small detective hat, and a leather satchel.",
		personality = "Independent, sharp, and confident. She notices what others pretend not to see.",
		gender = "Female",
		rarity = "Uncommon",
		price = 250,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(220, 185, 155),
			torso     = Color3.fromRGB(90, 25, 35),
			leftArm   = Color3.fromRGB(90, 25, 35),
			rightArm  = Color3.fromRGB(90, 25, 35),
			leftLeg   = Color3.fromRGB(30, 22, 25),
			rightLeg  = Color3.fromRGB(30, 22, 25),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "250 Robux — Uncommon",
	},

	["edmund_blackwood"] = {
		id = "edmund_blackwood",
		name = "Edmund Blackwood",
		description = "Forest-green tweed overcoat with a matching deerstalker cap. Brown leather satchel, brass magnifying glass, and dark leather boots.",
		personality = "Traditional and methodical. He trusts physical evidence above all else.",
		gender = "Male",
		rarity = "Rare",
		price = 350,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(210, 175, 140),
			torso     = Color3.fromRGB(55, 85, 50),
			leftArm   = Color3.fromRGB(55, 85, 50),
			rightArm  = Color3.fromRGB(55, 85, 50),
			leftLeg   = Color3.fromRGB(45, 40, 30),
			rightLeg  = Color3.fromRGB(45, 40, 30),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "350 Robux — Rare",
	},

	["eleanor_whitmore"] = {
		id = "eleanor_whitmore",
		name = "Eleanor Whitmore",
		description = "Navy-blue tailored Victorian coat with silver embroidered details. A feathered hat, silver brooch, dark gloves, and an elegant hairstyle.",
		personality = "Sophisticated and perceptive. She reads people as easily as she reads evidence.",
		gender = "Female",
		rarity = "Rare",
		price = 350,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(215, 180, 150),
			torso     = Color3.fromRGB(25, 45, 90),
			leftArm   = Color3.fromRGB(25, 45, 90),
			rightArm  = Color3.fromRGB(25, 45, 90),
			leftLeg   = Color3.fromRGB(20, 20, 35),
			rightLeg  = Color3.fromRGB(20, 20, 35),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "350 Robux — Rare",
	},

	["sebastian_crowe"] = {
		id = "sebastian_crowe",
		name = "Lord Sebastian Crowe",
		description = "Black aristocratic long coat with intricate silver embroidery and dark crimson inner lining. An ornate walking cane and polished leather shoes.",
		personality = "Wealthy, calculated, and intimidating. His aristocratic background opens doors — and closes others.",
		gender = "Male",
		rarity = "Epic",
		price = 500,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(200, 165, 135),
			torso     = Color3.fromRGB(15, 12, 15),
			leftArm   = Color3.fromRGB(15, 12, 15),
			rightArm  = Color3.fromRGB(15, 12, 15),
			leftLeg   = Color3.fromRGB(12, 10, 12),
			rightLeg  = Color3.fromRGB(12, 10, 12),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "500 Robux — Epic",
	},

	["arabella_nightingale"] = {
		id = "arabella_nightingale",
		name = "Arabella Nightingale",
		description = "Ivory-white Victorian coat with black lace details. An antique pearl brooch, elegant gloves, and a refined hairstyle that conceals more than it reveals.",
		personality = "Graceful and mysterious. She moves through society with effortless precision.",
		gender = "Female",
		rarity = "Epic",
		price = 500,
		gamePassId = 0,
		bodyColors = {
			head      = Color3.fromRGB(230, 200, 170),
			torso     = Color3.fromRGB(230, 225, 215),
			leftArm   = Color3.fromRGB(230, 225, 215),
			rightArm  = Color3.fromRGB(230, 225, 215),
			leftLeg   = Color3.fromRGB(20, 18, 20),
			rightLeg  = Color3.fromRGB(20, 18, 20),
		},
		shirtAssetId  = 0,
		pantsAssetId  = 0,
		accessoryIds  = {},
		previewLabel  = "500 Robux — Epic",
	},
}

SkinConfig.DisplayOrder = {
	"rookie",
	"vander_holmes",
	"violet_holmes",
	"edmund_blackwood",
	"eleanor_whitmore",
	"sebastian_crowe",
	"arabella_nightingale",
}

function SkinConfig.getSkin(skinId: string): Skin?
	return SkinConfig.Skins[skinId]
end

function SkinConfig.isFree(skinId: string): boolean
	local skin = SkinConfig.Skins[skinId]
	if not skin then return false end
	return skin.price == 0
end

function SkinConfig.getRarityColor(rarity: Rarity): Color3
	return SkinConfig.RarityColors[rarity] or Color3.fromRGB(160, 160, 160)
end

return SkinConfig
