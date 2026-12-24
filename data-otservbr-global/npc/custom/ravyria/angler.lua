-- Boat between Bounac and the Onyx Massif (15.40). No quest requirement.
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

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local playerId = player:getId()
	local onIsland = npc:getPosition().x > 33000
	if MsgContains(message, "passage") then
		npcHandler:say(onIsland and "Do you want to go back to Bounac?" or "Do you want to go to the Onyx Massif?", npc, creature)
		npcHandler:setTopic(playerId, 1)
	elseif MsgContains(message, "yes") and npcHandler:getTopic(playerId) == 1 then
		local destination = onIsland and bounac or onyxMassif
		npcHandler:setTopic(playerId, 0)
		npcHandler:removeInteraction(npc, creature)
		if player:isPzLocked() then
			npcHandler:say("First get rid of those blood stains!", npc, creature)
			return true
		end
		player:teleportTo(destination)
		destination:sendMagicEffect(CONST_ME_TELEPORT)
	elseif MsgContains(message, "no") and npcHandler:getTopic(playerId) == 1 then
		npcHandler:say("Then we stay and fish.", npc, creature)
		npcHandler:setTopic(playerId, 0)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Hello, |PLAYERNAME|. If you need a {passage}, just say so.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Calm waters.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Calm waters.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
