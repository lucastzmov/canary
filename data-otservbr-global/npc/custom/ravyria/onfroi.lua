-- Old man in the castle of Bounac, beginning of the quest "Banner's Return" (15.40). He stays in one place by day and night. The outfit is an estimate.
local internalNpcName = "Onfroi"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 132,
	lookHead = 0,
	lookBody = 114,
	lookLegs = 114,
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

local Q = RavyriaQuests1540
local BANNER = Storage.Quest.Ravyria.BannersReturn

-- Every answer leads to the next keyword
local story = {
	{ "banner", "Ah, I mean the captain, not the cloth. The one who lost a whole company in one night. Do you want to help? ({yes})" },
	{ "yes", "Then you should know that not everybody believes in guilt here. Somebody wrote me a {letter}." },
	{ "letter", "It came without a name, but I know the handwriting. Will you take the key that was in it? ({yes})" },
	{ "yes", "Here. It opens a cellar in the south of Bounac. Tell nobody." },
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local mission = player:getStorageValue(BANNER.Mission)
	if mission >= 1 then
		local clues = Q.value(player, BANNER.Clues)
		if mission == 2 and MsgContains(message, "banner") and bit.band(clues, 8) ~= 0 then
			npcHandler:say("So the king remembers that night, too. Then I may speak the name at last: {Boson}. He was one of us, before the onyx took his heart.", npc, creature)
			Q.bannerClue(player, 5, "You found out the name of the culprit: Boson.")
		else
			npcHandler:say(mission == 1 and "The hideout is below a house here in Bounac. Be discreet." or "Speak with the young king first. I will not say a name without his consent.", npc, creature)
		end
		return true
	end

	local playerId = player:getId()
	local step = npcHandler:getTopic(playerId) + 1
	if story[step] and MsgContains(message, story[step][1]) then
		npcHandler:say(story[step][2], npc, creature)
		npcHandler:setTopic(playerId, step)
		if step == #story then
			npcHandler:setTopic(playerId, 0)
			if player:getLevel() < 700 then
				npcHandler:say("No, wait. You are not ready for what lies behind this. Come back when you have reached level 700.", npc, creature)
				return true
			end
			Q.raise(player, BANNER.Questline, 1)
			player:setStorageValue(BANNER.Mission, 1)
			Q.message(player, "You received the key to a hideout in Bounac.")
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Good day, |PLAYERNAME|. My eyes are weak, but I still see a {banner} on every wall.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Mind the stairs.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Mind the stairs.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
