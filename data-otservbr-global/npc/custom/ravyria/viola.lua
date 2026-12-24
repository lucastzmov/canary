local internalNpcName = "Viola"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 138,
	lookHead = 95,
	lookBody = 109,
	lookLegs = 94,
	lookFeet = 116,
	lookAddons = 0,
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

-- Keywords about NPCs and places
keywordHandler:addKeyword({ "name" }, StdModule.say, { npcHandler = npcHandler, text = "My name is Viola, I am the spelltrainer here in Newhaven. So if you're interested in new spells, let me know." })
keywordHandler:addKeyword({ "job" }, StdModule.say, { npcHandler = npcHandler, text = "Due to my knowledge in multiple different fields, I became a trainer for all vocations, teaching them some new spells." })
keywordHandler:addKeyword({ "newhaven", "island" }, StdModule.say, { npcHandler = npcHandler, text = "Our little island once had a strong economy based on the mines. Lots of workers came from overseas to work here. I still remember that beautiful harbour we had here, good old times." })
keywordHandler:addKeyword({ "mainland" }, StdModule.say, { npcHandler = npcHandler, text = "The mainland with its capital Thais." })
keywordHandler:addKeyword({ "thais" }, StdModule.say, { npcHandler = npcHandler, text = "A good friend of mine used to live there, such a beautiful city. I always enjoyed my stay at Kingsday tho', can't recommend it enough." })
keywordHandler:addKeyword({ "king" }, StdModule.say, { npcHandler = npcHandler, text = "The king's castle is in Thais, make sure to visit it someday." })
keywordHandler:addKeyword({ "avriel" }, StdModule.say, { npcHandler = npcHandler, text = "Avriel takes care of our little shop just west from my house. When you're looking for supplies or want to sell stuff, you should talk to him." })
keywordHandler:addKeyword({ "anna" }, StdModule.say, { npcHandler = npcHandler, text = "Anna always enjoyed the thrill of the open sea. She often supplies Avriels shop with goods for all of us. Then you're ready to leave I suggest talking to her." })
keywordHandler:addKeyword({ "flavius" }, StdModule.say, { npcHandler = npcHandler, text = "Flavius is the banker on our island. When you need any financial advice, you will find him just north of my house." })
keywordHandler:addKeyword({ "gustavo" }, StdModule.say, { npcHandler = npcHandler, text = "Ahh, yes my dearest Gustavo. He's the guard of our little village protecting us from the muglex. If you're interested in helping, you should talk to him." })
keywordHandler:addKeyword({ "tim" }, StdModule.say, { npcHandler = npcHandler, text = "He once visited over from Thais, I heard Gustavo and him are are good friends." })
keywordHandler:addKeyword({ "shop" }, StdModule.say, { npcHandler = npcHandler, text = "You can find the shop just west of here. Avriel will get you going with everything you need." })
keywordHandler:addKeyword({ "bank" }, StdModule.say, { npcHandler = npcHandler, text = "The bank can be found just north of us. Flavius will take care of all your financial needs." })
keywordHandler:addKeyword({ "guard" }, StdModule.say, { npcHandler = npcHandler, text = "Gustavo serves as our guard, keeping us safe from the northern part of the island. It can get pretty dangerous there, take care if you ever find yourself there." })
keywordHandler:addKeyword({ "danger" }, StdModule.say, { npcHandler = npcHandler, text = "Those muglex have been terrorising our little village for a while now, maybe you could talk to Gustavo. I bet he knows more about them." })
keywordHandler:addKeyword({ "muglex" }, StdModule.say, { npcHandler = npcHandler, text = "These little green goblins once arrived with ships, ever since our village has been under constant attack. Fortunately the wooden walls and Gustavo are keeping the danger out." })
keywordHandler:addKeyword({ "mines" }, StdModule.say, { npcHandler = npcHandler, text = "These mines were once a thriving force for workers and investors alike, ever since the last ores have been mined, these trenches have been abandoned for good." })

npcHandler:setMessage(MESSAGE_GREET, "Welcome |PLAYERNAME|! Are you here to {learn} new wisdom or do you have time for a {mission}?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Goodbye and take care.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Goodbye and take care.")

local NEWHAVEN = Storage.Quest.Ravyria.Newhaven
local BOOK_OF_WISDOM = 51977
local SCARF = 3572
local PLATINUM_COIN = 3035
local EXPERIENCE = 800

