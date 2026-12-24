-- Banner's Nemesis (Boson), end of the quest "Banner's Return" (15.40). Mechanics from TibiaWiki BR, tibia.gg and Fandom:
-- up to five Omega Shades; Volcanic Charges every 15 to 20 seconds with three explosions; a fire platform in the west that hurts the players and
-- heals the boss; Captain Banner helps the group, and is controlled by the boss from time to time. She has to survive.
-- From difficulty 10 on there are weapon racks and waves of eruptions.
-- ASSUMED: the numbers that are not in this text, the edges of the platform, and what exactly the racks and the waves do.
local Q = RavyriaQuests1540
local BANNER = Storage.Quest.Ravyria.BannersReturn

local NAME = "Banner's Nemesis"
local CHARGE = 55247
local center = Position(34064, 32719, 9)
local area = { from = Position(34054, 32710, 9), to = Position(34071, 32731, 9) }
local arena = { from = Position(34060, 32713, 9), to = Position(34070, 32726, 9) }
local platform = { from = Position(34054, 32716, 9), to = Position(34061, 32722, 9) }
local lobby = Position(34061, 32758, 8)

local config = {
	shades = 5,
	shadeInterval = 8, -- seconds between two shades
	chargeInterval = { 15, 20 },
	chargesPerWave = 3,
	explosions = { { 3500, 4000 }, { 7000, 8000 }, { 7000, 8000 } },
	platformInterval = 3,
	platformDamage = 6000,
	platformHealing = 0.005,
	allyTime = 30,
	controlledTime = 15,
	strike = 0.004, -- damage of Captain Banner to the boss, part of the maximum health
	fury = 1.25, -- damage of the boss after the death of Captain Banner
	rackInterval = 45,
	eruptionInterval = 25,
	eruptionDamage = 4000,
}

local fight -- { boss = id, banner = id, controlled = bool, seconds = n, level = n, shades = {}, racks = {}, charges = {} }

local function removeAll(ids)
	for _, id in ipairs(ids) do
		local monster = Monster(id)
		if monster then
			monster:getPosition():sendMagicEffect(CONST_ME_POFF)
			monster:remove()
		end
	end
end

local function removeCharge(position)
	local tile = Tile(position)
	local item = tile and tile:getItemById(CHARGE)
	if item then
		item:remove()
	end
end

local function endFight()
	if not fight then
		return
	end
	removeAll(fight.shades)
	removeAll(fight.racks)
	removeAll({ fight.banner })
	for _, position in ipairs(fight.charges) do
		removeCharge(position)
	end
	fight = nil
end

local tick

local lever = BossLever({
	boss = { name = NAME, position = center },
	requiredLevel = 700,
	timeToFightAgain = 20 * 60 * 60,
	timeToDefeat = 15 * 60,
	difficulty = true,
	playerPositions = {
		{ pos = Position(34061, 32755, 8), teleport = Position(34065, 32726, 9), effect = CONST_ME_TELEPORT },
		{ pos = Position(34060, 32756, 8), teleport = Position(34063, 32726, 9), effect = CONST_ME_TELEPORT },
		{ pos = Position(34061, 32756, 8), teleport = Position(34064, 32726, 9), effect = CONST_ME_TELEPORT },
		{ pos = Position(34062, 32756, 8), teleport = Position(34066, 32726, 9), effect = CONST_ME_TELEPORT },
		{ pos = Position(34063, 32756, 8), teleport = Position(34067, 32726, 9), effect = CONST_ME_TELEPORT },
	},
	specPos = area,
	exit = lobby,
	onUseExtra = function(player)
		if player:getStorageValue(BANNER.Mission) < 6 then
			Q.message(player, "The way to Boson is closed. Follow the quest of Captain Banner and defeat 25 Builders first.")
			return false
		end
		if Q.value(player, BANNER.Scorch) < 3 then
			Q.message(player, "Only those who reached Scorch Level 4 can touch the pedestal.")
			return false
		end
		return true
	end,
	onStart = function(boss, players, level)
		endFight()
		for _, player in ipairs(players) do
			player:registerEvent("RavyriaNemesisHit")
		end
		local banner = Game.createMonster("Captain Banner", Position(34065, 32724, 9), true, true)
		fight = {
			boss = boss:getId(),
			banner = banner and banner:getId() or 0,
			controlled = false,
			seconds = 0,
			phase = config.allyTime,
			nextCharge = config.chargeInterval[1],
			level = level,
			shades = {},
			racks = {},
			charges = {},
		}
		if banner then
			banner:say("Together! For the Green Lancers!", TALKTYPE_MONSTER_SAY)
		end
		addEvent(tick, 1000, boss:getId())
	end,
})
lever:position(Position(34061, 32754, 8))
lever:register()

