-- Rattila and The Greedking, end of the quest "I Smell a Rat" (15.40). Mechanics from TibiaWiki BR:
-- Rattila cannot be killed. When he is hurt he drops coins; stepping on them charges the fight, but too many of them at once cause agony damage.
-- Greed Tentacles appear at 20, 40, 60 and 80 charges, and at 100 The Greedking takes his place.
-- Before the first hit up to three hexes can be taken from the floor: less healing, less damage and less maximum health, for a better reward.
-- ASSUMED: the numbers of the hexes and of the coins, and that the three treasure rooms belong to the three hexes.
local Q = RavyriaQuests1540
local RAT = Storage.Quest.Ravyria.SmellARat

local config = {
	coin = 3031,
	coinAction = 48241, -- marks the coins of the fight
	coinDelay = 800, -- milliseconds between two coins
	coinsOnFloor = 12,
	chargesPerCoin = 2,
	agony = 3, -- percent of the maximum health for each coin of the last seconds
	agonyWindow = 4, -- seconds
	healing = 0.75, -- lesser hex
	damage = 0.85, -- intense hex
	maxHealth = 80, -- greater hex, percent
	marks = { [0] = 90, 120, 150, 210 },
	bags = { 55894, 55895, 55896 },
}

local names = { "Lesser Hex", "Intense Hex", "Greater Hex" }
local center = Position(32597, 32240, 12)
local area = { from = Position(32585, 32229, 12), to = Position(32610, 32253, 12) }
local arena = { from = Position(32591, 32234, 12), to = Position(32603, 32248, 12) }
local hub = Position(32598, 32272, 12)
local treasureRooms = { Position(32613, 32218, 12), Position(32624, 32218, 12), Position(32635, 32218, 12) }
local HEX_SUBID = 48241
local ICON = "ravyria-greedking"

local fight -- { boss = id, started = bool, charges = n, coins = {}, hexes = {}, steps = { [playerId] = { times } }, tentacles = {} }

local weakness = Condition(CONDITION_ATTRIBUTES)
weakness:setParameter(CONDITION_PARAM_SUBID, HEX_SUBID)
weakness:setParameter(CONDITION_PARAM_TICKS, 15 * 60 * 1000)
weakness:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT, config.maxHealth)

local function hexCount()
	return fight and #fight.hexes or 0
end

local function coinKey(position)
	return position.x * 100000 + position.y
end

local function removeCoins()
	for _, position in pairs(fight.coins) do
		local tile = Tile(position)
		local coin = tile and tile:getItemById(config.coin)
		if coin then
			coin:remove()
		end
	end
	fight.coins = {}
end

local function removeTentacles()
	for _, id in ipairs(fight.tentacles) do
		local tentacle = Monster(id)
		if tentacle then
			tentacle:getPosition():sendMagicEffect(CONST_ME_POFF)
			tentacle:remove()
		end
	end
	fight.tentacles = {}
end

local function clearPlayer(player)
	player:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, HEX_SUBID)
	player:removeIcon(ICON)
	player:unregisterEvent("RavyriaGreedkingHex")
end

local function endFight()
	if fight then
		removeCoins()
		removeTentacles()
	end
	fight = nil
end

local lever = BossLever({
	boss = {
		name = "The Greedking",
		createFunction = function()
			endFight()
			local rattila = Game.createMonster("Rattila", center, true, true)
			if not rattila then
				return nil
			end
			fight = { boss = rattila:getId(), started = false, charges = 0, coins = {}, coinCount = 0, hexes = {}, steps = {}, tentacles = {}, lastCoin = 0 }
			return rattila
		end,
	},
	requiredLevel = 150,
	timeToFightAgain = 20 * 60 * 60,
	timeToDefeat = 10 * 60,
	playerPositions = {
		{ pos = Position(32599, 32276, 12), teleport = Position(32599, 32249, 12), effect = CONST_ME_TELEPORT },
		{ pos = Position(32599, 32275, 12), teleport = Position(32598, 32248, 12), effect = CONST_ME_TELEPORT },
	},
	specPos = area,
	exit = hub,
	onUseExtra = function(player)
		if player:getStorageValue(RAT.Mission) < 9 then
			Q.message(player, "Defeat Ratasha, Rathilda and Rathena before you face their lord.")
			return false
		end
		return true
	end,
})
lever:position(Position(32599, 32277, 12))
lever:register()

