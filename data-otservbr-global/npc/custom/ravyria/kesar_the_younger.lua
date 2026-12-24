-- King of Bounac. He receives visitors at any time of the day. Quest "Banner's Return" (15.40). The outfit is an estimate.
local internalNpcName = "Kesar The Younger"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 332,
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
local BANNER = Storage.Quest.Ravyria.BannersReturn

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	if MsgContains(message, "banner") then
		if player:getStorageValue(BANNER.Mission) == 2 then
			npcHandler:say("I signed the verdict, and I regret it. There was a second report about that night. {Onfroi} kept it. Tell him that he may speak of Banner.", npc, creature)
			Q.bannerClue(player, 4, "The king allows Onfroi to speak about the culprit.")
		else
			npcHandler:say("I do not wish to speak about the captain.", npc, creature)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Welcome to Bounac, |PLAYERNAME|. Do you come because of {Banner}, like everybody these days?")
npcHandler:setMessage(MESSAGE_FAREWELL, "May the lion watch over you.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "May the lion watch over you.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
