-- Boats to the hunts that Ravyria added. He also buys the creature products of 15.40.
local internalNpcName = "Captain Ravyr"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 151,
	lookHead = 115,
	lookBody = 114,
	lookLegs = 94,
	lookFeet = 95,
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

-- Travel
local function addTravelKeyword(keyword, cost, destination)
	local travelKeyword = keywordHandler:addKeyword({ keyword }, StdModule.say, { npcHandler = npcHandler, text = "Do you seek a passage to " .. keyword:titleCase() .. " for |TRAVELCOST|?", cost = cost })
	travelKeyword:addChildKeyword({ "yes" }, StdModule.travel, { npcHandler = npcHandler, premium = false, cost = cost, destination = destination })
	travelKeyword:addChildKeyword({ "no" }, StdModule.say, { npcHandler = npcHandler, text = "Maybe another time.", reset = true })
end

addTravelKeyword("podzilla", 200, Position(33861, 32011, 5))
addTravelKeyword("thalassara", 200, Position(34010, 32476, 6))
addTravelKeyword("isle of ada", 200, Position(33875, 32249, 7))
addTravelKeyword("onyx massif", 200, Position(34097, 32936, 6))
addTravelKeyword("rattica", 200, Position(32441, 32317, 10))
addTravelKeyword("targuna", 110, Position(31974, 31893, 6))

local where = "I sail to {Podzilla}, {Thalassara}, the {Isle of Ada}, the {Onyx Massif}, {Rattica} and {Targuna}. I also {trade} what the beasts of the Onyx Massif and Rattica leave behind."
keywordHandler:addKeyword({ "sail" }, StdModule.say, { npcHandler = npcHandler, text = where })
keywordHandler:addKeyword({ "passage" }, StdModule.say, { npcHandler = npcHandler, text = where })
keywordHandler:addKeyword({ "job" }, StdModule.say, { npcHandler = npcHandler, text = where })

npcConfig.shop = {
	{ itemName = "almost a treasure", clientId = 55640, sell = 1200 },
	{ itemName = "broken gullet lenses", clientId = 55336, sell = 3750 },
	{ itemName = "condensed greed", clientId = 55643, sell = 4000 },
	{ itemName = "eye of greed", clientId = 55644, sell = 600 },
	{ itemName = "greed gland", clientId = 55637, sell = 800 },
	{ itemName = "gullet moonstone splinter", clientId = 55337, sell = 3100 },
	{ itemName = "hoarder claw", clientId = 55636, sell = 600 },
	{ itemName = "miasmic pustule", clientId = 55638, sell = 400 },
	{ itemName = "pact of greed", clientId = 55642, sell = 8000 },
	{ itemName = "piece of red gullet metal", clientId = 55335, sell = 1600 },
	{ itemName = "rat ears", clientId = 55634, sell = 350 },
	{ itemName = "rat family painting", clientId = 55641, sell = 3500 },
	{ itemName = "rat tail", clientId = 55635, sell = 250 },
	{ itemName = "rat teeth", clientId = 55632, sell = 150 },
	{ itemName = "virulent pustule", clientId = 55639, sell = 1500 },
}
-- On sell npc shop message
npcType.onSellItem = function(npc, player, itemId, subtype, amount, ignore, name, totalCost)
	player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, name, totalCost))
end
-- On check npc shop message (look item)
npcType.onCheckItem = function(npc, player, clientId, subType) end

npcHandler:setMessage(MESSAGE_GREET, "Welcome, |PLAYERNAME|. Looking for a {passage} to the new hunting grounds?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Good hunting.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good hunting.")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Let me see what you brought back.")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
