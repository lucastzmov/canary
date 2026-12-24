local mType = Game.createMonsterType("Greedcarrier Rat")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Greedcarrier Rat"
monster.description = "a greedcarrier rat"
monster.experience = 3300
monster.outfit = {
	lookType = 1994,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 2897
monster.Bestiary = {
	class = "Mammal",
	race = BESTY_RACE_MAMMAL,
	toKill = 2500,
	FirstUnlock = 100,
	SecondUnlock = 1000,
	CharmsPoints = 50,
	Stars = 4,
	Occurrence = 0,
	Locations = "Rattica Outskirts, Rattica Underbelly, Rattica Warrens.",
}

monster.health = 3300
monster.maxHealth = 3300
monster.race = "blood"
monster.corpse = 55889
monster.speed = 130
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
	{ text = "Mine! No, mine!", yell = false },
	{ text = "<Squeak!> <Squeak!>", yell = false },
	{ text = "<Grrrrrk!>", yell = false },
}

monster.loot = {
	{ name = "platinum coin", chance = 100000, minCount = 4, maxCount = 7 },
	{ name = "rat teeth", chance = 6194 },
	{ name = "rat ears", chance = 4054 },
	{ name = "small amethyst", chance = 2027, minCount = 2, maxCount = 4 },
	{ name = "gold ingot", chance = 901 },
	{ name = "rat tail", chance = 901 },
	{ name = "warrior's shield", chance = 450 },
	{ name = "warrior helmet", chance = 225 },
	{ name = "warrior's axe", chance = 113 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -100, maxDamage = -260 },
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_PHYSICALDAMAGE, minDamage = -420, maxDamage = -560, length = 1, spread = 3, effect = CONST_ME_BITE, target = false }, -- front sweep bite
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_DEATHDAMAGE, minDamage = -290, maxDamage = -320, range = 6, radius = 2, shootEffect = CONST_ANI_SUDDENDEATH, effect = CONST_ME_MORTAREA, target = true }, -- death cross
	{ name = "combat", interval = 2000, chance = 24, type = COMBAT_ENERGYDAMAGE, minDamage = -225, maxDamage = -270, range = 6, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYHIT, target = true }, -- energy strike
}

monster.defenses = {
	defense = 35,
	armor = 35,
	mitigation = 1.56,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -10 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = -10 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 25 },
	{ type = COMBAT_HOLYDAMAGE, percent = 25 },
	{ type = COMBAT_DEATHDAMAGE, percent = 25 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
