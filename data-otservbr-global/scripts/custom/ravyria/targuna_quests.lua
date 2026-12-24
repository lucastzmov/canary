-- Targuna: arrival, Matilda, portals, chests and the finds of the three quests. The kills are counted in islands_kills.lua.
local TARGUNA = Storage.Quest.Ravyria.Targuna

local function stepIn(positions, callback)
	local movement = MoveEvent()

	function movement.onStepIn(creature, item, position, fromPosition)
		local player = creature:getPlayer()
		if player then
			callback(player, position, fromPosition)
		end
		return true
	end

	movement:type("stepin")
	for _, position in ipairs(positions) do
		movement:position(position)
	end
	movement:register()
end

local function use(positions, callback)
	local action = Action()

	function action.onUse(player, item, fromPosition, target, toPosition, isHotkey)
		callback(player, fromPosition)
		return true
	end

	for _, position in ipairs(positions) do
		action:position(position)
	end
	action:register()
end

local function send(player, destination)
	player:teleportTo(destination)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
end

local function goBack(player, fromPosition, message)
	player:teleportTo(fromPosition, true)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, message)
end

-- Way from the beach to the temple: "Welcome to Tibia" window and the first quest steps
stepIn({
	Position(31936, 31927, 7),
	Position(31936, 31926, 7),
	Position(31937, 31926, 7),
	Position(31938, 31926, 7),
	Position(31939, 31926, 7),
	Position(31940, 31926, 7),
	Position(31940, 31927, 7),
	Position(31940, 31928, 7),
	Position(31940, 31929, 7),
}, function(player)
	if player:getStorageValue(TARGUNA.Arrival) == 1 then
		return
	end
	player:setStorageValue(TARGUNA.Arrival, 1)
	player:sendTutorial(13)
	for _, storage in ipairs({ TARGUNA.Questline, TARGUNA.AncientEnemy, TARGUNA.DailyReward, TARGUNA.DepositGold, TARGUNA.WithdrawGold, TARGUNA.StashItem, TARGUNA.TakeFromStash }) do
		RavyriaIslands.raiseStorage(player, storage, 1)
	end
end)

-- Matilda, the turtle between Targuna and Aragonia
stepIn({ Position(31924, 31904, 7) }, function(player, position, fromPosition)
	if player:getStorageValue(TARGUNA.Treasure) < 1 then
		goBack(player, fromPosition, "You should speak to Sterling before riding Matilda to Aragonia.")
		return
	end
	send(player, Position(33479, 32734, 7))
	if player:getStorageValue(TARGUNA.Treasure) == 1 then
		player:setStorageValue(TARGUNA.Treasure, 2)
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Matilda carries you across the sea to Aragonia. Defeat the pirates and rescue the turtle eggs!")
end)

stepIn({ Position(33478, 32729, 7) }, function(player)
	send(player, Position(31925, 31907, 7))
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Matilda carries you back across the sea to Targuna.")
end)

-- Nests of Aragonia. Each one counts once for each character, so they stay on the map for the others.
local EGGS_REQUIRED = 10
local nests = {
	Position(33485, 32695, 8),
	Position(33490, 32692, 8),
	Position(33515, 32691, 8),
	Position(33518, 32690, 7),
	Position(33508, 32695, 8),
	Position(33507, 32703, 7),
	Position(33522, 32695, 8),
	Position(33520, 32696, 7),
	Position(33481, 32704, 8),
	Position(33482, 32711, 8),
	Position(33495, 32709, 7),
	Position(33494, 32711, 8),
	Position(33494, 32717, 7),
	Position(33511, 32710, 8),
	Position(33512, 32709, 7),
	Position(33513, 32710, 7),
	Position(33510, 32716, 7),
	Position(33520, 32707, 8),
	Position(33528, 32707, 8),
	Position(33534, 32710, 7),
	Position(33527, 32718, 7),
	Position(33534, 32718, 7),
	Position(33532, 32719, 8),
	Position(33482, 32729, 7),
	Position(33481, 32732, 7),
	Position(33489, 32721, 7),
	Position(33496, 32722, 8),
	Position(33495, 32727, 7),
	Position(33493, 32726, 8),
	Position(33516, 32721, 7),
	Position(33512, 32734, 7),
	Position(33527, 32727, 8),
	Position(33530, 32732, 7),
	Position(33532, 32735, 8),
	Position(33533, 32732, 8),
	Position(33534, 32737, 7),
	Position(33521, 32741, 7),
	Position(33537, 32696, 8),
	Position(33543, 32698, 8),
	Position(33550, 32710, 7),
	Position(33552, 32710, 7),
	Position(33541, 32722, 7),
	Position(33543, 32727, 7),
	Position(33537, 32729, 8),
	Position(33541, 32731, 8),
	Position(33547, 32731, 8),
}

