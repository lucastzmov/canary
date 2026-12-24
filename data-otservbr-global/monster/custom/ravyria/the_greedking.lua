local mType = Game.createMonsterType("The Greedking")
local monster = {}

-- Fight of Rattila and The Greedking, quest "I Smell a Rat" (15.40). The mechanics are in scripts/custom/ravyria/rat_greedking.lua.
-- Health, experience and loot list from TibiaWiki BR; the damage and the chances are estimates.

monster.description = "The Greedking"
monster.experience = 100000
monster.outfit = {
	lookType = 2001,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 2871,
	bossRace = RARITY_NEMESIS,
}

monster.events = {
	"RavyriaGreedking",
}

monster.health = 75000
monster.maxHealth = 75000
monster.race = "blood"
monster.corpse = 55885
monster.speed = 220
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.strategiesTarget = {
	nearest = 70,
	health = 10,
	damage = 10,
	random = 10,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	rewardBoss = true,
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
	{ text = "Everything has a price!", yell = false },
	{ text = "Your life will be a fine addition to my hoard!", yell = false },
}

monster.loot = {
	{ id = 3035, chance = 100000, minCount = 50, maxCount = 100 }, -- platinum coin
	{ id = 237, chance = 60000, maxCount = 10 }, -- strong mana potion
	{ id = 236, chance = 60000, maxCount = 20 }, -- strong health potion
	{ id = 3039, chance = 30000, maxCount = 5 }, -- red gem
	{ id = 3037, chance = 30000, maxCount = 5 }, -- yellow gem
	{ id = 3038, chance = 15000, maxCount = 2 }, -- green gem
	{ id = 32769, chance = 10000, maxCount = 2 }, -- white gem
	{ id = 30059, chance = 4000 }, -- giant ruby
	{ id = 30060, chance = 4000 }, -- giant emerald
	{ id = 3043, chance = 40000, maxCount = 5 }, -- crystal coin
	{ id = 55643, chance = 30000, maxCount = 5 }, -- condensed greed
	{ id = 55642, chance = 20000 }, -- pact of greed
	{ id = 55855, chance = 5000 }, -- Greedking's bag
	{ id = 55856, chance = 3000 }, -- Greedking's equipment bag
	{ id = 55858, chance = 3000 }, -- Greedking's jewel bag
	{ id = 55893, chance = 2000 }, -- Greedking's claw
	{ id = 55892, chance = 1000 }, -- Greedking's crown
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -1200 },
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_HOLYDAMAGE, minDamage = -600, maxDamage = -1100, range = 7, radius = 4, shootEffect = CONST_ANI_HOLY, effect = CONST_ME_HOLYAREA, target = true },
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_PHYSICALDAMAGE, minDamage = -700, maxDamage = -1200, length = 8, spread = 3, effect = CONST_ME_YELLOWENERGY, target = false },
	{ name = "combat", interval = 2000, chance = 12, type = COMBAT_DEATHDAMAGE, minDamage = -500, maxDamage = -900, radius = 5, effect = CONST_ME_MORTAREA, target = false },
}

monster.defenses = {
	defense = 80,
	armor = 85,
	mitigation = 3.00,
	{ name = "combat", interval = 2000, chance = 8, type = COMBAT_HEALING, minDamage = 500, maxDamage = 1000, effect = CONST_ME_MAGIC_BLUE, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = true },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