local TOPIC_MISSION = 1

-- Spells of this server come with the level, so she only tells the first ones of each vocation
local firstSpells = {
	[VOCATION.BASE_ID.KNIGHT] = "'Bruise Bane' (exura infir ico)",
	[VOCATION.BASE_ID.PALADIN] = "'Magic Patch' (exura infir) and 'Arrow Call' (exevo infir con)",
	[VOCATION.BASE_ID.SORCERER] = "'Magic Patch' (exura infir)",
	[VOCATION.BASE_ID.DRUID] = "'Magic Patch' (exura infir) and 'Chill Out' (exevo infir frigo hur)",
	[VOCATION.BASE_ID.MONK] = "'Magic Patch' (exura infir)",
}

local function talkAboutBook(npc, creature, player)
	local mission = player:getStorageValue(NEWHAVEN.LostWisdom)
	if mission == 2 then
		npcHandler:say("You have already helped me recover my book. Thank you again for your kindness! If you want to hear the latest {news}, just ask.", npc, creature)
		return
	end
	if mission ~= 1 then
		npcHandler:say("Oh, I'm so glad you asked! A ghost took my precious Book of Wisdom into the {mines} to the northeast of the island. Would you be so kind as to retrieve it for me?", npc, creature)
		npcHandler:setTopic(player:getId(), TOPIC_MISSION)
		return
	end
	if not player:removeItem(BOOK_OF_WISDOM, 1) then
		npcHandler:say("Have you found my Book of Wisdom yet? It should be in a chest somewhere in the mines to the northeast. Be careful of the corrupted creatures down there!", npc, creature)
		return
	end
	player:setStorageValue(NEWHAVEN.LostWisdom, 2)
	-- the scarf is worn as an amulet: who already has one gets a coin instead
	player:addItem(player:getSlotItem(CONST_SLOT_NECKLACE) and PLATINUM_COIN or SCARF, 1)
	player:addExperience(EXPERIENCE, true)
	npcHandler:say("You found my Book of Wisdom! Oh, thank you so much! Please, take this as a token of my gratitude.", npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if MsgContains(message, "mission") or MsgContains(message, "quest") or MsgContains(message, "task") or MsgContains(message, "book") then
		talkAboutBook(npc, creature, player)
	elseif MsgContains(message, "news") then
		local helmet = player:getStorageValue(NEWHAVEN.LegionHelmet)
		if helmet == 2 then
			npcHandler:say("So Arfan has found his peace. Wear his helmet with pride.", npc, creature)
		elseif player:getStorageValue(NEWHAVEN.LostWisdom) ~= 2 or player:getStorageValue(NEWHAVEN.ProtectTheVillage) ~= 2 then
			npcHandler:say("I can't think about anything but my lost book and those goblins at the moment.", npc, creature)
		else
			npcHandler:say({
				"Have you heard of Arfan? He was a legionnaire who wanted to free the mines from the corruption all by himself. He never came back.",
				"He was last seen on the stairs in the north of the mines, which lead to the upper tunnels. If you find him, he will not need his {helmet} anymore.",
			}, npc, creature)
			RavyriaIslands.raiseStorage(player, NEWHAVEN.LegionHelmet, 1)
		end
	elseif MsgContains(message, "learn") or MsgContains(message, "spell") or MsgContains(message, "spells") then
		local spells = firstSpells[player:getVocation():getBaseId()]
		if spells then
			npcHandler:say("You don't need to pay for wisdom here: every spell opens itself to you once you reach its level. As a " .. player:getVocation():getName():lower() .. " you can already cast " .. spells .. ". Look into your spellbook for the others.", npc, creature)
		else
			npcHandler:say("Choose your vocation first, then we can talk about spells.", npc, creature)
		end
	elseif npcHandler:getTopic(playerId) == TOPIC_MISSION then
		npcHandler:setTopic(playerId, 0)
		if MsgContains(message, "yes") then
			player:setStorageValue(NEWHAVEN.LostWisdom, 1)
			npcHandler:say("Thank you so much! The book should be in a chest somewhere inside the mines. Please be careful, there are dangerous creatures down there.", npc, creature)
		elseif MsgContains(message, "no") then
			npcHandler:say("Oh, that's a shame. Please come back if you change your mind. That book is very important to me.", npc, creature)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
