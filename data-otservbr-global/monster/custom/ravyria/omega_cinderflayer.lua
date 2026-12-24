local mType = Game.createMonsterType("Omega Cinderflayer")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Omega Cinderflayer"
monster.description = "an omega cinderflayer"
monster.experience = 45500
monster.outfit = {
	lookType = 1989,
	lookHead = 77,
	lookBody = 77,
	lookLegs = 77,
	lookFeet = 77,
	lookAddons = 3,
	lookMount = 0,
}

monster.raceId = 2887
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

monster.health = 31400
monster.maxHealth = 31400
monster.race = "blood"
monster.corpse = 55770
monster.speed = 178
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
	{ name = "platinum coin", chance = 100000, minCount = 2, maxCount = 56 },
	{ name = "small ruby", chance = 47272, maxCount = 3 },
	{ name = "red crystal fragment", chance = 30103 },
	{ name = "magma clump", chance = 28844 },
	{ name = "blazing bone", chance = 21519 },
	{ id = 3039, chance = 13850 }, -- red gem
	{ name = "broken gullet lenses", chance = 10530 },
	{ name = "flaming arrow", chance = 5151, maxCount = 5 },
	{ name = "power bolt", chance = 4464, maxCount = 5 },
	{ id = 12600, chance = 4235 }, -- coal
	{ name = "onyx arrow", chance = 4006, maxCount = 5 },
	{ name = "magma amulet", chance = 3434 },
	{ name = "magma coat", chance = 2633 },
	{ name = "magma legs", chance = 1488 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -0, maxDamage = -900 },
	{ name = "combat", interval = 2000, chance = 26, type = COMBAT_PHYSICALDAMAGE, minDamage = -770, maxDamage = -920, range = 6, shootEffect = CONST_ANI_ONYXARROW, effect = CONST_ME_DRAWBLOOD, target = true }, -- physical arrow
	{ name = "combat", interval = 2000, chance = 6, type = COMBAT_PHYSICALDAMAGE, minDamage = -3000, maxDamage = -3200, range = 6, radius = 1, shootEffect = CONST_ANI_EXPLOSION, effect = CONST_ME_EXPLOSIONAREA, target = true }, -- explosive surprise
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_EARTHDAMAGE, minDamage = -1400, maxDamage = -1750, range = 6, radius = 3, shootEffect = CONST_ANI_POISONARROW, effect = CONST_ME_GREEN_RINGS, target = true }, -- poison arrow ball
	{ name = "combat", interval = 2000, chance = 22, type = COMBAT_FIREDAMAGE, minDamage = -750, maxDamage = -850, range = 6, shootEffect = CONST_ANI_FLAMMINGARROW, effect = CONST_ME_FIREATTACK, target = true }, -- fire strike
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_PHYSICALDAMAGE, minDamage = -900, maxDamage = -1100, range = 6, radius = 3, shootEffect = CONST_ANI_ONYXARROW, effect = CONST_ME_DRAWBLOOD, target = true }, -- blood ball, estimate
}

monster.defenses = {
	defense = 115,
	armor = 115,
	mitigation = 4.49,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 6 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -9 },
	{ type = COMBAT_EARTHDAMAGE, percent = 4 },
	{ type = COMBAT_FIREDAMAGE, percent = 8 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = -8 },
	{ type = COMBAT_DEATHDAMAGE, percent = -10 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
