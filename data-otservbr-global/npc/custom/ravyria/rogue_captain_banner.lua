-- Waits for the players on the Onyx Massif. Quest "Banner's Return" (15.40). The outfit is an estimate.
local internalNpcName = "Rogue Captain Banner"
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
	lookBody = 101,
	lookLegs = 101,
	lookFeet = 115,
	lookAddons = 3,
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

local rings = { { "draining", 55236 }, { "rending", 55244 }, { "siphoning", 55242 }, { "warding", 55555 } }

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local mission = player:getStorageValue(BANNER.Mission)
	local playerId = player:getId()
	if mission < 4 then
		npcHandler:say("I do not know you. Go home while you can.", npc, creature)
		return true
	end

	local scheme = player:getStorageValue(BANNER.Scheme)
	if npcHandler:getTopic(playerId) == 10 then
		for _, ring in ipairs(rings) do
			if MsgContains(message, ring[1]) then
				if not player:addItem(ring[2], 1) then
					npcHandler:say("You need more room for it. Come back when you have it.", npc, creature)
				else
					player:setStorageValue(BANNER.Scheme, 2)
					npcHandler:say("Wear it in the Red Gullet. It sleeps everywhere else.", npc, creature)
				end
				npcHandler:setTopic(playerId, 0)
				return true
			end
		end
		npcHandler:say("Which ring do you want: {draining}, {rending}, {siphoning} or {warding}?", npc, creature)
		return true
	end

	if MsgContains(message, "strike") then
		if mission == 7 then
			npcHandler:say("It is done. My lancers can rest, and I can carry my own name again. I will never forget this!", npc, creature)
			player:setStorageValue(BANNER.Mission, 8)
			player:addAchievement("Enemy Mine")
			player:getPosition():sendMagicEffect(CONST_ME_HOLYDAMAGE)
		elseif mission == 8 then
			npcHandler:say("We struck, and we won.", npc, creature)
		else
			npcHandler:say("We strike together, or not at all. Boson hides in his citadel in the north of the {massif}.", npc, creature)
		end
	elseif MsgContains(message, "massif") then
		npcHandler:say("The whole mountain works for Boson. Break the ranks of his Builders, then look for a pedestal deep in the Red Gullet. If only I knew his whole {scheme}.", npc, creature)
	elseif MsgContains(message, "scheme") then
		if scheme >= 2 then
			npcHandler:say("I know everything I need, thanks to you.", npc, creature)
		elseif scheme < 1 then
			player:setStorageValue(BANNER.Scheme, 1)
			npcHandler:say("His people hid notes in the Darkfire Gorge: two in chests above the ground and one in a heap of ashes. Bring me all three and you get a ring of the Gullet.", npc, creature)
		elseif Q.countMarks(player, BANNER.SchemeClues) < 3 then
			npcHandler:say(string.format("You found %d of the 3 notes. Search the chests and the ashes of the gorge.", Q.countMarks(player, BANNER.SchemeClues)), npc, creature)
		else
			npcHandler:say("All three notes! Will you give them to me? ({yes})", npc, creature)
			npcHandler:setTopic(playerId, 1)
		end
	elseif MsgContains(message, "yes") and npcHandler:getTopic(playerId) == 1 then
		npcHandler:say("Now I understand him. Choose your ring: {draining}, {rending}, {siphoning} or {warding}?", npc, creature)
		npcHandler:setTopic(playerId, 10)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "There you are, |PLAYERNAME|. Are you ready to {strike}?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Keep your head down.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Keep your head down.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
