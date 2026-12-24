local mType = Game.createMonsterType("Omega Moonbreaker")
local monster = {}

-- Hunts of 15.40. Health, resistances, attacks and their damage from TibiaWiki; the chances and shapes of the attacks are an estimate.

monster.name = "Omega Moonbreaker"
monster.description = "an omega moonbreaker"
monster.experience = 48500
monster.outfit = {
	lookType = 1988,
	lookHead = 10,
	lookBody = 10,
	lookLegs = 10,
	lookFeet = 10,
	lookAddons = 3,
	lookMount = 0,
}

monster.raceId = 2886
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

monster.health = 33800
monster.maxHealth = 33800
monster.race = "blood"
monster.corpse = 55766
monster.speed = 182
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
	{ name = "platinum coin", chance = 100000, minCount = 3, maxCount = 51 },
	{ name = "small ruby", chance = 39704, maxCount = 3 },
	{ name = "magma clump", chance = 39031 },
	{ name = "red crystal fragment", chance = 30552 },
	{ name = "piece of red gullet metal", chance = 19650 },
	{ name = "blazing bone", chance = 16285 },
	{ id = 8896, chance = 9287 }, -- slightly rusted armor
	{ name = "fire sword", chance = 8210 },
	{ name = "fire axe", chance = 7402 },
	{ name = "black shield", chance = 4307 },
	{ id = 12600, chance = 3365 }, -- coal
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -300, maxDamage = -2000 },
	{ name = "combat", interval = 2000, chance = 12, type = COMBAT_PHYSICALDAMAGE, minDamage = -1800, maxDamage = -2100, range = 2, effect = CONST_ME_HITAREA, target = true }, -- bone strike
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_PHYSICALDAMAGE, minDamage = -450, maxDamage = -1200, radius = 4, effect = CONST_ME_DRAWBLOOD, target = false }, -- massive blood
	{ name = "combat", interval = 2000, chance = 18, type = COMBAT_EARTHDAMAGE, minDamage = -1300, maxDamage = -1650, radius = 4, effect = CONST_ME_STONES, target = false }, -- stone shower
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = -1200, maxDamage = -1500, range = 5, shootEffect = CONST_ANI_FIRE, effect = CONST_ME_FIREATTACK, target = true }, -- fire strike
}

monster.defenses = {
	defense = 120,
	armor = 120,
	mitigation = 4.68,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 8 },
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
