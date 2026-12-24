-- Hides under a house in Bounac. Quest "Banner's Return" (15.40). The outfit is an estimate.
local internalNpcName = "Incognito Captain Banner"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 139,
	lookHead = 95,
	lookBody = 38,
	lookLegs = 38,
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
	{ "join", "I lead the Green Lancers. Led. They marched into a trap, and now everybody says it was my fault. Do you believe me? ({yes})" },
	{ "yes", "Thank you. Somebody planned it. I need three things: a plan, a place and a name. Will you search for them? ({yes})" },
	{ "yes", "It is dangerous, and nobody will thank you. Are you sure? ({yes})" },
	{ "yes", "Then start with Lieutenant {Gaultier}. He survived, but his mind did not. He is in the Hushwell Asylum in the east of Mount Sternum." },
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local mission = player:getStorageValue(BANNER.Mission)
	if mission < 1 then
		npcHandler:say("Who let you in? Leave!", npc, creature)
		return true
	elseif mission == 2 then
		npcHandler:say(string.format("We know %d of 5 things. Talk to {Gaultier} in the Hushwell Asylum, look for the {plan} behind the cracked wall under Bounac, and for the {location} in the Bloodfire Gorge of the Isle of Ada. King Kesar and Onfroi may know the {name}.", Q.countMarks(player, BANNER.Clues)), npc, creature)
		return true
	elseif mission == 3 then
		if MsgContains(message, "join") or MsgContains(message, "boson") then
			npcHandler:say("Boson! He ate at our table. He sits in a citadel on the Onyx Massif, and that is where I am going. {Angler} hides a ship in the west of Bounac. We meet there!", npc, creature)
			player:setStorageValue(BANNER.Mission, 4)
		else
			npcHandler:say("You found something? Then tell me: may I {join} your hunt?", npc, creature)
		end
		return true
	elseif mission > 3 then
		npcHandler:say("What are you waiting for? {Angler} brings you to the Onyx Massif.", npc, creature)
		return true
	end

	local playerId = player:getId()
	local step = npcHandler:getTopic(playerId) + 1
	if story[step] and MsgContains(message, story[step][1]) then
		npcHandler:say(story[step][2], npc, creature)
		npcHandler:setTopic(playerId, step)
		if step == #story then
			npcHandler:setTopic(playerId, 0)
			player:setStorageValue(BANNER.Mission, 2)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Not so loud, |PLAYERNAME|! Did Onfroi send you to {join} me?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Nobody saw you, nobody saw me.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Nobody saw you, nobody saw me.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
