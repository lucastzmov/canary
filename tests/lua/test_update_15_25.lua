-- Standalone tests of the update 15.25: area arrows, mana potions, healing runes and healing spells of the Knight.
-- Run from the repository root with: lua tests/lua/test_update_15_25.lua

local passed, failed = 0, 0

local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
		print("ok - " .. name)
	else
		failed = failed + 1
		print("FAILED - " .. name .. ": " .. tostring(err))
	end
end

local function assert_equal(expected, actual, message)
	if expected ~= actual then
		error((message or "") .. string.format(" expected %s, got %s", tostring(expected), tostring(actual)), 2)
	end
end

-- engine stubs: any method does nothing, except the ones that are given; an unknown constant is its own name
local function stub(fields)
	return setmetatable(fields or {}, {
		__index = function()
			return function()
				return true
			end
		end,
	})
end
setmetatable(_G, {
	__index = function(_, key)
		if type(key) == "string" and key:match("^[A-Z][A-Z0-9_]+$") then
			return key
		end
		return nil
	end,
})
VOCATION = { BASE_ID = { SORCERER = 1, DRUID = 2, PALADIN = 3, KNIGHT = 4, MONK = 9 } }
table.contains = function(list, value)
	for _, v in pairs(list) do
		if v == value then
			return true
		end
	end
	return false
end

local combats, weapons, action
function createCombatArea(pattern)
	return pattern
end
function Combat()
	local combat = { executed = 0 }
	combat.setCallback = function(_, _, name)
		-- as in the engine: the global function is cleared after it is read
		combat.formula = rawget(_G, name)
		rawset(_G, name, nil)
	end
	combat.setArea = function(_, area)
		combat.area = area
	end
	combat.execute = function()
		combat.executed = combat.executed + 1
		return true
	end
	combats[#combats + 1] = combat
	return stub(combat)
end
function Weapon()
	local weapon = {}
	for _, field in ipairs({ "id", "level", "attack" }) do
		weapon[field] = function(_, value)
			weapon[field .. "Value"] = value
		end
	end
	weapons[#weapons + 1] = weapon
	return stub(weapon)
end
function Condition()
	return stub()
end
function Action()
	action = stub({ ids = {} })
	action.id = function(self, id)
		self.ids[id] = true
	end
	return action
end
local spell
function Spell()
	spell = stub()
	return spell
end
configManager = { getBoolean = function() return false end, getNumber = function() return 0 end }
configKeys = {}
MESSAGE_POTION = 1

local function load(path)
	combats, weapons = {}, {}
	dofile("data/scripts/" .. path)
end

local function character(id, vocation, level, shielding)
	return stub({
		getId = function() return id end,
		getLevel = function() return level end,
		getEffectiveSkillLevel = function() return shielding or 100 end,
		getGroup = function() return { getAccess = function() return false end } end,
		getVocation = function() return { getBaseId = function() return vocation end, getName = function() return "Knight" end } end,
		getPosition = function() return stub() end,
		kv = function() return { get = function() return true end } end,
		isPlayer = function() return true end,
	})
end

test("the five area arrows hit 13 squares and have a damage formula", function()
	load("weapons/scripts/storm_arrows.lua")
	assert_equal(5, #weapons)
	for i, weapon in ipairs(weapons) do
		local squares = 0
		for _, row in ipairs(combats[i].area) do
			for _, value in ipairs(row) do
				squares = squares + (value > 0 and 1 or 0)
			end
		end
		assert_equal(13, squares)
		assert_equal("function", type(combats[i].formula), "arrow " .. weapon.idValue)
		assert_equal(weapon.idValue == 53168 and 50 or 125, weapon.levelValue)
		local min, max = combats[i].formula(character(1, 3, 200), 0, 60, 1)
		assert(max < min and min < 0)
	end
end)

test("mana potions check vocation and level", function()
	load("actions/items/potions.lua")
	local given
	doTargetCombatMana = function(_, _, min, max)
		given = min .. "-" .. max
	end
	local function drink(id, vocation, level)
		given = nil
		local player = character(1, vocation, level)
		action.onUse(player, stub({ getId = function() return id end }), {}, player, {}, false)
		return given
	end
	assert_equal("150-250", drink(238, 4, 80))
	assert_equal(nil, drink(238, 4, 79))
	assert_equal("240-360", drink(53162, 9, 100))
	assert_equal(nil, drink(53162, 4, 500))
	assert_equal("240-360", drink(53163, 4, 130))
	assert_equal("425-575", drink(53164, 4, 200))
	assert_equal(nil, drink(53164, 4, 199))
	assert(action.ids[53162] and action.ids[53163] and action.ids[53164])
end)

for _, file in ipairs({ "ultimate_healing_rune", "intense_healing_rune" }) do
	test(file .. " only heals the caster", function()
		load("runes/" .. file .. ".lua")
		local caster = character(7, 4, 100)
		Player = function() return caster end
		local function use(target)
			return spell.onCastSpell(caster, { getNumber = function() return target end })
		end
		assert_equal(true, use(7))
		assert_equal(false, use(8))
		assert_equal(1, combats[1].executed)
	end)
end

test("the healing spells of the Knight grow with magic level and shielding", function()
	dofile("data/scripts/lib/knight_healing.lua")
	local last = 0
	for _, file in ipairs({ "bruise_bane", "wound_cleansing", "fair_wound_cleansing", "intense_wound_cleansing" }) do
		load("spells/healing/" .. file .. ".lua")
		local formula = combats[1].formula
		local min, max = formula(character(1, 4, 300, 100), 300, 10)
		assert(min < max and min > last, file)
		last = min
		assert(formula(character(1, 4, 300, 110), 300, 10) > min, file .. " shielding")
		assert(formula(character(1, 4, 300, 100), 300, 11) > min, file .. " magic level")
	end
end)

print(string.format("%d passed, %d failed", passed, failed))
os.exit(failed == 0 and 0 or 1)
