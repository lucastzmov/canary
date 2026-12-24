-- Newhaven: arrival of new characters, choice of the vocation, starter items, death and the ferry house door.
local NEWHAVEN = Storage.Quest.Ravyria.Newhaven
local NONE = VOCATION.ID.NONE

local QUIVER = 35562
local BACKPACK = 2854

local clothes = {
	{ 3355, 1, CONST_SLOT_HEAD }, -- leather helmet
	{ 3561, 1, CONST_SLOT_ARMOR }, -- jacket
	{ 3559, 1, CONST_SLOT_LEGS }, -- leather legs
	{ 3552, 1, CONST_SLOT_FEET }, -- leather boots
	{ 34017, 1, CONST_SLOT_AMMO }, -- lit torch
}

local starterItems = {
	[VOCATION.BASE_ID.SORCERER] = {
		equipment = {
			{ 21400, 1, CONST_SLOT_RIGHT }, -- spellbook of the novice
			{ 21348, 1, CONST_SLOT_LEFT }, -- the scorcher
		},
		manaPotions = 10,
		healthPotions = 2,
		runes = true,
	},
	[VOCATION.BASE_ID.DRUID] = {
		equipment = {
			{ 21400, 1, CONST_SLOT_RIGHT }, -- spellbook of the novice
			{ 21350, 1, CONST_SLOT_LEFT }, -- the chiller
		},
		manaPotions = 10,
		healthPotions = 2,
		runes = true,
	},
	[VOCATION.BASE_ID.PALADIN] = {
		equipment = {
			{ 3350, 1, CONST_SLOT_LEFT }, -- bow
			{ QUIVER, 1, CONST_SLOT_RIGHT },
		},
		manaPotions = 7,
		healthPotions = 5,
	},
	[VOCATION.BASE_ID.KNIGHT] = {
		equipment = {
			{ 3272, 1, CONST_SLOT_LEFT }, -- rapier
			{ 3412, 1, CONST_SLOT_RIGHT }, -- wooden shield
		},
		manaPotions = 2,
		healthPotions = 10,
	},
	[VOCATION.BASE_ID.MONK] = {
		equipment = {
			{ 50166, 1, CONST_SLOT_LEFT }, -- light jo staff
		},
		manaPotions = 5,
		healthPotions = 7,
	},
}

local function equip(player, entry)
	local id, count, slot = entry[1], entry[2], entry[3]
	if player:getSlotItem(slot) then
		return player:addItem(id, count)
	end
	return player:addItem(id, count, true, 1, slot)
end

local function giveStarterItems(player)
	local starter = starterItems[player:getVocation():getBaseId()]
	if not starter or player:getStorageValue(NEWHAVEN.StarterItems) == 1 then
		return
	end
	player:setStorageValue(NEWHAVEN.StarterItems, 1)

	for _, entry in ipairs(clothes) do
		equip(player, entry)
	end
	for _, entry in ipairs(starter.equipment) do
		local item = equip(player, entry)
		if item and entry[1] == QUIVER then
			item:addItem(21470, 100) -- simple arrow
			item:addItem(21470, 100)
		end
	end

	local backpack = player:getSlotItem(CONST_SLOT_BACKPACK) or player:addItem(BACKPACK, 1, true, 1, CONST_SLOT_BACKPACK)
	local container = backpack and backpack:isContainer() and backpack or player
	container:addItem(268, starter.manaPotions) -- mana potion
	container:addItem(266, starter.healthPotions) -- health potion
	container:addItem(3031, 50) -- gold coin
	container:addItem(3578, 1) -- fish
	if starter.runes then
		container:addItem(21352, 2) -- lightest missile rune
		container:addItem(21351, 2) -- light stone shower rune
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You received your starter equipment.")
end

-- Called by data/modules/scripts/ravyria/newhaven_vocation.lua with the vocation id of the client
function RavyriaIslands.chooseVocation(player, clientVocation)
	local vocationId = RavyriaIslands.clientVocations[clientVocation]
	if not vocationId or not RavyriaIslands.isNewcomer(player) then
		return false
	end

	player:setVocation(vocationId)
	player:setTown(Town(RavyriaIslands.towns.newhaven))
	player:setStorageValue(NEWHAVEN.HuntingHint, 1)
	giveStarterItems(player)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You are now %s. Talk to Gustavo and Viola in the village to start your journey.", player:getVocation():getDescription()))
	player:save()
	return true
end

-- Beginners do not lose items on Newhaven, like on Dawnport
local function updateDeathLoss(player)
	if RavyriaIslands.isInTown(player, RavyriaIslands.towns.newhaven) and player:getLevel() < RavyriaIslands.levelToLeaveNewhaven then
		player:unregisterEvent("DropLoot")
	end
end

local loginComplete = EventCallback("RavyriaNewhavenLoginComplete")

function loginComplete.playerOnLoginComplete(player)
	updateDeathLoss(player)
	-- closed the client before picking the vocation
	if RavyriaIslands.isNewcomer(player) and player:getStorageValue(NEWHAVEN.Questline) == 1 then
		RavyriaIslands.askVocation(player)
	end
end

loginComplete:register()

local advance = CreatureEvent("RavyriaNewhavenAdvance")