local zone = lever:getZone()
local zoneEvent = ZoneEvent(zone)

function zoneEvent.afterLeave(_zone, creature)
	local player = creature:getPlayer()
	if player then
		player:unregisterEvent("RavyriaNemesisHit")
	end
end

zoneEvent:register()

----------------------------------------------------------------------------------------------------
-- What happens every second
----------------------------------------------------------------------------------------------------

local function alive(ids)
	local result = {}
	for _, id in ipairs(ids) do
		if Monster(id) then
			result[#result + 1] = id
		end
	end
	return result
end

local function onPlatform(position)
	return position.z == platform.from.z and position.x >= platform.from.x and position.x <= platform.to.x and position.y >= platform.from.y and position.y <= platform.to.y
end

local function hit(boss, player, damageType, damage, effect)
	doTargetCombatHealth(boss, player, damageType, -damage, -damage, effect or CONST_ME_NONE)
end

local function explode(bossId, position, step)
	local boss = fight and fight.boss == bossId and Monster(bossId)
	if not boss then
		removeCharge(position)
		return
	end
	for x = -1, 1 do
		for y = -1, 1 do
			Position(position.x + x, position.y + y, position.z):sendMagicEffect(CONST_ME_EXPLOSIONAREA)
		end
	end
	local range = config.explosions[step]
	for _, player in ipairs(zone:getPlayers()) do
		if Q.distance(player:getPosition(), position) <= 1 then
			hit(boss, player, COMBAT_PHYSICALDAMAGE, math.random(range[1], range[2]))
		end
	end
	local banner = Monster(fight.banner)
	if banner and Q.distance(banner:getPosition(), position) <= 1 then
		hit(boss, banner, COMBAT_PHYSICALDAMAGE, math.random(range[1], range[2]))
	end
	if step < #config.explosions then
		addEvent(explode, 1000, bossId, position, step + 1)
	else
		removeCharge(position)
	end
end

local function throwCharges(bossId)
	local players = zone:getPlayers()
	for _ = 1, config.chargesPerWave do
		local target = players[math.random(#players)]:getPosition()
		local position = Q.freeTile(Position(math.max(target.x - 3, area.from.x), math.max(target.y - 3, area.from.y), target.z), Position(math.min(target.x + 3, area.to.x), math.min(target.y + 3, area.to.y), target.z))
		if position and Game.createItem(CHARGE, 1, position) then
			fight.charges[#fight.charges + 1] = position
			addEvent(explode, 1000, bossId, position, 1)
		end
	end
end

local function thinkBanner(boss)
	local banner = Monster(fight.banner)
	if not banner then
		if not fight.bannerDead then
			fight.bannerDead = true
			boss:say("Your captain is gone. Now it is your turn!", TALKTYPE_MONSTER_YELL)
		end
		return
	end
	if fight.seconds >= fight.phase then
		fight.controlled = not fight.controlled
		fight.phase = fight.seconds + (fight.controlled and config.controlledTime or config.allyTime)
		if fight.controlled then
			boss:say("Kneel, captain! Strike them down!", TALKTYPE_MONSTER_SAY)
			banner:setIcon("ravyria-nemesis", CreatureIconCategory_Quests, CreatureIconQuests_ExclamationMark, 0)
		else
			banner:say("Get out of my head! I fight for my lancers!", TALKTYPE_MONSTER_SAY)
			banner:removeIcon("ravyria-nemesis")
		end
	end
	if not fight.controlled and fight.seconds % 4 == 0 then
		banner:getPosition():sendDistanceEffect(boss:getPosition(), CONST_ANI_ICE)
		boss:getPosition():sendMagicEffect(CONST_ME_ICEATTACK)
		-- she never takes the last hit, so that the victory belongs to the players
		local damage = math.floor(boss:getMaxHealth() * config.strike)
		if boss:getHealth() > damage * 2 then
			boss:addHealth(-damage)
		end
	end
end

local function thinkPlatform(boss)
	for _, player in ipairs(zone:getPlayers()) do
		if onPlatform(player:getPosition()) then
			hit(boss, player, COMBAT_FIREDAMAGE, config.platformDamage, CONST_ME_HITBYFIRE)
		end
	end
	if onPlatform(boss:getPosition()) then
		boss:addHealth(math.floor(boss:getMaxHealth() * config.platformHealing))
		boss:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	end
end

local function erupt(bossId, row)
	local boss = fight and fight.boss == bossId and Monster(bossId)
	if not boss or row > arena.to.y then
		return
	end
	for x = area.from.x, area.to.x do
		Position(x, row, area.from.z):sendMagicEffect(CONST_ME_FIREAREA)
	end
	for _, player in ipairs(zone:getPlayers()) do
		if player:getPosition().y == row then
			hit(boss, player, COMBAT_FIREDAMAGE, config.eruptionDamage)
		end
	end
	addEvent(erupt, 400, bossId, row + 1)
end

tick = function(bossId)
	if not fight or fight.boss ~= bossId then
		return
	end
	local boss = Monster(bossId)
	if not boss then
		endFight()
		return
	end
	fight.seconds = fight.seconds + 1
	addEvent(tick, 1000, bossId)
	if #zone:getPlayers() == 0 then
		return
	end

	thinkBanner(boss)
	if fight.seconds % config.platformInterval == 0 then
		thinkPlatform(boss)
	end
	if fight.seconds >= fight.nextCharge then
		fight.nextCharge = fight.seconds + math.random(config.chargeInterval[1], config.chargeInterval[2])
		throwCharges(bossId)
	end
	if fight.seconds % config.shadeInterval == 0 then
		fight.shades = alive(fight.shades)
		local position = #fight.shades < config.shades and Q.freeTile(arena.from, arena.to)
		local shade = position and Game.createMonster("Omega Shade", position, true, true)
		if shade then
			fight.shades[#fight.shades + 1] = shade:getId()
		end
	end
	if fight.level >= 10 then
		if fight.seconds % config.rackInterval == 0 then
			fight.racks = alive(fight.racks)
			local position = #fight.racks < 2 and Q.freeTile(arena.from, arena.to)
			local rack = position and Game.createMonster("Omega Weapon Rack", position, true, true)
			if rack then
				fight.racks[#fight.racks + 1] = rack:getId()
			end
		end
		if fight.seconds % config.eruptionInterval == 0 then
			boss:say("The mountain obeys me!", TALKTYPE_MONSTER_YELL)
			addEvent(erupt, 2000, bossId, area.from.y)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Damage and victory
----------------------------------------------------------------------------------------------------

-- As long as Captain Banner is free she does not hurt the group. Without her the boss hits harder.
local playerHit = CreatureEvent("RavyriaNemesisHit")

function playerHit.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if not fight or not attacker or primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local id = attacker:getId()
	if id == fight.banner and not fight.controlled then
		return 0, primaryType, 0, secondaryType
	end
	if id == fight.boss and fight.bannerDead then
		return math.floor(primaryDamage * config.fury), primaryType, math.floor(secondaryDamage * config.fury), secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

playerHit:register()

-- The group cannot hurt her while she is on its side
local bannerHit = CreatureEvent("RavyriaCaptainBanner")

function bannerHit.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	local byGroup = attacker and (attacker:isPlayer() or (attacker:getMaster() and attacker:getMaster():isPlayer()))
	if fight and byGroup and not fight.controlled and primaryType ~= COMBAT_HEALING then
		return 0, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

bannerHit:register()

local victory = EventCallback("RavyriaNemesisOnKill")

function victory.playerOnKill(player, monster)
	if not player or not monster or not fight or monster:getId() ~= fight.boss then
		return
	end
	-- difficulty 0 is only for practice
	if fight.level >= 1 and player:getStorageValue(BANNER.Mission) == 6 then
		if Monster(fight.banner) then
			player:setStorageValue(BANNER.Mission, 7)
			Q.message(player, "Boson is defeated, and Captain Banner lives! Talk to the captain at the entrance of the Onyx Massif.")
		else
			Q.message(player, "Boson is defeated, but Captain Banner fell. The captain has to survive the fight.")
		end
	end
	addEvent(function(bossId)
		if fight and fight.boss == bossId and not Monster(bossId) then
			endFight()
		end
	end, 2000, monster:getId())
end

victory:register()

----------------------------------------------------------------------------------------------------
-- Difficulty window: what the higher levels add
----------------------------------------------------------------------------------------------------

BossDifficulty.registerBossInfo(NAME, {
	mechanics = {
		[10] = { "Omega Weapon Racks appear in the room.", "Waves of eruptions run through the room." },
	},
	items = {
		{ level = 15, text = "'Lunar Ascension Orb' added to loot pool.", itemId = 53695 },
		{ level = 10, text = "'Blueprint for an Omega Knight Helmet' added to loot pool.", itemId = 55776 },
	},
	titles = {},
})
