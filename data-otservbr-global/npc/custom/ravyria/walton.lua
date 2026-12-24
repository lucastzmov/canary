-- Patient of the Hushwell Asylum: beginning and end of the quest "I Smell a Rat" (15.40).
local internalNpcName = "Walton"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 128,
	lookHead = 78,
	lookBody = 121,
	lookLegs = 121,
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
local RAT = Storage.Quest.Ravyria.SmellARat

-- Every answer leads to the next keyword
local story = {
	{ "listen", "They locked me away because I know the truth. It is all about the {rats}!" },
	{ "rats", "They are not simple vermin. They think, they plan, they hoard. Somebody has to {stop} them!" },
	{ "stop", "You would do that? Then you need to know about their {machinations}." },
	{ "machinations", "Every coin that rolls into a gutter ends in their paws. They wait for the day of {reckoning}." },
	{ "reckoning", "On that day they will own everything and we will own nothing. All of it is prepared in their {city}." },
	{ "city", "Yes, a whole city below Thais! The entrance is under a menhir in the sewers, but it is a {secret}." },
	{ "secret", "The doorkeeper only lets in who smells like a rat. You need the musk of a rat, a cave rat and a mutated rat. {Gorn} in Thais sells a special item to catch it. Then bathe in the dirtiest puddle of the sewers." },
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local mission = player:getStorageValue(RAT.Mission)
	if mission == 10 and (MsgContains(message, "rats") or MsgContains(message, "greedking")) then
		npcHandler:say("Their king of greed is gone? So I was right all along! Still... the food is good here, and nobody bites. I think I will stay.", npc, creature)
		player:setStorageValue(RAT.Mission, 11)
		return true
	elseif mission >= 1 then
		npcHandler:say(mission >= 10 and "They will think twice before they come up here now." or "Quiet! Get the musk of a rat, a cave rat and a mutated rat. {Gorn} in Thais sells what you need. Then look below the menhir in the sewers.", npc, creature)
		return true
	end

	local playerId = player:getId()
	local step = npcHandler:getTopic(playerId) + 1
	if story[step] and MsgContains(message, story[step][1]) then
		npcHandler:say(story[step][2], npc, creature)
		npcHandler:setTopic(playerId, step)
		if step == #story then
			npcHandler:setTopic(playerId, 0)
			if player:getLevel() < 150 then
				npcHandler:say("But look at you. They would eat you alive! Come back when you have reached level 150.", npc, creature)
				return true
			end
			Q.raise(player, RAT.Questline, 1)
			player:setStorageValue(RAT.Mission, 1)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Psst! Over here, |PLAYERNAME|. You have to {listen} to me!")
npcHandler:setMessage(MESSAGE_FAREWELL, "Do not trust the squeaking.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Do not trust the squeaking.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