function advance.onAdvance(player, skill, oldLevel, newLevel)
	if skill == SKILL_LEVEL and oldLevel < RavyriaIslands.levelToLeaveNewhaven and newLevel >= RavyriaIslands.levelToLeaveNewhaven and RavyriaIslands.isInTown(player, RavyriaIslands.towns.newhaven) then
		player:registerEvent("DropLoot")
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You are ready to leave Newhaven. Anna in the ferry house takes you to Targuna.")
	end
	return true
end

advance:register()

-- scripts/creaturescripts/others/login.lua sends characters without premium whose town is not in its list to Thais. The two islands are
-- open to everyone, so their town is put aside just before that event ("PlayerLogin") and given back right after it: login events run in
-- alphabetical order.
local heldTowns = {}

local holdTown = CreatureEvent("PlayerLogRavyriaHoldTown")

function holdTown.onLogin(player)
	heldTowns[player:getId()] = nil
	local town = player:getTown()
	local townId = town and town:getId()
	if townId == RavyriaIslands.towns.newhaven or townId == RavyriaIslands.towns.targuna then
		heldTowns[player:getId()] = townId
		player:setTown(Town(TOWNS_LIST.THAIS))
	end
	return true
end

holdTown:register()

local restoreTown = CreatureEvent("PlayerLoginRavyriaRestoreTown")

function restoreTown.onLogin(player)
	local townId = heldTowns[player:getId()]
	heldTowns[player:getId()] = nil
	if townId then
		player:setTown(Town(townId))
	end
	player:registerEvent("RavyriaNewhavenAdvance")
	return true
end

restoreTown:register()

-- The magic forcefield of the islet leads to the village
local portal = MoveEvent()

function portal.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	player:teleportTo(RavyriaIslands.newhavenVillage)
	RavyriaIslands.newhavenVillage:sendMagicEffect(CONST_ME_TELEPORT)
	if player:getStorageValue(NEWHAVEN.Questline) ~= 1 then
		player:setStorageValue(NEWHAVEN.Questline, 1)
		player:addMapMark(Position(32554, 32507, 7), MAPMARK_BAG, "Avriel's Shop")
		player:addMapMark(Position(32571, 32507, 7), MAPMARK_STAR, "Viola - Spells")
		player:addMapMark(Position(32553, 32497, 7), MAPMARK_LOCK, "Ferry House")
		player:addMapMark(Position(32566, 32489, 7), MAPMARK_DOLLAR, "Bank")
		player:addMapMark(Position(32595, 32458, 7), MAPMARK_SWORD, "Corrupted Mines")
		player:addMapMark(Position(32526, 32430, 7), MAPMARK_SWORD, "Muglex Clan Camp")
	end
	if RavyriaIslands.isNewcomer(player) then
		RavyriaIslands.askVocation(player)
	end
	return true
end

portal:type("stepin")
portal:position(Position(32538, 32514, 7))
portal:register()

local ladder = MoveEvent()

function ladder.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	-- fromPosition is the ladder itself for a character that appears here
	player:teleportTo(fromPosition ~= position and fromPosition or RavyriaIslands.newhavenStart, true)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "I should not climb down again but rather venture forth.")
	return true
end

ladder:type("stepin")
ladder:position(Position(32533, 32513, 7))
ladder:register()

-- North gate of the village: how to fight with the vocation of the character
local gate = MoveEvent()

function gate.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	if RavyriaIslands.isNewcomer(player) then
		player:teleportTo(fromPosition, true)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Choose your vocation before you leave the village.")
		RavyriaIslands.askVocation(player)
	elseif player:getStorageValue(NEWHAVEN.HuntingHint) == 1 then
		player:setStorageValue(NEWHAVEN.HuntingHint, 0)
		local tutorial = RavyriaIslands.combatTutorials[player:getVocation():getBaseId()]
		if tutorial then
			player:sendTutorial(tutorial)
		end
	end
	return true
end

gate:type("stepin")
gate:position(Position(32561, 32485, 7))
gate:position(Position(32562, 32485, 7))
gate:register()

-- Sealed door of the ferry house
local door = Action()

function door.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local inside = player:getPosition().x <= fromPosition.x
	if not inside and player:getLevel() < RavyriaIslands.levelToLeaveNewhaven then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You need to be at least level %d to enter the ferry house.", RavyriaIslands.levelToLeaveNewhaven))
		return true
	end
	local destination = Position(fromPosition.x + (inside and 1 or -1), fromPosition.y, fromPosition.z)
	player:teleportTo(destination, true)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

door:position(Position(32556, 32497, 7))
door:position(Position(32556, 32498, 7))
door:register()

-- The new towns are not cities for the Lightbearer event nor for the reward of returning players
local towns = GlobalEvent("RavyriaIslandsTowns")

function towns.onStartup()
	for _, name in ipairs({ "Newhaven", "Targuna" }) do
		if Lightbearer and Lightbearer.config and Lightbearer.config.notCities then
			Lightbearer.config.notCities[name] = true
		end
		if Returner and Returner.beginnerTowns then
			Returner.beginnerTowns[name] = true
		end
	end
	return true
end

towns:register()
