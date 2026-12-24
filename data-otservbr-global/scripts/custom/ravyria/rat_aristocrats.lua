-- Ratasha, Rathilda and Rathena, the aristocrats of the quest "I Smell a Rat" (15.40). Mechanics from TibiaWiki BR:
-- Ratasha leaves four times and sends 1 to 4 guards; the health that is left in them heals her. Her Cheeses of Death get stronger.
-- Rathilda is only vulnerable for 30 seconds after an active geyser washed her, and her pet slime helps her.
-- Rathena gets a counter on everyone she hurts. A Tasty Cheese resets it, but wakes a Cheese of Death; it heals her if she reaches it.
-- ASSUMED: the numbers that are not in this text, and which room belongs to Ratasha and which to Rathena.
local Q = RavyriaQuests1540
local RAT = Storage.Quest.Ravyria.SmellARat

local MARKS = 25
local COOLDOWN = 20 * 60 * 60
local LIMIT = 10 * 60
local CHEESE = 55382
local GEYSER = 55239
local ACTIVE_GEYSER = 55240
local ICON = "ravyria-rathena"

local rooted = Condition(CONDITION_ROOTED)
rooted:setParameter(CONDITION_PARAM_TICKS, 3000)

local powerless = Condition(CONDITION_POWERLESS)
powerless:setParameter(CONDITION_PARAM_TICKS, 3000)

local fights = {} -- by name, while the boss lives

local aristocrats = {
	["Ratasha"] = {
		index = 1,
		center = Position(32523, 32280, 12),
		area = { from = Position(32513, 32269, 12), to = Position(32533, 32288, 12) },
		lever = Position(32486, 32239, 12),
		players = { Position(32486, 32238, 12), Position(32486, 32237, 12) },
		arrival = Position(32526, 32272, 12),
		way = Position(32526, 32271, 12),
		rewardPortal = Position(32523, 32287, 12),
		gate = { position = Position(32523, 32286, 12), item = 388 },
		lobby = Position(32494, 32233, 12),
		rewardRoom = Position(32507, 32310, 12),
	},
	["Rathilda"] = {
		index = 2,
		center = Position(32559, 32276, 12),
		area = { from = Position(32547, 32267, 12), to = Position(32571, 32287, 12) },
		lever = Position(32496, 32252, 12),
		players = { Position(32495, 32252, 12), Position(32494, 32252, 12) },
		arrival = Position(32555, 32285, 12),
		way = Position(32555, 32286, 12),
		rewardPortal = Position(32559, 32268, 12),
		gate = { position = Position(32559, 32269, 12), item = 10581 },
		lobby = Position(32487, 32251, 12),
		rewardRoom = Position(32585, 32310, 12),
	},
	["Rathena"] = {
		index = 3,
		center = Position(32556, 32242, 12),
		area = { from = Position(32546, 32233, 12), to = Position(32568, 32252, 12) },
		lever = Position(32504, 32239, 12),
		players = { Position(32504, 32238, 12), Position(32504, 32237, 12) },
		arrival = Position(32557, 32248, 12),
		way = Position(32557, 32250, 12),
		rewardPortal = Position(32557, 32234, 12),
		gate = { position = Position(32557, 32235, 12), item = 1846 },
		lobby = Position(32510, 32232, 12),
		rewardRoom = Position(32542, 32310, 12),
	},
}

local function pending(player)
	return player:kv():scoped("ravyria"):scoped("aristocrat-chest")
end

----------------------------------------------------------------------------------------------------
-- Rathilda: geysers
----------------------------------------------------------------------------------------------------

local geysers = {
	Position(32555, 32274, 12),
	Position(32562, 32275, 12),
	Position(32554, 32281, 12),
	Position(32563, 32281, 12),
}

local function setGeyser(active)
	for index, position in ipairs(geysers) do
		local tile = Tile(position)
		local item = tile and (tile:getItemById(GEYSER) or tile:getItemById(ACTIVE_GEYSER))
		local id = index == active and ACTIVE_GEYSER or GEYSER
		if item and item:getId() ~= id then
			item:transform(id)
		end
	end
