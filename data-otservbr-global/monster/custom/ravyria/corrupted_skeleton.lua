local mType = Game.createMonsterType("Corrupted Skeleton")
local monster = {}

-- Health, experience, resistances and damage from TibiaWiki BR.

monster.description = "a corrupted skeleton"
monster.experience = 34
monster.outfit = {
	lookType = 298,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.raceId = 2709
monster.Bestiary = {
	class = "Undead",
	race = BESTY_RACE_UNDEAD,
	toKill = 500,
	FirstUnlock = 25,
	SecondUnlock = 250,
	CharmsPoints = 15,
	Stars = 2,
	Occurrence = 0,
	Locations = "Newhaven Crypts.",
}

monster.health = 45
monster.maxHealth = 45
monster.race = "undead"
monster.corpse = 5972
monster.speed = 65
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 5,
}

monster.strategiesTarget = {
	nearest = 100,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = true,
	rewardBoss = false,
	illusionable = true,
	canPushItems = false,
	canPushCreatures = false,
	staticAttackChance = 90,
	targetDistance = 1,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = false,
	canWalkOnFire = false,
	canWalkOnPoison = false,
}

monster.light = {
	level = 0,
	color = 0,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Clatter!", yell = false },
	{ text = "Corrupted...", yell = false },
}

monster.loot = {
	{ id = 3031, chance = 100000, maxCount = 15 }, -- gold coin
	{ id = 266, chance = 26280 }, -- health potion
	{ id = 3723, chance = 15130, maxCount = 2 }, -- white mushroom
	{ id = 3337, chance = 4470 }, -- bone club
	{ id = 3115, chance = 2980 }, -- bone
	{ id = 21470, chance = 2340, maxCount = 14 }, -- simple arrow
	{ id = 3375, chance = 1140 }, -- soldier helmet
	{ id = 3571, chance = 210 }, -- ranger's cloak
	{ id = 7991, chance = 140 }, -- magician's robe
	{ id = 50257, chance = 70 }, -- plain monk robe
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -10 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_DEATHDAMAGE, minDamage = -1, maxDamage = -10, range = 1, effect = CONST_ME_MORTAREA, target = true },
}

monster.defenses = {
	defense = 12,
	armor = 0,
	mitigation = 0.03,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = -10 },
	{ type = COMBAT_ICEDAMAGE, percent = -10 },
	{ type = COMBAT_HOLYDAMAGE, percent = -25 },
	{ type = COMBAT_DEATHDAMAGE, percent = 10 },
}

monster.immunities = {
	{ type = "paralyze", condition = false },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = false },
	{ type = "bleed", condition = false },
}

mType:register(monster)
