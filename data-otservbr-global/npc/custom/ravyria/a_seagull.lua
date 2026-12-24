local internalNpcName = "A Seagull"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 3

npcConfig.outfit = {
	lookType = 223,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
}

npcConfig.voices = {
	interval = 10000,
	chance = 50,
	{ text = "*squawk*" },
	{ text = "*screech*" },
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

-- Rookgaard destination
local ROOKGAARD_DESTINATION = Position(32097, 32219, 7)

local TOPIC_WISH = 1
local TOPIC_CONFIRM = 2

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local topic = npcHandler:getTopic(playerId)
	if MsgContains(message, "rookgaard") then
		if player:getVocation():getId() ~= VOCATION.ID.NONE then
			npcHandler:say("Squawk! That isle is only for those who did not choose a vocation yet.", npc, creature)
			npcHandler:setTopic(playerId, 0)
			return true
		end
		npcHandler:say("Squawk! Long time I visited that isle. Why do you ask? Do you wish to go there?", npc, creature)
		npcHandler:setTopic(playerId, TOPIC_WISH)
	elseif topic == TOPIC_WISH and MsgContains(message, "yes") then
		npcHandler:say("Careful, it's a one-way ticket! Squawk! You can never come back here if you leave now! Are you {sure} you want to go to Rookgaard?", npc, creature)
		npcHandler:setTopic(playerId, TOPIC_CONFIRM)
	elseif topic == TOPIC_CONFIRM and (MsgContains(message, "sure") or MsgContains(message, "yes")) then
		npcHandler:say("Squawk! Then so be it.", npc, creature)
		npcHandler:setTopic(playerId, 0)
		player:setTown(Town(TOWNS_LIST.ROOKGAARD))
		player:teleportTo(ROOKGAARD_DESTINATION)
		ROOKGAARD_DESTINATION:sendMagicEffect(CONST_ME_TELEPORT)
	elseif topic > 0 and MsgContains(message, "no") then
		npcHandler:say("Squawk! Wise decision perhaps.", npc, creature)
		npcHandler:setTopic(playerId, 0)
	end
	return true
end

npcHandler:setMessage(MESSAGE_GREET, "Squawk!")
npcHandler:setMessage(MESSAGE_FAREWELL, "*screech*")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Squawk!")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
