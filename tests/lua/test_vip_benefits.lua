-- Standalone tests: exercise weapons that go on by themselves and the seven blessings of Henricus, both VIP only.
-- Run from the repository root with: lua tests/lua/test_vip_benefits.lua

local function eq(expected, actual, message)
	if expected ~= actual then
		error(string.format("%s: expected %s, got %s", message, tostring(expected), tostring(actual)), 2)
	end
end

-- Blessings ----------------------------------------------------------------------------------------------------------
configKeys = {}
configManager = {
	getNumber = function()
		return 0
	end,
	getBoolean = function()
		return false
	end,
	getFloat = function()
		return 1
	end,
}
IsRetroPVP = function()
	return false
end
IsRetroHardcorePVP = IsRetroPVP
Player = {}
Player.__index = Player
dofile("data/libs/systems/blessing.lua")

local function blessed(vip, owned)
	local player = setmetatable({ vip = vip, owned = owned }, Player)
	function player:isVip()
		return self.vip
	end
	function player:getLevel()
		return 120
	end
	function player:hasBlessing(id)
		return self.owned[id] == true
	end
	function player:addBlessing(id)
		self.owned[id] = true
	end
	function player:sendBlessStatus() end
	return player
end

local function buy(vip, owned)
	local player = blessed(vip, owned)
	local missing, price = Blessings.getInquisitionPrice(player)
	Blessings.giveInquisitionBlessings(player)
	local count = 0
	for _ in pairs(player.owned) do
		count = count + 1
	end
	eq(nil, player.owned[1], "Twist of Fate is not sold")
	return missing, math.floor(price + 0.5), count
end

local missing, price, count = buy(false, {})
eq(5, missing, "free missing")
eq(110000, price, "free price")
eq(5, count, "free blessings")
missing, price, count = buy(true, {})
eq(7, missing, "vip missing")
eq(110000, price, "vip price")
eq(7, count, "vip blessings")
missing, price = buy(true, { [2] = true, [3] = true, [4] = true, [5] = true, [6] = true })
eq(2, missing, "vip with the regular ones: missing")
eq(57200, price, "vip with the regular ones: price")
missing, price = buy(true, { [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true })
eq(0, missing, "vip with all: missing")
eq(0, price, "vip with all: price")

-- Exercise weapons ---------------------------------------------------------------------------------------------------
for i, name in ipairs({ "FIST", "SWORD", "AXE", "CLUB", "SHIELD", "MAGLEVEL", "DISTANCE" }) do
	_G["SKILL_" .. name] = i
end
ITEM_ATTRIBUTE_CHARGES = 1
MESSAGE_EVENT_ADVANCE, MESSAGE_FAILURE = 1, 2
CONST_ME_HITAREA = 1
logger = { debug = function() end }
KV = {
	scoped = function()
		return {
			get = function() end,
		}
	end,
}
Game = {
	getDummies = function()
		return { [500] = 100 }
	end,
}
local action
Action = function()
	action = { id = function() end, allowFarUse = function() end, register = function() end }
	return action
end
local pending
addEvent = function(callback, _, ...)
	local args = { ... }
	pending = function()
		callback(unpack(args))
	end
	return 1
end
stopEvent = function() end

local position = {}
function position:isProtectionZoneTile()
	return true
end
function position:getDistance()
	return 1
end
function position:sendMagicEffect() end
function position:sendDistanceEffect() end

local dummy = { uid = 1 }
function dummy:isItem()
	return true
end
function dummy:getId()
	return 500
end
function dummy:getPosition()
	return position
end
function dummy:actor() end
Item = function()
	return dummy
end
Tile = function()
	return {
		getItemById = function()
			return dummy
		end,
		getHouse = function() end,
	}
end
debug.setmetatable(dummy, nil)
local realType = type
type = function(value)
	return value == dummy and "userdata" or realType(value)
end

-- trains with weapons = { { id, charges }, ... } until it stops; returns the number of hits and what is left
local function train(vip, weapons)
	_G.OnExerciseTraining = {}
	local bag, hits, training = {}, 0, 0
	for _, entry in ipairs(weapons) do
		local item = { itemid = entry[1], charges = entry[2] }
		function item:isItem()
			return true
		end
		function item:getId()
			return self.itemid
		end
		function item:getPosition()
			return position
		end
		function item:hasAttribute()
			return true
		end
		function item:getAttribute()
			return self.charges
		end
		function item:setAttribute(_, value)
			self.charges = value
		end
		function item:remove()
			for index, other in ipairs(bag) do
				if other == self then
					table.remove(bag, index)
				end
			end
		end
		bag[#bag + 1] = item
	end

	local player = {}
	function player:getId()
		return 1
	end
	function player:isVip()
		return vip
	end
	function player:getPosition()
		return position
	end
	function player:getTile()
		return Tile()
	end
	function player:hasExhaustion()
		return false
	end
	function player:setExhaustion() end
	function player:sendTextMessage() end
	function player:setTraining(value)
		training = value and 1 or 0
	end
	function player:isTraining()
		return training
	end
	function player:addSkillTries()
		hits = hits + 1
	end
	player.addManaSpent = player.addSkillTries
	function player:getVocation()
		return {
			getBaseAttackSpeed = function()
				return 2000
			end,
		}
	end
	function player:getItemById(id)
		for _, item in ipairs(bag) do
			if item.itemid == id then
				return item
			end
		end
	end
	Player = function()
		return player
	end

	pending = nil
	action.onUse(player, bag[1], position, dummy, position, false)
	for _ = 1, 100 do
		if not pending then
			break
		end
		local run = pending
		pending = nil
		run()
	end
	eq(0, training, "training over")
	return hits, #bag
end

dofile("data/scripts/actions/items/exercise_training_weapons.lua")

local hits, left = train(false, { { 28552, 3 }, { 28552, 3 } })
eq(3, hits, "free hits")
eq(1, left, "free weapons left")
hits, left = train(true, { { 28552, 3 }, { 28552, 2 }, { 35279, 4 }, { 28553, 5 } })
eq(9, hits, "vip hits: same weapon, then the same skill")
eq(1, left, "vip weapons left: the axe is not used")
print("test_vip_benefits: ok")
