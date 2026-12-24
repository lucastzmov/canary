local mType = Game.createMonsterType("Herald of Fire")
local monster = {}

monster.description = "Herald of Fire"
monster.experience = 1350
monster.outfit = {
	lookType = 1931,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}



monster.events = {
	"RavyriaHeraldImmunity",
}

monster.health = 900
monster.maxHealth = 900
monster.race = "fire"
monster.corpse = 53108
monster.speed = 180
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
	rewardBoss = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 90,
	targetDistance = 4,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = false,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.light = {
	level = 8,
	color = 199,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Burn!", yell = true },
	{ text = "Feel the heat of the inferno!", yell = true },
}

monster.loot = {
	{ id = 266, chance = 80000, maxCount = 5 }, -- health potion
	{ id = 268, chance = 80000, maxCount = 5 }, -- mana potion
	{ id = 3031, chance = 90000, maxCount = 96 }, -- gold coin
	{ id = 3035, chance = 60000, maxCount = 5 }, -- platinum coin
	{ id = 53004, chance = 12000 }, -- infernoid ember
	{ id = 3030, chance = 12000, maxCount = 3 }, -- small ruby
	{ id = 52964, chance = 12000 }, -- charred mask
	{ id = 12600, chance = 12000 }, -- coal
	{ id = 3266, chance = 3000 }, -- battle axe
	{ id = 3305, chance = 3000 }, -- battle hammer
	{ id = 50181, chance = 3000 }, -- pair of monk fists
	{ id = 17812, chance = 800 }, -- ratana
	{ id = 3075, chance = 800 }, -- wand of dragonbreath
	{ id = 3070, chance = 800 }, -- moonlight rod
	{ id = 7438, chance = 800 }, -- elvish bow
	{ id = 54266, chance = 150 }, -- lesser proficiency catalyst
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -25, range = 7, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREAREA, target = true },
	{ name = "ravyria herald fields", interval = 8000, chance = 100, target = false },
}

monster.defenses = {
	defense = 20,
	armor = 10,
	mitigation = 0.80,
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_HEALING, minDamage = 10, maxDamage = 20, effect = CONST_ME_MAGIC_RED, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -6 },
	{ type = COMBAT_EARTHDAMAGE, percent = 10 },
	{ type = COMBAT_FIREDAMAGE, percent = 30 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -10 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 5 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
