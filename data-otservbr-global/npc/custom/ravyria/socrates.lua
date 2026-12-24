-- King of the rats, quest "I Smell a Rat" (15.40).
local internalNpcName = "Socrates"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 1996,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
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
local RAT = Storage.Quest.Ravyria.SmellARat

-- Every answer leads to the next keyword
local story = {
	{ "right", "Then I owe you my life. While I was stone I heard everything: the feasts, the lies and the {war}." },
	{ "war", "They want to take the world above, coin by coin. All of it because of the {greed}." },
	{ "greed", "It sits on my throne and wears a crown. While it rules, I cannot {return}." },
	{ "return", "Only a noble rat may enter its temple. There is one way to help you: you are still {standing}." },
	{ "standing", "A noble has to receive the title from the king. So please, {kneel}." },
	{ "kneel", "I name you a noble of Rattica! The blue portal in the north-east of the city will accept you. Defeat Ratasha, Rathilda and Rathena, and then their lord." },
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if player:getStorageValue(RAT.Mission) ~= 7 then
		npcHandler:say(player:getStorageValue(RAT.Mission) >= 8 and "Rise, noble friend. The blue portal in the north-east of Rattica leads to those who betrayed me." or "Leave me alone with my thoughts.", npc, creature)
		return true
	end

	local playerId = player:getId()
	local step = npcHandler:getTopic(playerId) + 1
	if story[step] and MsgContains(message, story[step][1]) then
		npcHandler:say(story[step][2], npc, creature)
		npcHandler:setTopic(playerId, step)
		if step == #story then
			npcHandler:setTopic(playerId, 0)
			player:setStorageValue(RAT.Mission, 8)
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
			Q.message(player, "You are a noble of the rats now.")
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "I can move! Was it you who set this {right}, |PLAYERNAME|?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Share what you have.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Share what you have.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
