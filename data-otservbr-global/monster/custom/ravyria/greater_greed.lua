local mType = Game.createMonsterType("Greater Greed")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Greater Greed"
monster.description = "a greater greed"
monster.experience = 6250
monster.outfit = {
	lookType = 2000,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 2901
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

monster.health = 5500
monster.maxHealth = 5500
monster.race = "blood"
monster.corpse = 55885
monster.speed = 175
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
	targetDistance = 1,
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
	{ name = "platinum coin", chance = 100000, minCount = 2, maxCount = 11 },
	{ name = "small sapphire", chance = 10769 },
	{ name = "virulent pustule", chance = 8571 },
	{ name = "small diamond", chance = 6813 },
	{ name = "glacial rod", chance = 3297 },
	{ name = "glacier amulet", chance = 2418 },
	{ name = "condensed greed", chance = 1538 },
	{ name = "pact of greed", chance = 879 },
	{ name = "white gem", chance = 659 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -140, maxDamage = -450 },
	{ name = "combat", interval = 2000, chance = 22, type = COMBAT_HOLYDAMAGE, minDamage = -200, maxDamage = -280, range = 5, shootEffect = CONST_ANI_SMALLHOLY, effect = CONST_ME_HOLYDAMAGE, target = true }, -- holy strike
	{ name = "combat", interval = 2000, chance = 14, type = COMBAT_HOLYDAMAGE, minDamage = -300, maxDamage = -500, length = 6, spread = 3, effect = CONST_ME_HOLYAREA, target = false }, -- holy ulus
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_ICEDAMAGE, minDamage = -300, maxDamage = -500, range = 6, radius = 3, shootEffect = CONST_ANI_ICE, effect = CONST_ME_ICEAREA, target = true }, -- ice ball
	{ name = "greater greed holy chain", interval = 2000, chance = 14, minDamage = -260, maxDamage = -280, target = false },
	{ name = "greater greed ice chain", interval = 2000, chance = 12, minDamage = -440, maxDamage = -560, target = false },
}

monster.defenses = {
	defense = 40,
	armor = 40,
	mitigation = 3.45,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -15 },
	{ type = COMBAT_EARTHDAMAGE, percent = 25 },
	{ type = COMBAT_FIREDAMAGE, percent = 25 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -10 },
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
