-- Scholar of the rats in Rattica, quest "I Smell a Rat" (15.40).
local internalNpcName = "Paratcelsus"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 1994,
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
	{ "parley", "Civilised manners, at last. You carry all the pieces of the Ratvice? Then you should hear the {story} behind it." },
	{ "story", "We were not always greedy. We had a wise {king}, and he taught us to share." },
	{ "king", "Socrates. He was the friend of everyone, until his own {nobles} betrayed him." },
	{ "nobles", "They made a pact with the greed itself. It gave them power and a new lord, and it turned the king into {stone}." },
	{ "stone", "He still stands in his palace in Ratlantis, below the water. I brewed a {potion} that should free him." },
	{ "potion", "My Ratstorative Potion. Take the red one from my desk. The portal to Ratlantis only works when all four {valves} are closed at once." },
	{ "valves", "Two of them are on this floor and two on the lower one. Each one stays closed for about four minutes, so hurry! The portal is in the north-west of the lower floor." },
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local mission = player:getStorageValue(RAT.Mission)
	if mission < 5 then
		npcHandler:say("A human who smells like us? Curious. Collect the pieces of the Ratvice that lie around in our city, then we may talk.", npc, creature)
		return true
	elseif mission > 5 then
		npcHandler:say(mission == 6 and "Close the four valves at the same time, go to Ratlantis and pour the potion over the king!" or "You brought our king back. I will write your name into the great book.", npc, creature)
		return true
	end

	local playerId = player:getId()
	local step = npcHandler:getTopic(playerId) + 1
	if story[step] and MsgContains(message, story[step][1]) then
		npcHandler:say(story[step][2], npc, creature)
		npcHandler:setTopic(playerId, step)
		if step == #story then
			npcHandler:setTopic(playerId, 0)
			player:setStorageValue(RAT.Mission, 6)
			Q.message(player, "You took the red potion from the desk of Paratcelsus.")
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Do not touch the glass, |PLAYERNAME|! Did you come for a {parley}?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Mind the flasks.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Mind the flasks.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
