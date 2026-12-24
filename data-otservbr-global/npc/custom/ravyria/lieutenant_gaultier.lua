-- Patient of the Hushwell Asylum. Quest "Banner's Return" (15.40). The outfit is an estimate.
local internalNpcName = "Lieutenant Gaultier"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 131,
	lookHead = 78,
	lookBody = 82,
	lookLegs = 82,
	lookFeet = 115,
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

local Q = RavyriaQuests1540
local BANNER = Storage.Quest.Ravyria.BannersReturn

-- Every answer leads to the next keyword
local story = {
	{ "yes", "A friend. They all said that. Do you smell the fire? ({no})" },
	{ "no", "No fire. Good. Are the lancers behind you? ({no})" },
	{ "no", "No. They are gone, all of them. But the captain lives? ({yes})" },
	{ "yes", "She lives! Then she must know what I saw. Will you tell her? ({yes})" },
	{ "yes", "Below Bounac there is a wall with cracks, and they brewed something behind it. And they spoke of a place that is written on a stone in the red gorge of Ada. Tell her!" },
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if player:getStorageValue(BANNER.Mission) ~= 2 or bit.band(Q.value(player, BANNER.Clues), 1) ~= 0 then
		npcHandler:say("The wall... the wall has cracks...", npc, creature)
		return true
	end

	local playerId = player:getId()
	local step = npcHandler:getTopic(playerId) + 1
	if story[step] and MsgContains(message, story[step][1]) then
		npcHandler:say(story[step][2], npc, creature)
		npcHandler:setTopic(playerId, step)
		if step == #story then
			npcHandler:setTopic(playerId, 0)
			Q.bannerClue(player, 1, "Gaultier remembers a cracked wall under Bounac, and an inscription in the red gorge on the Isle of Ada.")
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Halt! Friend? Say {yes} or {no}!")
npcHandler:setMessage(MESSAGE_FAREWELL, "Hold the line!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Hold the line!")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
