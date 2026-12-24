local mType = Game.createMonsterType("Hoarder Rat")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Hoarder Rat"
monster.description = "a hoarder rat"
monster.experience = 4400
monster.outfit = {
	lookType = 1995,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 2898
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

monster.health = 4000
monster.maxHealth = 4000
monster.race = "blood"
monster.corpse = 55888
monster.speed = 115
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
	{ name = "platinum coin", chance = 100000, minCount = 5, maxCount = 9 },
	{ name = "rat teeth", chance = 5507 },
	{ name = "rat ears", chance = 5286 },
	{ name = "catnip", chance = 4405 },
	{ id = 6299, chance = 2423 }, -- death ring
	{ name = "hoarder claw", chance = 2203 },
	{ id = 3049, chance = 1542 }, -- stealth ring
	{ id = 3050, chance = 1322 }, -- power ring
	{ name = "wand of defiance", chance = 881 },
	{ name = "spellbook of warding", chance = 441 },
	{ id = 3053, chance = 441 }, -- time ring
	{ id = 23529, chance = 220 }, -- ring of blue plasma
	{ id = 23531, chance = 220 }, -- ring of green plasma
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -80, maxDamage = -280 },
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_PHYSICALDAMAGE, minDamage = -350, maxDamage = -380, length = 5, spread = 3, effect = CONST_ME_BIG_SCRATCH, target = false }, -- physical wave
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ENERGYDAMAGE, minDamage = -310, maxDamage = -370, range = 5, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYHIT, target = true }, -- energy strike
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_ENERGYDAMAGE, minDamage = -270, maxDamage = -310, range = 5, radius = 2, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_PURPLEENERGY, target = true }, -- energy ball
	{ name = "combat", interval = 2000, chance = 14, type = COMBAT_ENERGYDAMAGE, minDamage = -360, maxDamage = -380, radius = 4, effect = CONST_ME_ENERGYAREA, target = false }, -- energy circles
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
