local mType = Game.createMonsterType("Giant Rat")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Giant Rat"
monster.description = "a giant rat"
monster.experience = 2700
monster.outfit = {
	lookType = 1993,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 2896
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

monster.health = 3000
monster.maxHealth = 3000
monster.race = "blood"
monster.corpse = 55890
monster.speed = 125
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
	{ text = "Cheese!", yell = false },
	{ text = "<Squeak!>", yell = false },
	{ text = "<Hissss!>", yell = false },
}

monster.loot = {
	{ name = "platinum coin", chance = 100000, minCount = 2, maxCount = 7 },
	{ name = "rat tail", chance = 4257 },
	{ name = "small ruby", chance = 2295, minCount = 2, maxCount = 4 },
	{ name = "rat teeth", chance = 1795 },
	{ name = "knight axe", chance = 876 },
	{ name = "labyrinth voucher", chance = 876 },
	{ id = 3039, chance = 793 }, -- red gem
	{ name = "cheese", chance = 751 },
	{ name = "knight armor", chance = 626 },
	{ name = "rat family painting", chance = 543 },
	{ name = "cookie", chance = 167 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -330, maxDamage = -355 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_PHYSICALDAMAGE, minDamage = -250, maxDamage = -290, length = 4, spread = 3, effect = CONST_ME_BIG_SCRATCH, target = false }, -- mini wave
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_DEATHDAMAGE, minDamage = -50, maxDamage = -215, range = 5, shootEffect = CONST_ANI_SUDDENDEATH, effect = CONST_ME_MORTAREA, target = true }, -- death strike
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_ENERGYDAMAGE, minDamage = -270, maxDamage = -300, range = 5, radius = 3, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_PURPLEENERGY, target = true }, -- energy ball
}

monster.defenses = {
	defense = 30,
	armor = 30,
	mitigation = 1.65,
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
