local mType = Game.createMonsterType("Omega Rampart")
local monster = {}

-- Hunts of 15.40. Health, experience and resistances from TibiaWiki; the attacks are an estimate, and so is the loot.

monster.name = "Omega Rampart"
monster.description = "an omega rampart"
monster.experience = 50500
monster.outfit = {
	lookType = 1990,
	lookHead = 86,
	lookBody = 91,
	lookLegs = 91,
	lookFeet = 91,
	lookAddons = 3,
	lookMount = 0,
}

monster.raceId = 2888
monster.Bestiary = {
	class = "Human",
	race = BESTY_RACE_HUMAN,
	toKill = 5000,
	FirstUnlock = 200,
	SecondUnlock = 2000,
	CharmsPoints = 100,
	Stars = 5,
	Occurrence = 0,
	Locations = "Darkfire Gorge, Red Gullet.",
}

monster.health = 34500
monster.maxHealth = 34500
monster.race = "blood"
monster.corpse = 55759
monster.speed = 202
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.strategiesTarget = {
	nearest = 100,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	rewardBoss = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 90,
	targetDistance = 4,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = true,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.light = {
	level = 0,
	color = 0,
}

monster.voices = {
	interval = 5000,
	chance = 10,
}

monster.loot = {
	{ name = "platinum coin", chance = 100000, minCount = 2, maxCount = 54 },
	{ name = "small ruby", chance = 43370, maxCount = 3 },
	{ name = "magma clump", chance = 38714 },
	{ name = "red crystal fragment", chance = 26208 },
	{ name = "blazing bone", chance = 16098 },
	{ name = "gullet moonstone splinter", chance = 12639 },
	{ name = "wand of inferno", chance = 8381 },
	{ name = "wand of everblazing", chance = 4789 },
	{ id = 12600, chance = 4257 }, -- coal
	{ name = "burnt scroll", chance = 3326 },
	{ name = "magma coat", chance = 2661 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -920 },
	{ name = "combat", interval = 2000, chance = 28, type = COMBAT_FIREDAMAGE, minDamage = -782, maxDamage = -989, range = 6, radius = 3, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREAREA, target = true },
	{ name = "combat", interval = 2000, chance = 24, type = COMBAT_DEATHDAMAGE, minDamage = -828, maxDamage = -1081, range = 6, shootEffect = CONST_ANI_SUDDENDEATH, effect = CONST_ME_MORTAREA, target = true },
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_DEATHDAMAGE, minDamage = -828, maxDamage = -1058, length = 6, spread = 0, effect = CONST_ME_BLACKSMOKE, target = false },
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_FIREDAMAGE, minDamage = -759, maxDamage = -966, radius = 4, effect = CONST_ME_EXPLOSIONAREA, target = false },
}

monster.defenses = {
	defense = 107,
	armor = 107,
	mitigation = 4.78,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 6 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -8 },
	{ type = COMBAT_EARTHDAMAGE, percent = 8 },
	{ type = COMBAT_FIREDAMAGE, percent = 18 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -7 },
	{ type = COMBAT_HOLYDAMAGE, percent = -14 },
	{ type = COMBAT_DEATHDAMAGE, percent = -4 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