use(nests, function(player, position)
	if player:getStorageValue(TARGUNA.Treasure) ~= 2 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "These are the eggs of the turtles of Aragonia. You should leave them alone.")
		return
	end
	local eggs = math.max(player:getStorageValue(TARGUNA.Eggs), 0)
	if eggs >= EGGS_REQUIRED then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already rescued enough turtle eggs. Tell Morla about it!")
		return
	end
	local rescued = player:kv():scoped("ravyria-turtle-eggs")
	local key = string.format("%d-%d-%d", position.x, position.y, position.z)
	if rescued:get(key) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already rescued the eggs of this nest.")
		return
	end
	rescued:set(key, true)
	player:setStorageValue(TARGUNA.Eggs, eggs + 1)
	position:sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You rescued a turtle egg. (%d/%d)", eggs + 1, EGGS_REQUIRED))
end)

-- Treasure cave under the spot that Sterling marks on the map; a shovel opens the way
local ADVENTURER_BACKPACK = 53074

use({ Position(31944, 31924, 8) }, function(player, position)
	local mission = player:getStorageValue(TARGUNA.Treasure)
	if mission >= 5 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
		return
	end
	if mission < 4 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "It's locked tight. Sterling must mark the spot on your map before you can claim this treasure.")
		return
	end
	if not player:addItem(ADVENTURER_BACKPACK, 1, false) then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found an adventurer backpack, but you have no room to take it.")
		return
	end
	player:setStorageValue(TARGUNA.Treasure, 5)
	player:addExperience(3000, true)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found an adventurer backpack.")
	position:sendMagicEffect(CONST_ME_GIFT_WRAPS)
end)

-- Hidden Lizard Temple: two chests and the way out behind the commander
local function chest(position, storage, itemId, count, charges, name)
	use({ position }, function(player)
		if player:getStorageValue(storage) == 1 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is empty.")
			return
		end
		if not player:addItem(itemId, count, false, charges) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You have found %s, but you have no room to take it.", name))
			return
		end
		player:setStorageValue(storage, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You have found %s.", name))
	end)
end

chest(Position(31950, 31862, 8), TARGUNA.ManaPotionsChest, 268, 5, 1, "5 mana potions")
chest(Position(31909, 31908, 9), TARGUNA.SilverAmuletChest, 3054, 1, 200, "a silver amulet")

stepIn({ Position(31941, 31928, 9) }, function(player)
	send(player, Position(31935, 31861, 7))
end)

-- Emiliana's portal and the Crimson Court
stepIn({ Position(31962, 31897, 5) }, function(player, position, fromPosition)
	if player:getStorageValue(TARGUNA.BurningHeart) < 1 then
		goBack(player, fromPosition, "You should speak to Emiliana before stepping through the portal.")
		return
	end
	send(player, Position(32414, 32690, 12))
end)

stepIn({ Position(32414, 32691, 12) }, function(player)
	send(player, Position(31962, 31898, 5))
end)

-- Room of the lever and back
stepIn({ Position(32424, 32652, 14) }, function(player)
	send(player, Position(32432, 32656, 15))
end)

stepIn({ Position(32432, 32652, 15) }, function(player)
	send(player, Position(32426, 32652, 14))
end)

-- The ram behind the bakery: the turnips are used on it
local RAM = 53439
local RELIABLE_RAM_MOUNT = 252 -- marked line in data/XML/mounts.xml

local turnips = Action()

function turnips.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or not target:isItem() or target:getId() ~= RAM then
		return false
	end
	-- hasMount does not tell: the server unlocks the mounts at login
	if player:getStorageValue(TARGUNA.BurningHeart) >= 5 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already tamed the Reliable Ram.")
		return true
	end
	if player:getStorageValue(TARGUNA.Turnips) ~= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The ram doesn't seem to trust you with these turnips.")
		return true
	end
	local ramPosition = target:getPosition()
	item:remove(1)
	player:addMount(RELIABLE_RAM_MOUNT)
	player:setStorageValue(TARGUNA.BurningHeart, 5)
	player:addAchievement("A reliable Friend")
	ramPosition:sendMagicEffect(CONST_ME_HEARTS)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The hungry ram enjoyed your gift and is willing to join and assist you on your journey. Take good care of it!")
	return true
end

turnips:id(53073)
turnips:register()

use({ Position(31931, 31866, 7) }, function(player)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Three-Fold Path dictates the order of the shrines to visit and when to do this. This is either not the time for this shrine or you are not yet experienced enough to prepare yourself for the gifts of the Merudri.")
end)

-- Task "Claim your Daily Reward": claiming writes the time of the next reward
local DAILY_REWARD_NEXT_TIME = 14899

local dailyReward = EventCallback("RavyriaTargunaDailyReward")

function dailyReward.playerOnStorageUpdate(player, key, value, oldValue, currentFrameTime)
	if key == DAILY_REWARD_NEXT_TIME and value > 0 and value ~= oldValue and player:getStorageValue(TARGUNA.DailyReward) == 1 then
		player:setStorageValue(TARGUNA.DailyReward, 2)
	end
end

dailyReward:register()
