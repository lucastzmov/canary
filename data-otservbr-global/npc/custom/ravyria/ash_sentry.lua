-- Guardian of the ashen temple on the Onyx Massif, quest "Banner's Return" (15.40). Its offers and prices in Blood Cinders are in the data of the
-- client. They are sold in the conversation, because Blood Cinders are no item that the trade window could use. The outfit is an estimate.
local internalNpcName = "Ash Sentry"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 491,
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

-- The longer names come before the names that they contain
local offers = {
	{ id = 55246, keyword = "volcanic charge", price = 500 },
	{ id = 55251, keyword = "dark shackles", price = 500 },
	{ id = 55236, keyword = "draining ring", price = 3500 },
	{ id = 55242, keyword = "siphoning ring", price = 3500 },
	{ id = 55555, keyword = "warding ring", price = 3500 },
	{ id = 55244, keyword = "rending ring", price = 5000 },
	{ id = 55411, keyword = "corrupted moonstone", price = 15 },
	{ id = 55340, keyword = "blood onyx core", price = 250 },
	{ id = 55339, keyword = "blood onyx", price = 50 },
	{ id = 55338, keyword = "omega seal", price = 50 },
	{ id = 55412, keyword = "onyx turmaline", price = 60 },
	{ id = 55554, keyword = "black flag", price = 25000 },
	{ id = 55549, keyword = "weapon rack", price = 25000 },
	{ id = 55550, keyword = "sepulture", price = 40000 },
	{ id = 55551, keyword = "chess piece", price = 40000 },
	{ id = 55552, keyword = "incandescent anvil", price = 40000 },
	{ id = 55553, keyword = "glove", price = 100000 },
	{ id = 55775, keyword = "arms seal", price = 120000 },
}

local orders = {} -- by player id

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local playerId = player:getId()
	local mission = player:getStorageValue(BANNER.Mission)
	local orbs = Q.value(player, BANNER.Orbs)
	if MsgContains(message, "behest") then
		if mission < 4 then
			npcHandler:say("THE MOUNTAIN DOES NOT KNOW YOU.", npc, creature)
		elseif orbs % 4 ~= 3 then
			npcHandler:say("WATER AND FIRE ARE MISSING. PLACE THEIR {ORBS} ON THE PEDESTALS.", npc, creature)
		elseif mission == 4 then
			npcHandler:say("WATER SLEEPS. FIRE WAKES. THE TEMPLE IS OPEN. NOW BREAK THE ONES WHO BUILD!", npc, creature)
			player:setStorageValue(BANNER.Mission, 5)
			npc:getPosition():sendMagicEffect(CONST_ME_FIREAREA)
			if Q.value(player, BANNER.Builders) >= 25 then
				player:setStorageValue(BANNER.Mission, 6)
			end
		else
			npcHandler:say("THE TEMPLE IS OPEN.", npc, creature)
		end
		return true
	elseif MsgContains(message, "orb") then
		npcHandler:say(string.format("FOUR ORBS FOR FOUR PEDESTALS: WATER, FIRE, WIND AND EARTH. YOU PLACED %d. WITH ALL FOUR I {TRADE}.", Q.countMarks(player, BANNER.Orbs)), npc, creature)
		return true
	elseif orbs ~= 15 then
		if MsgContains(message, "trade") then
			npcHandler:say("NO TRADE BEFORE ALL FOUR {ORBS} ARE IN THEIR PLACE.", npc, creature)
		end
		return true
	end

	if MsgContains(message, "trade") then
		local list = {}
		for _, offer in ipairs(offers) do
			list[#list + 1] = string.format("{%s} (%d)", offer.keyword, offer.price)
		end
		npcHandler:say(string.format("YOU CARRY %d BLOOD CINDERS. I GIVE: %s. SAY WHAT YOU WANT, WITH A NUMBER IF YOU WANT MORE THAN ONE.", Q.bloodCinders.get(player), table.concat(list, ", ")), npc, creature)
		return true
	end

	local order = orders[playerId]
	if order and MsgContains(message, "yes") then
		orders[playerId] = nil
		local cost = order.offer.price * order.amount
		local weight = ItemType(order.offer.id):getWeight(order.amount)
		if Q.bloodCinders.get(player) < cost then
			npcHandler:say("NOT ENOUGH CINDERS.", npc, creature)
		elseif player:getFreeCapacity() < weight or player:getFreeBackpackSlots() < (ItemType(order.offer.id):isStackable() and 1 or order.amount) then
			npcHandler:say("YOU CANNOT CARRY IT.", npc, creature)
		else
			Q.bloodCinders.take(player, cost)
			player:addItem(order.offer.id, order.amount)
			npcHandler:say(string.format("TAKE IT. %d CINDERS ARE LEFT.", Q.bloodCinders.get(player)), npc, creature)
		end
		return true
	end
	orders[playerId] = nil
	for _, offer in ipairs(offers) do
		if MsgContains(message, offer.keyword) then
			local amount = math.min(math.max(tonumber(message:match("%d+")) or 1, 1), 100)
			orders[playerId] = { offer = offer, amount = amount }
			npcHandler:say(string.format("%d X %s FOR %d BLOOD CINDERS? ({YES})", amount, offer.keyword:upper(), offer.price * amount), npc, creature)
			return true
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_GREET, "STRANGER |PLAYERNAME|. THE TEMPLE SLEEPS. DO YOU ASK FOR MY {BEHEST}, FOR THE {ORBS} OR FOR A {TRADE}?")
npcHandler:setMessage(MESSAGE_FAREWELL, "ASH TO ASH.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "ASH TO ASH.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
