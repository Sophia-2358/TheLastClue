-- LobbyBuilder
-- Builds the lobby environment programmatically when the server starts.
-- Victorian detective headquarters aesthetic.
-- All measurements are in Roblox studs.

-- ============================================================
-- Helper functions
-- ============================================================

local function makePart(name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material, anchored: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material
	part.Anchored = anchored
	part.Reflectance = 0.05
	part.CastShadow = true
	part.Parent = workspace
	return part
end

local function makeCylinder(name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material): Part
	local part = makePart(name, size, position, color, material, true)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local function makePointLight(parent: BasePart, brightness: number, range: number, color: Color3)
	local light = Instance.new("PointLight")
	light.Brightness = brightness
	light.Range = range
	light.Color = color
	light.Shadows = true
	light.Parent = parent
end

local function makeSpotLight(parent: BasePart, brightness: number, range: number, angle: number, color: Color3, face: Enum.NormalId)
	local light = Instance.new("SpotLight")
	light.Brightness = brightness
	light.Range = range
	light.Angle = angle
	light.Color = color
	light.Face = face
	light.Shadows = true
	light.Parent = parent
end

local function makeSurfaceLabel(part: BasePart, text: string, textColor: Color3, bgColor: Color3, bgTransparency: number)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 50
	surfaceGui.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundColor3 = bgColor
	label.BackgroundTransparency = bgTransparency
	label.TextColor3 = textColor
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.Parent = surfaceGui
end

local function makeProximityPrompt(parent: BasePart, actionText: string, objectText: string)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.Parent = parent
	return prompt
end

-- ============================================================
-- Color palette — Victorian detective
-- ============================================================

local DARK_WOOD     = Color3.fromRGB(45, 28, 15)
local MARBLE_WHITE  = Color3.fromRGB(210, 205, 195)
local MARBLE_BLACK  = Color3.fromRGB(30, 28, 32)
local GOLD          = Color3.fromRGB(180, 140, 50)
local GOLD_BRIGHT   = Color3.fromRGB(220, 175, 70)
local WARM_LIGHT    = Color3.fromRGB(255, 200, 130)
local DEEP_RED      = Color3.fromRGB(90, 15, 15)
local CARPET_RED    = Color3.fromRGB(120, 20, 20)
local DARK_BLUE     = Color3.fromRGB(15, 25, 60)
local STONE_GRAY    = Color3.fromRGB(80, 78, 75)

-- ============================================================
-- Lobby dimensions
-- ============================================================

local LOBBY_W  = 120
local LOBBY_L  = 100
local LOBBY_H  = 32
local FLOOR_Y  = 0
local WALL_T   = 2

-- ============================================================
-- Remove default baseplate
-- ============================================================

local baseplate = workspace:FindFirstChild("Baseplate")
if baseplate then baseplate:Destroy() end

-- ============================================================
-- Floor — true checkered marble
-- Even tiles = white marble, Odd tiles = black marble
-- ============================================================

local TILE = 10
local tileIndex = 0

for col = 0, (LOBBY_W / TILE) - 1 do
	for row = 0, (LOBBY_L / TILE) - 1 do
		local isWhite = (col + row) % 2 == 0
		local color = if isWhite then MARBLE_WHITE else MARBLE_BLACK
		local x = -LOBBY_W / 2 + TILE * col + TILE / 2
		local z = -LOBBY_L / 2 + TILE * row + TILE / 2
		tileIndex += 1

		local tile = makePart("Tile_" .. tileIndex,
			Vector3.new(TILE, 0.8, TILE),
			Vector3.new(x, FLOOR_Y - 0.4, z),
			color, Enum.Material.Marble, true)
		tile.Reflectance = if isWhite then 0.08 else 0.04
	end
end

-- ============================================================
-- Red carpet on staircase
-- ============================================================

local STAIR_COUNT  = 10
local STAIR_W      = 32
local STAIR_H      = 1.4
local STAIR_D      = 2.4
local STAIR_Z      = -18

for i = 1, STAIR_COUNT do
	-- White marble stair
	makePart("Stair_" .. i,
		Vector3.new(STAIR_W, STAIR_H, STAIR_D),
		Vector3.new(0, FLOOR_Y + (i * STAIR_H) - STAIR_H / 2, STAIR_Z - (i * STAIR_D) + STAIR_D / 2),
		MARBLE_WHITE, Enum.Material.Marble, true)

	-- Red carpet strip on each stair
	makePart("Carpet_" .. i,
		Vector3.new(STAIR_W * 0.5, 0.15, STAIR_D * 0.8),
		Vector3.new(0, FLOOR_Y + (i * STAIR_H) + 0.1, STAIR_Z - (i * STAIR_D) + STAIR_D / 2),
		CARPET_RED, Enum.Material.Fabric, true)
end

-- Upper landing
local landingY = FLOOR_Y + (STAIR_COUNT * STAIR_H)
local landingZ = STAIR_Z - (STAIR_COUNT * STAIR_D) - 12

makePart("UpperLanding",
	Vector3.new(STAIR_W, 0.8, 24),
	Vector3.new(0, landingY - 0.4, landingZ),
	MARBLE_WHITE, Enum.Material.Marble, true)

-- Red carpet on upper landing
makePart("LandingCarpet",
	Vector3.new(STAIR_W * 0.5, 0.15, 22),
	Vector3.new(0, landingY + 0.1, landingZ),
	CARPET_RED, Enum.Material.Fabric, true)

-- ============================================================
-- Stair railings — dark wood posts with gold rail
-- ============================================================

for i = 1, STAIR_COUNT do
	local railY = FLOOR_Y + (i * STAIR_H) + 1.5
	local railZ = STAIR_Z - (i * STAIR_D)

	-- Left post
	makePart("RailPostL_" .. i, Vector3.new(0.4, 3, 0.4),
		Vector3.new(-STAIR_W / 2 + 0.5, railY, railZ),
		DARK_WOOD, Enum.Material.Wood, true)

	-- Right post
	makePart("RailPostR_" .. i, Vector3.new(0.4, 3, 0.4),
		Vector3.new(STAIR_W / 2 - 0.5, railY, railZ),
		DARK_WOOD, Enum.Material.Wood, true)
end

-- Gold handrails (horizontal)
makePart("HandrailLeft",
	Vector3.new(0.3, 0.3, STAIR_COUNT * STAIR_D + 2),
	Vector3.new(-STAIR_W / 2 + 0.5, FLOOR_Y + (STAIR_COUNT * STAIR_H) + 3, STAIR_Z - (STAIR_COUNT * STAIR_D) / 2),
	GOLD, Enum.Material.Metal, true)

makePart("HandrailRight",
	Vector3.new(0.3, 0.3, STAIR_COUNT * STAIR_D + 2),
	Vector3.new(STAIR_W / 2 - 0.5, FLOOR_Y + (STAIR_COUNT * STAIR_H) + 3, STAIR_Z - (STAIR_COUNT * STAIR_D) / 2),
	GOLD, Enum.Material.Metal, true)

-- ============================================================
-- Walls
-- ============================================================

-- Back wall
makePart("WallBack", Vector3.new(LOBBY_W, LOBBY_H, WALL_T),
	Vector3.new(0, LOBBY_H / 2, -LOBBY_L / 2),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- Left wall
makePart("WallLeft", Vector3.new(WALL_T, LOBBY_H, LOBBY_L),
	Vector3.new(-LOBBY_W / 2, LOBBY_H / 2, 0),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- Right wall
makePart("WallRight", Vector3.new(WALL_T, LOBBY_H, LOBBY_L),
	Vector3.new(LOBBY_W / 2, LOBBY_H / 2, 0),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- Front wall left
makePart("WallFrontL", Vector3.new(LOBBY_W / 2 - 14, LOBBY_H, WALL_T),
	Vector3.new(-LOBBY_W / 4 - 7, LOBBY_H / 2, LOBBY_L / 2),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- Front wall right
makePart("WallFrontR", Vector3.new(LOBBY_W / 2 - 14, LOBBY_H, WALL_T),
	Vector3.new(LOBBY_W / 4 + 7, LOBBY_H / 2, LOBBY_L / 2),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- Front wall top
makePart("WallFrontTop", Vector3.new(28, 10, WALL_T),
	Vector3.new(0, LOBBY_H - 5, LOBBY_L / 2),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- Ceiling
makePart("Ceiling", Vector3.new(LOBBY_W, WALL_T, LOBBY_L),
	Vector3.new(0, LOBBY_H, 0),
	DARK_WOOD, Enum.Material.WoodPlanks, true)

-- ============================================================
-- Columns — marble with gold base and cap
-- ============================================================

local COL_POSITIONS = {
	Vector3.new(-38, 0, -15), Vector3.new(38, 0, -15),
	Vector3.new(-38, 0,  15), Vector3.new(38, 0,  15),
	Vector3.new(-38, 0,  38), Vector3.new(38, 0,  38),
}

for i, pos in ipairs(COL_POSITIONS) do
	-- Shaft
	makePart("Column_" .. i, Vector3.new(3.5, LOBBY_H - 2, 3.5),
		Vector3.new(pos.X, LOBBY_H / 2, pos.Z),
		MARBLE_WHITE, Enum.Material.Marble, true)

	-- Base
	makePart("ColBase_" .. i, Vector3.new(5, 1.5, 5),
		Vector3.new(pos.X, 0.75, pos.Z),
		GOLD, Enum.Material.Metal, true)

	-- Cap
	makePart("ColCap_" .. i, Vector3.new(5, 1.5, 5),
		Vector3.new(pos.X, LOBBY_H - 1, pos.Z),
		GOLD, Enum.Material.Metal, true)
end

-- ============================================================
-- Chandeliers — large, detailed, with warm light
-- ============================================================

local CHANDELIER_DATA = {
	{ pos = Vector3.new(0, LOBBY_H - 1, 5),   size = 10, brightness = 4, range = 65 },
	{ pos = Vector3.new(-28, LOBBY_H - 1, -10), size = 7,  brightness = 3, range = 50 },
	{ pos = Vector3.new(28, LOBBY_H - 1, -10),  size = 7,  brightness = 3, range = 50 },
}

for i, data in ipairs(CHANDELIER_DATA) do
	-- Chain from ceiling
	makePart("ChanChain_" .. i, Vector3.new(0.5, 4, 0.5),
		Vector3.new(data.pos.X, data.pos.Y + 1, data.pos.Z),
		GOLD, Enum.Material.Metal, true)

	-- Main ring
	local ring = makeCylinder("ChanRing_" .. i,
		Vector3.new(data.size, 1.2, data.size),
		Vector3.new(data.pos.X, data.pos.Y - 1, data.pos.Z),
		GOLD_BRIGHT, Enum.Material.Metal)

	-- Inner ring
	makeCylinder("ChanInner_" .. i,
		Vector3.new(data.size * 0.5, 1, data.size * 0.5),
		Vector3.new(data.pos.X, data.pos.Y - 1.5, data.pos.Z),
		GOLD, Enum.Material.Metal)

	-- Light source (hidden inside)
	local lightPart = makePart("ChanLight_" .. i,
		Vector3.new(1, 1, 1),
		Vector3.new(data.pos.X, data.pos.Y - 2, data.pos.Z),
		Color3.fromRGB(255, 240, 200), Enum.Material.Neon, true)
	lightPart.Transparency = 0.5
	makePointLight(lightPart, data.brightness, data.range, WARM_LIGHT)

	-- Candle arms (4 directions)
	local armOffsets = { Vector3.new(data.size * 0.4, 0, 0), Vector3.new(-data.size * 0.4, 0, 0),
		Vector3.new(0, 0, data.size * 0.4), Vector3.new(0, 0, -data.size * 0.4) }
	for j, offset in ipairs(armOffsets) do
		makePart("ChanArm_" .. i .. "_" .. j,
			Vector3.new(0.4, 0.4, data.size * 0.4),
			Vector3.new(data.pos.X + offset.X * 0.5, data.pos.Y - 1.2, data.pos.Z + offset.Z * 0.5),
			GOLD, Enum.Material.Metal, true)

		local candle = makePart("ChanCandle_" .. i .. "_" .. j,
			Vector3.new(0.6, 1.2, 0.6),
			Vector3.new(data.pos.X + offset.X, data.pos.Y - 1, data.pos.Z + offset.Z),
			Color3.fromRGB(240, 230, 210), Enum.Material.SmoothPlastic, true)
	end
end

-- ============================================================
-- Wall sconces (torches)
-- ============================================================

local SCONCE_POSITIONS = {
	Vector3.new(-LOBBY_W / 2 + 1.5, 12, -35),
	Vector3.new(-LOBBY_W / 2 + 1.5, 12,  0),
	Vector3.new(-LOBBY_W / 2 + 1.5, 12,  30),
	Vector3.new( LOBBY_W / 2 - 1.5, 12, -35),
	Vector3.new( LOBBY_W / 2 - 1.5, 12,  0),
	Vector3.new( LOBBY_W / 2 - 1.5, 12,  30),
}

for i, pos in ipairs(SCONCE_POSITIONS) do
	-- Bracket
	makePart("SconceBracket_" .. i, Vector3.new(1.5, 1, 2),
		pos, GOLD, Enum.Material.Metal, true)

	-- Flame glow
	local flame = makePart("SconceFlame_" .. i, Vector3.new(0.8, 1.2, 0.8),
		Vector3.new(pos.X, pos.Y + 1, pos.Z),
		Color3.fromRGB(255, 180, 60), Enum.Material.Neon, true)
	flame.Transparency = 0.3
	makePointLight(flame, 1.5, 22, WARM_LIGHT)
end

-- ============================================================
-- Victorian props
-- ============================================================

-- Evidence board (back left wall)
local evidenceBoard = makePart("EvidenceBoard",
	Vector3.new(16, 10, 0.5),
	Vector3.new(-45, 10, -40),
	Color3.fromRGB(80, 55, 30), Enum.Material.Wood, true)
makeSurfaceLabel(evidenceBoard, "EVIDENCE BOARD", Color3.fromRGB(220, 200, 150), Color3.fromRGB(50, 35, 15), 0.1)

-- Bookshelf left
makePart("Bookshelf_L1", Vector3.new(12, 14, 2),
	Vector3.new(-55, 7, -25),
	Color3.fromRGB(55, 32, 15), Enum.Material.Wood, true)

makePart("Bookshelf_L2", Vector3.new(12, 14, 2),
	Vector3.new(-55, 7, -5),
	Color3.fromRGB(55, 32, 15), Enum.Material.Wood, true)

-- Bookshelf right
makePart("Bookshelf_R1", Vector3.new(12, 14, 2),
	Vector3.new(55, 7, -25),
	Color3.fromRGB(55, 32, 15), Enum.Material.Wood, true)

-- Detective desk (center front)
local desk = makePart("DetectiveDesk",
	Vector3.new(14, 2, 7),
	Vector3.new(0, 2, 28),
	Color3.fromRGB(65, 38, 18), Enum.Material.Wood, true)

-- Desk legs
makePart("DeskLegFL", Vector3.new(0.5, 3.5, 0.5), Vector3.new(-6.5, 1.75, 25), Color3.fromRGB(50, 28, 12), Enum.Material.Wood, true)
makePart("DeskLegFR", Vector3.new(0.5, 3.5, 0.5), Vector3.new( 6.5, 1.75, 25), Color3.fromRGB(50, 28, 12), Enum.Material.Wood, true)
makePart("DeskLegBL", Vector3.new(0.5, 3.5, 0.5), Vector3.new(-6.5, 1.75, 31), Color3.fromRGB(50, 28, 12), Enum.Material.Wood, true)
makePart("DeskLegBR", Vector3.new(0.5, 3.5, 0.5), Vector3.new( 6.5, 1.75, 31), Color3.fromRGB(50, 28, 12), Enum.Material.Wood, true)

-- Candle on desk (instead of lamp)
local candleBase = makePart("DeskCandleBase",
	Vector3.new(0.6, 0.6, 0.6),
	Vector3.new(3, 3.6, 27),
	GOLD, Enum.Material.Metal, true)

local candleStick = makePart("DeskCandleStick",
	Vector3.new(0.35, 1.5, 0.35),
	Vector3.new(3, 4.65, 27),
	Color3.fromRGB(240, 230, 210), Enum.Material.SmoothPlastic, true)

local candleFlame = makePart("DeskCandleFlame",
	Vector3.new(0.25, 0.4, 0.25),
	Vector3.new(3, 5.6, 27),
	Color3.fromRGB(255, 180, 60), Enum.Material.Neon, true)
candleFlame.Transparency = 0.2
makePointLight(candleFlame, 1.5, 18, WARM_LIGHT)

-- Painting frames on walls
local PAINTING_POSITIONS = {
	Vector3.new(-55, 15, -38),
	Vector3.new( 55, 15, -38),
	Vector3.new(-55, 15,  10),
	Vector3.new( 55, 15,  10),
}

for i, pos in ipairs(PAINTING_POSITIONS) do
	-- Frame
	local frame = makePart("PaintingFrame_" .. i,
		Vector3.new(8, 10, 0.4),
		pos,
		GOLD, Enum.Material.Metal, true)

	-- Canvas
	makePart("PaintingCanvas_" .. i,
		Vector3.new(7, 9, 0.3),
		Vector3.new(pos.X, pos.Y, pos.Z + 0.2),
		Color3.fromRGB(40, 35, 30), Enum.Material.SmoothPlastic, true)
end

-- ============================================================
-- Interactive signs — PLAY, SHOP, LEADERBOARD
-- ============================================================

-- PLAY — in front of staircase, on the wall
local playSign = makePart("PlayButton",
	Vector3.new(20, 6, 0.8),
	Vector3.new(0, 8, STAIR_Z - 0.5),
	Color3.fromRGB(160, 120, 40), Enum.Material.Metal, true)
playSign.Reflectance = 0.2
makeSurfaceLabel(playSign, "▶  PLAY", Color3.fromRGB(255, 240, 180), Color3.fromRGB(80, 55, 10), 0.1)
makeSpotLight(playSign, 3, 20, 45, WARM_LIGHT, Enum.NormalId.Front)
makeProximityPrompt(playSign, "Enter", "PLAY")

-- Gold border frame for PLAY sign
makePart("PlayBorderTop", Vector3.new(21, 0.5, 0.9),
	Vector3.new(0, 11.3, STAIR_Z - 0.5), GOLD, Enum.Material.Metal, true)
makePart("PlayBorderBot", Vector3.new(21, 0.5, 0.9),
	Vector3.new(0, 4.7, STAIR_Z - 0.5), GOLD, Enum.Material.Metal, true)
makePart("PlayBorderL", Vector3.new(0.5, 7, 0.9),
	Vector3.new(-10.5, 8, STAIR_Z - 0.5), GOLD, Enum.Material.Metal, true)
makePart("PlayBorderR", Vector3.new(0.5, 7, 0.9),
	Vector3.new(10.5, 8, STAIR_Z - 0.5), GOLD, Enum.Material.Metal, true)

-- SHOP — right wall
local shopSign = makePart("ShopButton",
	Vector3.new(14, 6, 0.8),
	Vector3.new(LOBBY_W / 2 - 1.5, 10, 10),
	DEEP_RED, Enum.Material.Metal, true)
shopSign.Reflectance = 0.1
makeSurfaceLabel(shopSign, "SHOP", Color3.fromRGB(255, 220, 180), Color3.fromRGB(70, 10, 10), 0.1)
makeSpotLight(shopSign, 2, 15, 40, Color3.fromRGB(255, 150, 120), Enum.NormalId.Left)
makeProximityPrompt(shopSign, "Browse", "SHOP")

-- LEADERBOARD — left wall
local lbSign = makePart("LeaderboardButton",
	Vector3.new(18, 6, 0.8),
	Vector3.new(-LOBBY_W / 2 + 1.5, 10, 10),
	DARK_BLUE, Enum.Material.Metal, true)
lbSign.Reflectance = 0.1
makeSurfaceLabel(lbSign, "LEADERBOARD", Color3.fromRGB(180, 210, 255), Color3.fromRGB(10, 20, 60), 0.1)
makeSpotLight(lbSign, 2, 15, 40, Color3.fromRGB(120, 160, 255), Enum.NormalId.Right)
makeProximityPrompt(lbSign, "View", "LEADERBOARD")

-- ============================================================
-- Spawn location
-- ============================================================

local spawnLocation = workspace:FindFirstChild("SpawnLocation")
if spawnLocation then
	spawnLocation.Position = Vector3.new(0, 1, 42)
	spawnLocation.Size = Vector3.new(14, 1, 10)
	spawnLocation.Transparency = 1
end

-- ============================================================
-- Lighting — dark Victorian night
-- ============================================================

local lighting = game:GetService("Lighting")
lighting.Ambient           = Color3.fromRGB(30, 22, 18)
lighting.OutdoorAmbient    = Color3.fromRGB(15, 12, 10)
lighting.Brightness        = 0.2
lighting.ClockTime         = 0
lighting.FogEnd            = 250
lighting.FogColor          = Color3.fromRGB(8, 6, 5)
lighting.ShadowSoftness    = 0.5

-- Atmospheric blur
local atmosphere = Instance.new("Atmosphere")
atmosphere.Density    = 0.4
atmosphere.Offset     = 0.1
atmosphere.Color      = Color3.fromRGB(80, 60, 40)
atmosphere.Decay      = Color3.fromRGB(30, 20, 15)
atmosphere.Glare      = 0.1
atmosphere.Haze       = 1.5
atmosphere.Parent     = lighting

print("LobbyBuilder: Victorian detective headquarters built successfully")
