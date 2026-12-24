local mType = Game.createMonsterType("Greedweaver")
local monster = {}

-- Hunts of 15.40. Health, experience and resistances from TibiaWiki; attacks from TibiaWiki.

monster.name = "Greedweaver"
monster.description = "a greedweaver"
monster.experience = 4500
monster.outfit = {
	lookType = 1999,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 2900
monster.Bestiary = {
	class = "Elemental",
	race = BESTY_RACE_ELEMENTAL,
	toKill = 2500,
	FirstUnlock = 100,
	SecondUnlock = 1000,
	CharmsPoints = 50,
	Stars = 4,
	Occurrence = 0,
	Locations = "Greed Dimension.",
}

monster.health = 4500
monster.maxHealth = 4500
monster.race = "blood"
monster.corpse = 55886
monster.speed = 185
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
	{ text = "TAP-TAP-TAP", yell = false },
	{ text = "WHAT I CATCH, I KEEP", yell = false },
	{ text = "NOTHING ESCAPES MY GRASP!", yell = false },
	{ text = "MORE TREASURE FOR MY WEB!", yell = false },
}

monster.loot = {
	{ name = "platinum coin", chance = 100000, minCount = 5, maxCount = 10 },
	{ name = "small emerald", chance = 14253 },
	{ name = "small topaz", chance = 7648 },
	{ name = "greed gland", chance = 5098 },
	{ name = "almost a treasure", chance = 4519 },
	{ name = "blue gem", chance = 1275 },
	{ id = 3052, chance = 695 }, -- life ring
	{ name = "ornate crossbow", chance = 463 },
	{ name = "leviathan's amulet", chance = 232 },
	{ name = "spider silk", chance = 116 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, type = COMBAT_ICEDAMAGE, minDamage = 0, maxDamage = -500 },
	{ name = "combat", interval = 2000, chance = 40, type = COMBAT_ICEDAMAGE, minDamage = -200, maxDamage = -210, range = 7, shootEffect = CONST_ANI_SNOWBALL, effect = CONST_ME_ICEATTACK, target = true },
	{ name = "combat", interval = 2000, chance = 30, type = COMBAT_ICEDAMAGE, minDamage = -220, maxDamage = -240, range = 7, radius = 3, shootEffect = CONST_ANI_ICE, effect = CONST_ME_ICEAREA, target = true },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_HOLYDAMAGE, minDamage = -350, maxDamage = -550, radius = 2, effect = CONST_ME_HOLYAREA, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_PHYSICALDAMAGE, minDamage = -390, maxDamage = -410, length = 5, spread = 3, effect = CONST_ME_SMOKE, target = false },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_PHYSICALDAMAGE, minDamage = -390, maxDamage = -410, radius = 3, effect = CONST_ME_STONES, target = false },
}

monster.defenses = {
	defense = 50,
	armor = 50,
	mitigation = 3.45,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 25 },
	{ type = COMBAT_FIREDAMAGE, percent = 25 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -15 },
	{ type = COMBAT_HOLYDAMAGE, percent = 35 },
	{ type = COMBAT_DEATHDAMAGE, percent = -10 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