end

local function thinkRathilda(fight, boss, players)
	if fight.seconds % 20 == 1 then
		local nextGeyser = math.random(#geysers - 1)
		fight.geyser = nextGeyser >= (fight.geyser or #geysers) and nextGeyser + 1 or nextGeyser
		setGeyser(fight.geyser)
	end
	local geyser = geysers[fight.geyser]
	geyser:sendMagicEffect(CONST_ME_WATERSPLASH)
	if fight.seconds >= (fight.vulnerableUntil or 0) then
		if Q.distance(boss:getPosition(), geyser) <= 1 then
			fight.vulnerableUntil = fight.seconds + 30
			boss:say("The geyser washes away Rathilda's hardened filth... for now.", TALKTYPE_MONSTER_SAY)
		end
	end
	if fight.seconds % 15 == 0 then
		local player = players[math.random(#players)]
		player:addCondition(math.random(2) == 1 and rooted or powerless)
		player:getPosition():sendMagicEffect(CONST_ME_GREEN_RINGS)
	end
	if fight.seconds % 60 == 30 and not (fight.pet and Monster(fight.pet)) then
		local position = Q.freeTile(Position(32552, 32273, 12), Position(32566, 32284, 12))
		local pet = position and Game.createMonster("Filthy The Pet Slime", position, true, true)
		fight.pet = pet and pet:getId()
	end
end

----------------------------------------------------------------------------------------------------
-- Ratasha: guards and Cheeses of Death
----------------------------------------------------------------------------------------------------

local cheeses = {
	Position(32523, 32274, 12),
	Position(32519, 32278, 12),
	Position(32527, 32279, 12),
	Position(32523, 32282, 12),
}
local WAVE_TIME = 45 -- seconds
local hiddenIn = Position(32523, 32280, 12)

-- Agony on everyone around a Cheese of Death
local function cheeseOfDeath(position, range, percent, players)
	for x = -range, range do
		for y = -range, range do
			Position(position.x + x, position.y + y, position.z):sendMagicEffect(CONST_ME_AGONY)
		end
	end
	for _, player in ipairs(players) do
		if Q.distance(player:getPosition(), position) <= range then
			Q.hurt(player, COMBAT_AGONYDAMAGE, percent)
		end
	end
end

local function thinkCheeses(fight, players)
	if fight.seconds % 6 == 0 then
		for _, position in ipairs(cheeses) do
			cheeseOfDeath(position, fight.wave >= 3 and 2 or 1, 6 + 4 * fight.wave, players)
		end
	end
end

local function startWave(fight, boss)
	fight.wave = fight.wave + 1
	fight.health = boss:getHealth()
	fight.guards = {}
	boss:say("Guards! Take care of this rabble!", TALKTYPE_MONSTER_SAY)
	boss:getPosition():sendMagicEffect(CONST_ME_POFF)
	fight.hidden = true
	fight.waveEnd = fight.seconds + WAVE_TIME
	-- the boss only waits: the same creature stays alive, so that the reward keeps the damage of everyone
	boss:setMoveLocked(true)
	boss:setHiddenHealth(true)
	for _ = 1, fight.wave do
		local position = Q.freeTile(Position(32517, 32273, 12), Position(32529, 32284, 12))
		local guard = position and Game.createMonster("Ratinue Guard", position, true, true)
		if guard then
			fight.guards[#fight.guards + 1] = guard:getId()
		end
	end
end

local function thinkRatasha(fight, boss, players)
	thinkCheeses(fight, players)
	if fight.hidden then
		local alive, health = 0, 0
		for _, id in ipairs(fight.guards) do
			local guard = Monster(id)
			if guard then
				alive = alive + 1
				health = health + guard:getHealth()
			end
		end
		boss:getPosition():sendMagicEffect(CONST_ME_GHOST_SMOKE)
		if alive > 0 and fight.seconds < fight.waveEnd then
			return
		end
		for _, id in ipairs(fight.guards) do
			local guard = Monster(id)
			if guard then
				guard:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
				guard:remove()
			end
		end
		fight.hidden = false
		boss:setMoveLocked(false)
		boss:setHiddenHealth(false)
		if health > 0 then
			boss:addHealth(health)
		end
		boss:say("Useless! I have to do everything myself!", TALKTYPE_MONSTER_SAY)
		return
	end
	if fight.wave < 4 and boss:getHealth() <= boss:getMaxHealth() * (0.8 - 0.2 * fight.wave) then
		startWave(fight, boss)
	end
end

----------------------------------------------------------------------------------------------------
-- Rathena: counter and Tasty Cheeses
----------------------------------------------------------------------------------------------------

local function setCounter(fight, player, count)
	fight.counters[player:getId()] = count
	if count > 0 then
		player:setIcon(ICON, CreatureIconCategory_Quests, CreatureIconQuests_RedBall, count)
	else
		player:removeIcon(ICON)
	end
end

local function removeCheese(fight)
	if fight.cheese then
		local tile = Tile(fight.cheese)
		local item = tile and tile:getItemById(CHEESE)
		if item then
			item:remove()
		end
		fight.cheese = nil
	end
end

local function thinkRathena(fight, boss, players)
	if fight.death then
		if fight.seconds >= fight.death.at then
			cheeseOfDeath(fight.death.position, 2, 25, players)
			fight.death = nil
		else
			fight.death.position:sendMagicEffect(CONST_ME_SMALLCLOUDS)
		end
	end
	if fight.cheese then
		if Q.distance(boss:getPosition(), fight.cheese) == 0 then
			boss:addHealth(math.floor(boss:getMaxHealth() * 0.04))
			boss:say("Tasty!", TALKTYPE_MONSTER_SAY)
			removeCheese(fight)
			return
		end
		for _, player in ipairs(players) do
			if player:getPosition() == fight.cheese then
				setCounter(fight, player, 0)
				fight.death = { position = fight.cheese, at = fight.seconds + 2 }
				removeCheese(fight)
				return
			end
		end
	elseif fight.seconds % 12 == 0 then
		local position = Q.freeTile(Position(32551, 32237, 12), Position(32561, 32247, 12))
		if position then
			local item = Game.createItem(CHEESE, 1, position)
			if item then
				-- it is part of the fight, not a wheel of cheese that can be taken away
				item:setActionId(IMMOVABLE_ACTION_ID)
				fight.cheese = position
			end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Levers and the clock of the fights
----------------------------------------------------------------------------------------------------

local thinks = { ["Ratasha"] = thinkRatasha, ["Rathilda"] = thinkRathilda, ["Rathena"] = thinkRathena }

local function endFight(name)
	local fight = fights[name]
	if not fight then
		return
	end
	removeCheese(fight)
	for id in pairs(fight.counters) do
		local player = Player(id)
		if player then
			player:removeIcon(ICON)
		end
	end
	for _, id in ipairs(fight.guards or {}) do
		local guard = Monster(id)
		if guard then
			guard:remove()
		end
	end
	local pet = fight.pet and Monster(fight.pet)
	if pet then
		pet:remove()
	end
	if name == "Rathilda" then
		setGeyser(1)
	end
	fights[name] = nil
end

local function tick(name, bossId)
	local fight = fights[name]
	if not fight or fight.boss ~= bossId then
		return
	end
	local boss = Monster(bossId)
	if not boss then
		endFight(name)
		return
	end
	fight.seconds = fight.seconds + 1
	local players = BossLever[name:lower()]:getZone():getPlayers()
	if #players > 0 then
		thinks[name](fight, boss, players)
	end
	addEvent(tick, 1000, name, bossId)
end

for name, info in pairs(aristocrats) do
	local playerPositions = {}
	for _, position in ipairs(info.players) do
		playerPositions[#playerPositions + 1] = { pos = position, teleport = info.arrival, effect = CONST_ME_TELEPORT }
	end

	local lever = BossLever({
		boss = { name = name, position = info.center },
		requiredLevel = 150,
		timeToFightAgain = COOLDOWN,
		timeToDefeat = LIMIT,
		playerPositions = playerPositions,
		specPos = info.area,
		exit = info.lobby,
		onUseExtra = function(player)
			if player:getStorageValue(RAT.Mission) < 8 then
				Q.message(player, "Only the nobles of the rats may face the aristocrats.")
				return false
			end
			return true
		end,
		onStart = function(boss, players)
			endFight(name)
			for _, player in ipairs(players) do
				player:registerEvent("RavyriaRatAristocratHit")
			end
			fights[name] = { boss = boss:getId(), seconds = 0, wave = 0, counters = {} }
			addEvent(tick, 1000, name, boss:getId())
		end,
	})
	lever:position(info.lever)
	lever:register()

	Q.stepIn({ info.way }, function(player)
		Q.send(player, info.lobby)
	end)

	-- The way to the portal on the other side opens when she is defeated
	Q.stepIn({ info.rewardPortal }, function(player, position, fromPosition)
		if not pending(player):get(name) then
			player:teleportTo(fromPosition, true)
			Q.message(player, "The portal stays closed as long as " .. name .. " is not defeated.")
			return
		end
		Q.send(player, info.rewardRoom)
	end)

	local room = info.rewardRoom
	Q.use({ Position(room.x, room.y - 8, room.z) }, function(player, item, position)
		if not pending(player):get(name) then
			Q.message(player, "The chest is empty.")
			return
		end
		pending(player):remove(name)
		position:sendMagicEffect(CONST_ME_YELLOWENERGY)
		Q.greedMarks.add(player, MARKS)
	end)
	Q.stepIn({ Position(room.x, room.y + 1, room.z) }, function(player)
		Q.send(player, Position(32428, 32242, 13))
	end)
end

----------------------------------------------------------------------------------------------------
-- Damage and victory
----------------------------------------------------------------------------------------------------

local health = CreatureEvent("RavyriaRatAristocrat")

function health.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	local fight = fights[creature:getName()]
	if not fight or primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local protected = fight.hidden or (creature:getName() == "Rathilda" and fight.seconds >= (fight.vulnerableUntil or 0))
	if protected then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return 0, primaryType, 0, secondaryType
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

health:register()

-- Rathena: everyone she hurts gets a charge, and each charge makes her hits stronger. Ratasha does not hurt anyone while she is hidden.
local hit = CreatureEvent("RavyriaRatAristocratHit")

function hit.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	local fight = attacker and fights[attacker:getName()]
	local player = creature:getPlayer()
	if not fight or not player or attacker:getId() ~= fight.boss or primaryType == COMBAT_HEALING then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	if fight.hidden then
		return 0, primaryType, 0, secondaryType
	end
	if attacker:getName() == "Rathena" then
		local count = fight.counters[player:getId()] or 0
		primaryDamage = math.floor(primaryDamage * (1 + count * 0.05))
		setCounter(fight, player, math.min(count + 1, 10))
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

hit:register()

local victory = EventCallback("RavyriaRatAristocratOnKill")

function victory.playerOnKill(player, monster)
	local info = player and monster and aristocrats[monster:getName()]
	if not info or player:getStorageValue(RAT.Mission) < 8 then
		return
	end
	pending(player):set(monster:getName(), true)
	Q.openGate(info.gate.position, info.gate.item, 60)
	Q.message(player, "The way to the portal on the other side of the room is open.")
	Q.mark(player, RAT.Aristocrats, info.index)
	if player:getStorageValue(RAT.Mission) == 8 and Q.countMarks(player, RAT.Aristocrats) == 3 then
		player:setStorageValue(RAT.Mission, 9)
		Q.message(player, "All three aristocrats are defeated. The portal behind the throne is open for you.")
	end
end

victory:register()
