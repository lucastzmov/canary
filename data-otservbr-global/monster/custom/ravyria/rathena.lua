local mType = Game.createMonsterType("Rathena")
local monster = {}

-- Boss of the quest "I Smell a Rat" (15.40). Health, experience, resistances, loot list and mechanics from TibiaWiki BR;
-- the damage and the chances are estimates. The mechanics are in scripts/custom/ravyria/rat_aristocrats.lua.

monster.description = "Rathena"
monster.experience = 17500
monster.outfit = {
	lookType = 1997,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 2869,
	bossRace = RARITY_ARCHFOE,
}

monster.events = {
	"RavyriaRatAristocrat",
}

monster.health = 50000
monster.maxHealth = 50000
monster.race = "blood"
monster.corpse = 55889
monster.speed = 210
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
	{ text = "Kneel, commoner!", yell = false },
	{ text = "This is no place for the likes of you!", yell = false },
	{ text = "More! I want more!", yell = false },
}

monster.loot = {
	{ id = 3035, chance = 100000, minCount = 20, maxCount = 50 }, -- platinum coin
	{ id = 237, chance = 60000, maxCount = 10 }, -- strong mana potion
	{ id = 236, chance = 60000, maxCount = 20 }, -- strong health potion
	{ id = 3039, chance = 30000, maxCount = 5 }, -- red gem
	{ id = 3037, chance = 30000, maxCount = 5 }, -- yellow gem
	{ id = 3038, chance = 15000, maxCount = 2 }, -- green gem
	{ id = 32769, chance = 10000, maxCount = 2 }, -- white gem
	{ id = 30059, chance = 4000 }, -- giant ruby
	{ id = 30060, chance = 4000 }, -- giant emerald
	{ id = 55380, chance = 20000 }, -- cheese of pestilence
	{ id = 55654, chance = 5000 }, -- Rathena's bag
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -900 },
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_EARTHDAMAGE, minDamage = -400, maxDamage = -800, range = 7, radius = 3, shootEffect = CONST_ANI_EARTH, effect = CONST_ME_GREEN_RINGS, target = true },
	{ name = "combat", interval = 2000, chance = 16, type = COMBAT_PHYSICALDAMAGE, minDamage = -500, maxDamage = -900, radius = 3, effect = CONST_ME_GROUNDSHAKER, target = false },
	{ name = "combat", interval = 2000, chance = 12, type = COMBAT_DEATHDAMAGE, minDamage = -400, maxDamage = -800, length = 7, spread = 3, effect = CONST_ME_MORTAREA, target = false },
	{ name = "combat", interval = 2000, chance = 12, type = COMBAT_ENERGYDAMAGE, minDamage = -400, maxDamage = -800, range = 7, shootEffect = CONST_ANI_ENERGY, effect = CONST_ME_ENERGYHIT, target = true },
}

monster.defenses = {
	defense = 60,
	armor = 70,
	mitigation = 2.75,
	{ name = "combat", interval = 2000, chance = 8, type = COMBAT_HEALING, minDamage = 300, maxDamage = 700, effect = CONST_ME_MAGIC_BLUE, target = false },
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
