local mType = Game.createMonsterType("Omega Bastion")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Omega Bastion"
monster.description = "an omega bastion"
monster.experience = 8400
monster.outfit = {
	lookType = 1989,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 2,
	lookMount = 0,
}

monster.raceId = 2884
monster.Bestiary = {
	class = "Human",
	race = BESTY_RACE_HUMAN,
	toKill = 2500,
	FirstUnlock = 100,
	SecondUnlock = 1000,
	CharmsPoints = 50,
	Stars = 4,
	Occurrence = 0,
	Locations = "Onyx Massif, Darkfire Gorge.",
}

monster.health = 10600
monster.maxHealth = 10600
monster.race = "blood"
monster.corpse = 55418
monster.speed = 170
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
	{ name = "platinum coin", chance = 64288, maxCount = 28 },
	{ name = "small ruby", chance = 15757, maxCount = 3 },
	{ name = "red crystal fragment", chance = 10034 },
	{ name = "magma clump", chance = 9615 },
	{ name = "blazing bone", chance = 7173 },
	{ id = 3039, chance = 4617 }, -- red gem
	{ name = "broken gullet lenses", chance = 3510 },
	{ name = "flaming arrow", chance = 1717, maxCount = 5 },
	{ name = "power bolt", chance = 1488, maxCount = 5 },
	{ id = 12600, chance = 1412 }, -- coal
	{ name = "onyx arrow", chance = 1335, maxCount = 5 },
	{ name = "magma amulet", chance = 1145 },
	{ name = "magma coat", chance = 878 },
	{ name = "magma legs", chance = 496 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -270, maxDamage = -330 },
	{ name = "combat", interval = 2000, chance = 26, type = COMBAT_PHYSICALDAMAGE, minDamage = -450, maxDamage = -510, range = 6, shootEffect = CONST_ANI_ONYXARROW, effect = CONST_ME_DRAWBLOOD, target = true }, -- physical arrow
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_PHYSICALDAMAGE, minDamage = -490, maxDamage = -540, range = 6, radius = 3, shootEffect = CONST_ANI_ONYXARROW, effect = CONST_ME_DRAWBLOOD, target = true }, -- blood ball
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_EARTHDAMAGE, minDamage = -580, maxDamage = -650, range = 6, radius = 3, shootEffect = CONST_ANI_POISONARROW, effect = CONST_ME_GREEN_RINGS, target = true }, -- poison arrow ball
	{ name = "combat", interval = 2000, chance = 22, type = COMBAT_FIREDAMAGE, minDamage = -420, maxDamage = -640, range = 6, shootEffect = CONST_ANI_FLAMMINGARROW, effect = CONST_ME_FIREATTACK, target = true }, -- fire strike
}

monster.defenses = {
	defense = 106,
	armor = 106,
	mitigation = 3.92,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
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
