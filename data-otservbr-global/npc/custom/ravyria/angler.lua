-- Boat between Bounac and the Onyx Massif (15.40). No quest requirement. On the Massif he also fishes for the Ash Jellyfish ("fish") and lends the
-- small boat to the island of the Ashen Beast ("haul"), for the quest "Banner's Return". ASSUMED: which island it is.
local internalNpcName = "Angler"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 129,
	lookHead = 58,
	lookBody = 86,
	lookLegs = 95,
	lookFeet = 114,
	lookAddons = 0,
	lookMount = 0,
}

npcConfig.flags = {
	floorchange = false,
}

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local onyxMassif = Position(34097, 32936, 6)
local bounac = Position(32344, 32462, 6)
local MAX_JELLYFISH = 2 -- alive at the same time
local fishingGround = { from = Position(34083, 32935, 7), to = Position(34089, 32938, 7) }
local jellyfish = {}

local function fish()
	local alive = {}
	for _, id in ipairs(jellyfish) do
		if Monster(id) then
			alive[#alive + 1] = id
		end
	end
	jellyfish = alive
	if #jellyfish >= MAX_JELLYFISH then
		return false
	end
	local position = RavyriaQuests1540.freeTile(fishingGround.from, fishingGround.to)
	local monster = position and Game.createMonster("Ash Jellyfish", position, true, true)
	if not monster then
		return false
	end
	jellyfish[#jellyfish + 1] = monster:getId()
	position:sendMagicEffect(CONST_ME_WATERSPLASH)
	return true
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local playerId = player:getId()
	local position = npc:getPosition()
	local onSmallIsland = position.x > 33000 and position.x < 34010
	local onIsland = position.x > 33000
	if MsgContains(message, "passage") then
		npcHandler:say(onSmallIsland and "Do you want to go back to the Onyx Massif?" or onIsland and "Do you want to go back to Bounac?" or "Do you want to go to the Onyx Massif?", npc, creature)
		npcHandler:setTopic(playerId, 1)
	elseif MsgContains(message, "yes") and npcHandler:getTopic(playerId) == 1 then
		local destination = onIsland and not onSmallIsland and bounac or onyxMassif
		npcHandler:setTopic(playerId, 0)
		npcHandler:removeInteraction(npc, creature)
		if player:isPzLocked() then
			npcHandler:say("First get rid of those blood stains!", npc, creature)
			return true
		end
		player:teleportTo(destination)
		destination:sendMagicEffect(CONST_ME_TELEPORT)
	elseif MsgContains(message, "no") and npcHandler:getTopic(playerId) > 0 then
		npcHandler:say("Then we stay and fish.", npc, creature)
		npcHandler:setTopic(playerId, 0)
	elseif onIsland and not onSmallIsland then
		if MsgContains(message, "fish") then
			npcHandler:say("Strange jellyfish live here, and some of them swallowed something that glows. Shall I pull one up? It will be angry.", npc, creature)
			npcHandler:setTopic(playerId, 2)
		elseif MsgContains(message, "yes") and npcHandler:getTopic(playerId) == 2 then
			npcHandler:setTopic(playerId, 0)
			npcHandler:say(fish() and "There it is, right on the shore!" or "One after the other. First take care of the ones on the shore.", npc, creature)
		elseif MsgContains(message, "haul") then
			player:kv():scoped("ravyria"):set("ashen-beast-boat", true)
			npcHandler:say("Something big lives on the island in the west. If you want to try your luck, take the small boat in the north of the harbour.", npc, creature)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Hello, |PLAYERNAME|. If you need a {passage}, just say so. On the Massif we can also talk about {fish} and my last {haul}.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Calm waters.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Calm waters.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
