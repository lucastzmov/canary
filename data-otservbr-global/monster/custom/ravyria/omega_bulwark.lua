local mType = Game.createMonsterType("Omega Bulwark")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Omega Bulwark"
monster.description = "an omega bulwark"
monster.experience = 8600
monster.outfit = {
	lookType = 1988,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 2,
	lookMount = 0,
}

monster.raceId = 2883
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

monster.health = 11400
monster.maxHealth = 11400
monster.race = "blood"
monster.corpse = 55414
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
	{ name = "platinum coin", chance = 100000, maxCount = 17 },
	{ name = "small ruby", chance = 13235, maxCount = 3 },
	{ name = "magma clump", chance = 13010 },
	{ name = "red crystal fragment", chance = 10184 },
	{ name = "piece of red gullet metal", chance = 6550 },
	{ name = "blazing bone", chance = 5428 },
	{ id = 8896, chance = 3096 }, -- slightly rusted armor
	{ name = "fire sword", chance = 2737 },
	{ name = "fire axe", chance = 2467 },
	{ name = "black shield", chance = 1436 },
	{ id = 12600, chance = 1122 }, -- coal
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -180, maxDamage = -540 },
	{ name = "combat", interval = 2000, chance = 12, type = COMBAT_PHYSICALDAMAGE, minDamage = -800, maxDamage = -1000, range = 2, effect = CONST_ME_HITAREA, target = true }, -- bone strike
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_PHYSICALDAMAGE, minDamage = -270, maxDamage = -300, radius = 2, effect = CONST_ME_GROUNDSHAKER, target = false }, -- physical cross
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_EARTHDAMAGE, minDamage = -530, maxDamage = -570, radius = 4, effect = CONST_ME_STONES, target = false }, -- stone shower
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = -510, maxDamage = -700, range = 5, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREATTACK, target = true }, -- fire strike
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_FIREDAMAGE, minDamage = -570, maxDamage = -650, length = 6, spread = 0, effect = CONST_ME_FIREAREA, target = false }, -- fire beam
}

monster.defenses = {
	defense = 108,
	armor = 108,
	mitigation = 3.73,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -4 },
	{ type = COMBAT_EARTHDAMAGE, percent = 4 },
	{ type = COMBAT_FIREDAMAGE, percent = 8 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -6 },
	{ type = COMBAT_HOLYDAMAGE, percent = -6 },
	{ type = COMBAT_DEATHDAMAGE, percent = -12 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