local zone = lever:getZone()
local zoneEvent = ZoneEvent(zone)

function zoneEvent.afterLeave(_zone, creature)
	local player = creature:getPlayer()
	if player then
		clearPlayer(player)
	end
end

function zoneEvent.afterEnter(_zone, creature)
	local player = creature:getPlayer()
	if player then
		player:registerEvent("RavyriaGreedkingHex")
	end
end

zoneEvent:register()

----------------------------------------------------------------------------------------------------
-- Hexes
----------------------------------------------------------------------------------------------------

local hexTiles = {
	{ Position(32592, 32237, 12), Position(32600, 32242, 12) },
	{ Position(32600, 32237, 12), Position(32592, 32242, 12) },
	{ Position(32596, 32235, 12), Position(32596, 32244, 12) },
}

for tile, positions in ipairs(hexTiles) do
	Q.stepIn(positions, function(player, position)
		if not fight or fight.started or table.contains(fight.hexes, tile) then
			return
		end
		fight.hexes[#fight.hexes + 1] = tile
		local level = #fight.hexes
		position:sendMagicEffect(CONST_ME_PURPLESMOKE)
		for _, member in ipairs(zone:getPlayers()) do
			member:setIcon(ICON, CreatureIconCategory_Quests, CreatureIconQuests_PurpleShield or CreatureIconQuests_RedBall, level)
			if level == 3 then
				member:addCondition(weakness)
			end
			Q.message(member, string.format("The %s lies on the group.", names[level]))
		end
	end)
end

local hex = CreatureEvent("RavyriaGreedkingHex")

function hex.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType == COMBAT_HEALING and hexCount() >= 1 then
		primaryDamage = math.floor(primaryDamage * config.healing)
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

hex:register()

----------------------------------------------------------------------------------------------------
-- Rattila: coins and charges
----------------------------------------------------------------------------------------------------

local function dropCoin()
	local now = systemTime()
	if now - fight.lastCoin < config.coinDelay or fight.coinCount >= config.coinsOnFloor then
		return
	end
	local position = Q.freeTile(arena.from, arena.to)
	if not position or fight.coins[coinKey(position)] then
		return
	end
	local coin = Game.createItem(config.coin, 1, position)
	if coin then
		coin:setActionId(config.coinAction)
		fight.lastCoin = now
		fight.coins[coinKey(position)] = position
		fight.coinCount = fight.coinCount + 1
		position:sendMagicEffect(CONST_ME_YELLOW_RINGS)
	end
end

local rattilaHealth = CreatureEvent("RavyriaRattila")

function rattilaHealth.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	if fight and fight.boss == creature:getId() and attacker then
		fight.started = true
		dropCoin()
	end
	return 0, primaryType, 0, secondaryType
end

rattilaHealth:register()

local function appear()
	local rattila = Monster(fight.boss)
	local position = rattila and rattila:getPosition() or center
	if rattila then
		rattila:remove()
	end
	removeCoins()
	local king = Game.createMonster("The Greedking", position, true, true)
	if not king then
		logger.error("[RavyriaGreedking] The Greedking could not appear")
		return
	end
	fight.boss = king:getId()
	fight.king = true
	king:registerEvent("BossLeverOnDeath")
	king:say("ENOUGH! You will pay for every single coin!", TALKTYPE_MONSTER_YELL)
	position:sendMagicEffect(CONST_ME_YELLOWENERGY)
end

local function addCharges(player)
	local before = fight.charges
	fight.charges = math.min(before + config.chargesPerCoin, 100)
	local rattila = Monster(fight.boss)
	if rattila then
		rattila:setIcon(ICON, CreatureIconCategory_Quests, CreatureIconQuests_RedBall, fight.charges)
	end
	for _, step in ipairs({ 20, 40, 60, 80 }) do
		if before < step and fight.charges >= step then
			local position = Q.freeTile(arena.from, arena.to)
			local tentacle = position and Game.createMonster("Greed Tentacle", position, true, true)
			if tentacle then
				fight.tentacles[#fight.tentacles + 1] = tentacle:getId()
			end
		end
	end
	if fight.charges >= 100 then
		local current = fight
		addEvent(function()
			if fight == current and not fight.king then
				appear()
			end
		end, 500)
	end
end

local coinStep = MoveEvent()

function coinStep.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player or not fight or fight.king or not fight.coins[coinKey(position)] then
		return true
	end
	fight.coins[coinKey(position)] = nil
	fight.coinCount = fight.coinCount - 1
	item:remove()

	local steps, now = fight.steps[player:getId()] or {}, os.time()
	local recent = { now }
	for _, time in ipairs(steps) do
		if now - time < config.agonyWindow then
			recent[#recent + 1] = time
		end
	end
	fight.steps[player:getId()] = recent
	addCharges(player)
	Q.hurt(player, COMBAT_AGONYDAMAGE, config.agony * #recent, CONST_ME_AGONY)
	return true
end

coinStep:type("stepin")
coinStep:aid(config.coinAction)
coinStep:register()

----------------------------------------------------------------------------------------------------
-- The Greedking and his tentacles
----------------------------------------------------------------------------------------------------

local kingHealth = CreatureEvent("RavyriaGreedking")

function kingHealth.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType ~= COMBAT_HEALING and hexCount() >= 2 then
		return math.floor(primaryDamage * config.damage), primaryType, math.floor(secondaryDamage * config.damage), secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

kingHealth:register()

-- The tentacles share his health: what hurts them hurts him
local tentacleHealth = CreatureEvent("RavyriaGreedTentacle")

function tentacleHealth.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local king = fight and fight.king and Monster(fight.boss)
	if king and attacker then
		local damage = math.abs(primaryDamage) + math.abs(secondaryDamage)
		doTargetCombatHealth(attacker, king, primaryType, -damage, -damage, CONST_ME_NONE)
	end
	return 0, primaryType, 0, secondaryType
end

tentacleHealth:register()

local victory = EventCallback("RavyriaGreedkingOnKill")

function victory.playerOnKill(player, monster)
	if not player or not monster or monster:getName() ~= "The Greedking" or player:getStorageValue(RAT.Mission) < 9 then
		return
	end
	local level = hexCount()
	Q.raise(player, RAT.Mission, 10)
	Q.raise(player, RAT.Hex, level)
	if level == 0 then
		Q.greedMarks.add(player, config.marks[0])
	else
		player:setStorageValue(RAT.Reward, level)
		Q.openGate(Position(32597, 32232, 12), 55103, 60)
		Q.message(player, "The portal in the north of the room leads to the treasure of The Greedking.")
	end
	addEvent(function()
		if fight and fight.king and not Monster(fight.boss) then
			endFight()
		end
	end, 2000)
end

victory:register()

Q.stepIn({ Position(32599, 32250, 12) }, function(player)
	Q.send(player, hub)
end)

Q.stepIn({ Position(32597, 32231, 12) }, function(player, position, fromPosition)
	local room = treasureRooms[player:getStorageValue(RAT.Reward)]
	if not room then
		player:teleportTo(fromPosition, true)
		Q.message(player, "The treasure of The Greedking is only for those who defeat him under a hex.")
		return
	end
	Q.send(player, room)
end)

for level, room in ipairs(treasureRooms) do
	Q.use({ Position(room.x, room.y - 2, room.z) }, function(player, item, position)
		if player:getStorageValue(RAT.Reward) == level then
			local bag = player:addItem(config.bags[level], 1)
			if not bag then
				Q.message(player, "You need more room and capacity to take the reward.")
				return
			end
			player:setStorageValue(RAT.Reward, 0)
			Q.greedMarks.add(player, config.marks[level])
			position:sendMagicEffect(CONST_ME_YELLOWENERGY)
		end
		-- the rooms have no other way out
		Q.send(player, hub)
	end)
end
