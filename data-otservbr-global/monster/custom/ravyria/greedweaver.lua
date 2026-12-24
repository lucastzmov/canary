local mType = Game.createMonsterType("Greedweaver")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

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
	{ name = "melee", interval = 2000, chance = 100, minDamage = -330, maxDamage = -360 },
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_PHYSICALDAMAGE, minDamage = -330, maxDamage = -360, radius = 2, effect = CONST_ME_STONES, target = false }, -- mini stone shower
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_HOLYDAMAGE, minDamage = -360, maxDamage = -460, range = 6, radius = 2, effect = CONST_ME_HOLYAREA, target = true }, -- holy cross
	{ name = "combat", interval = 2000, chance = 24, type = COMBAT_ICEDAMAGE, minDamage = -160, maxDamage = -420, range = 7, radius = 3, shootEffect = CONST_ANI_ICE, effect = CONST_ME_ICEAREA, target = true }, -- ice ball
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_ICEDAMAGE, minDamage = -290, maxDamage = -430, length = 4, spread = 3, effect = CONST_ME_ICEATTACK, target = false }, -- mini wave
}

monster.defenses = {
	defense = 50,
	armor = 50,
	mitigation = 3.45,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 15 },
	{ type = COMBAT_FIREDAMAGE, percent = 15 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -15 },
	{ type = COMBAT_HOLYDAMAGE, percent = 15 },
	{ type = COMBAT_DEATHDAMAGE, percent = -10 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
