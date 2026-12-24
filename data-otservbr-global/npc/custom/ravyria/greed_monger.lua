-- Raffle of Rattica (15.40): 30 Greed Marks for each attempt. The list of prizes is from TibiaWiki BR.
-- ASSUMED: the chances and the place of the NPC. The parts of the Ratmobile and of the rat outfit are left out: they need mounts and an outfit
-- that the server does not have.
local internalNpcName = "Greed Monger"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 1995,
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

local PRICE = 30

-- weight, item and amount, or the marks that are paid back
local prizes = {
	{ 180, marks = 0 },
	{ 160, marks = 5 },
	{ 120, marks = 15 },
	{ 80, marks = 30 },
	{ 10, marks = 125 },
	{ 4, marks = 250 },
	{ 50, item = 55634, count = 10 }, -- rat ears
	{ 50, item = 55635, count = 10 }, -- rat tail
	{ 50, item = 55632, count = 10 }, -- rat teeth
	{ 40, item = 55639, count = 5 }, -- virulent pustule
	{ 40, item = 55637, count = 5 }, -- greed gland
	{ 40, item = 55640, count = 5 }, -- almost a treasure
	{ 30, item = 55636 }, -- hoarder claw
	{ 25, item = 48252, count = 2 }, -- brigadeiro
	{ 25, item = 48255, count = 3 }, -- lime tart
	{ 25, item = 48544, count = 2 }, -- wad of fairy floss
	{ 20, item = 3048 }, -- might ring
	{ 20, item = 3081 }, -- stone skin amulet
	{ 15, item = 16114 }, -- prismatic ring
	{ 15, item = 17812 }, -- ratana
	{ 15, item = 3043, count = 2 }, -- crystal coin
	{ 12, item = 55642 }, -- pact of greed
	{ 12, item = 55641 }, -- rat family painting
	{ 10, item = 32626 }, -- amber
	{ 8, item = 55379 }, -- cheese of rot
	{ 8, item = 55380 }, -- cheese of pestilence
	{ 8, item = 55381 }, -- cheese of plague
	{ 6, item = 56178 }, -- stack of decorative cheese
	{ 6, item = 56179 }, -- decorative cheese
	{ 6, item = 56180 }, -- wedge of decorative cheese
	{ 6, item = 55382 }, -- wheel of cheese
	{ 3, item = 55643, count = 50 }, -- condensed greed
	{ 3, item = 55655 }, -- red rat
	{ 2, item = 56183 }, -- greed backpack
}

local totalWeight = 0
for _, prize in ipairs(prizes) do
	totalWeight = totalWeight + prize[1]
end

local achievements = { [100] = "Feeling Lucky", [500] = "Just One More" }

local function draw()
	local number = math.random(totalWeight)
	for _, prize in ipairs(prizes) do
		number = number - prize[1]
		if number <= 0 then
			return prize
		end
	end
	return prizes[1]
end

local function roll(npc, creature, player)
	if player:getFreeCapacity() < 20000 or player:getFreeBackpackSlots() < 1 then
		npcHandler:say("Make some room in your backpack and bring more strength. I do not carry the prizes home for you!", npc, creature)
		return
	end
	if not Q.greedMarks.take(player, PRICE) then
		npcHandler:say(string.format("No marks, no luck. You need %d Greed Marks.", PRICE), npc, creature)
		return
	end
	local rolls = Q.value(player, RAT.Rolls) + 1
	player:setStorageValue(RAT.Rolls, rolls)
	if achievements[rolls] then
		player:addAchievement(achievements[rolls])
	end

	local prize = draw()
	if prize.marks then
		if prize.marks > 0 then
			Q.greedMarks.add(player, prize.marks)
			npcHandler:say(string.format("You won %d Greed Marks! Another try? Your {luck} is turning!", prize.marks), npc, creature)
		else
			npcHandler:say("Nothing at all! What a pity. The next one will be the big win. Another try? Trust your {luck}!", npc, creature)
		end
		return
	end
	local amount = prize.count or 1
	player:addItem(prize.item, amount)
	npcHandler:say(string.format("You won %d %s! Another try? Trust your {luck}!", amount, ItemType(prize.item):getName()), npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local playerId = player:getId()
	if MsgContains(message, "raffle") then
		npcHandler:say(string.format("One attempt costs %d Greed Marks. You have %d. Do you want to try your {luck}?", PRICE, Q.greedMarks.get(player)), npc, creature)
		npcHandler:setTopic(playerId, 1)
	elseif MsgContains(message, "luck") or (MsgContains(message, "yes") and npcHandler:getTopic(playerId) == 1) then
		npcHandler:setTopic(playerId, 1)
		roll(npc, creature, player)
	elseif MsgContains(message, "no") and npcHandler:getTopic(playerId) == 1 then
		npcHandler:say("No risk, no riches.", npc, creature)
		npcHandler:setTopic(playerId, 0)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "Step closer, |PLAYERNAME|! Everybody wins something in my {raffle}. Well, almost everybody.")
npcHandler:setMessage(MESSAGE_FAREWELL, "Come back with more marks!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Come back with more marks!")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
