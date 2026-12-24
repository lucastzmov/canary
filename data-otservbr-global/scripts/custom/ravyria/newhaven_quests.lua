-- Newhaven: starter gear of the two bosses, Book of Wisdom and the remains of Arfan. The kills are counted in islands_kills.lua.
local NEWHAVEN = Storage.Quest.Ravyria.Newhaven

local BOOK_OF_WISDOM = 51977
local LEGION_HELMET = 3374

-- The gear drops only once for each character. The Corruptor follows TibiaWiki BR; the split of the Muglex Clan Chief is an estimate.
local gear = {
	["muglex clan chief"] = {
		storage = NEWHAVEN.ChiefGear,
		items = {
			[VOCATION.BASE_ID.KNIGHT] = { 3409, 3372 }, -- steel shield, brass legs
			[VOCATION.BASE_ID.PALADIN] = { 8095, 3003 }, -- ranger legs, rope
			[VOCATION.BASE_ID.SORCERER] = { 7992, 3059 }, -- mage hat, spellbook
			[VOCATION.BASE_ID.DRUID] = { 7992, 3059 }, -- mage hat, spellbook
			[VOCATION.BASE_ID.MONK] = { 3372, 3003 }, -- brass legs, rope
		},
	},
	["the corruptor"] = {
		storage = NEWHAVEN.CorruptorGear,
		items = {
			[VOCATION.BASE_ID.KNIGHT] = { 3359, 3285, 3375 }, -- brass armor, longsword, soldier helmet
			[VOCATION.BASE_ID.PALADIN] = { 3571, 51760 }, -- ranger's cloak, refined bow
			[VOCATION.BASE_ID.SORCERER] = { 3074, 7991 }, -- wand of vortex, magician's robe
			[VOCATION.BASE_ID.DRUID] = { 3066, 7991 }, -- snakebite rod, magician's robe
			[VOCATION.BASE_ID.MONK] = { 50195, 51119 }, -- harmony amulet, simple jo staff
		},
	},
}

local bossGear = EventCallback("RavyriaNewhavenBossGear")

function bossGear.monsterOnDropLoot(monster, corpse)
	local boss = monster and corpse and gear[monster:getName():lower()]
	if not boss then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if not player or player:getStorageValue(boss.storage) == 1 then
		return
	end
	local items = boss.items[player:getVocation():getBaseId()]
	if not items then
		return
	end
	player:setStorageValue(boss.storage, 1)
	for _, itemId in ipairs(items) do
		corpse:addItem(itemId, 1)
	end
end

bossGear:register()

local bookChest = Action()

function bookChest.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(NEWHAVEN.LostWisdom) ~= 1 or player:getItemCount(BOOK_OF_WISDOM) > 0 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		return true
	end
	if not player:addItem(BOOK_OF_WISDOM, 1, false) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a book of wisdom, but you have no room to take it.")
		return true
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a book of wisdom.")
	return true
end

bookChest:position(Position(32614, 32420, 7))
bookChest:position(Position(32595, 32433, 6))
bookChest:register()

local arfan = Action()

function arfan.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(NEWHAVEN.LegionHelmet) ~= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The remains of an adventurer who was not careful enough.")
		return true
	end
	if not player:addItem(LEGION_HELMET, 1, false) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a legion helmet, but you have no room to take it.")
		return true
	end
	player:setStorageValue(NEWHAVEN.LegionHelmet, 2)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found the remains of Arfan and take his legion helmet.")
	return true
end

arfan:position(Position(32579, 32445, 6))
arfan:register()
