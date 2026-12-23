-- Standalone tests: promotion of the stances (on_combat_stances.lua) and the shield of Shield Slam and Shield Bash.
-- Run from the repository root with: lua tests/lua/test_stances_and_shield_spells.lua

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

-- engine stubs: any method of these objects does nothing; an unknown constant is its own name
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
VOCATION = { BASE_ID = { SORCERER = 1, DRUID = 2, PALADIN = 3, KNIGHT = 4 } }
AttrSubId_BloodRageProtector, AttrSubId_Sharpshooter, Virtue_Justice = 1, 2, 3
table.contains = function(list, value)
	for _, entry in ipairs(list) do
		if entry == value then
			return true
		end
	end
	return false
end
function Combat()
	return stub()
end
function Condition()
	return stub()
end
function CreatureEvent()
	return stub({ register = function() end })
end
function EventCallback()
	return stub({ register = function() end })
end
function createCombatArea() end
function systemTime()
	return 0
end
Game = {
	getSpectators = function()
		return {}
	end,
}

local lastSpell
function Spell()
	lastSpell = stub({
		vocation = function(self, ...)
			rawset(self, "vocations", { ... })
		end,
	})
	return lastSpell
end
local function loadSpell(path)
	dofile("data/scripts/spells/" .. path .. ".lua")
	return lastSpell
end

dofile("data/scripts/eventcallbacks/creature/on_combat_stances.lua")

local function newPlayer(base, promoted, saved)
	local storage = stub({
		get = function()
			return saved
		end,
	})
	local active = {}
	return stub({
		active = active,
		sendExtendedOpcode = function(self, _, buffer)
			rawset(self, "sent", buffer)
		end,
		getId = function()
			return 1
		end,
		getVocation = function()
			return {
				getBaseId = function()
					return base
				end,
			}
		end,
		isPromoted = function()
			return promoted
		end,
		kv = function()
			return {
				scoped = function()
					return storage
				end,
			}
		end,
		setStance = function(_, name, value)
			active[name] = value or nil
		end,
	})
end

test("the stances of a promoted sorcerer are restored", function()
	local player = newPlayer(1, true, "Aura of Exposed Weakness;Master of Flames")
	StanceGroup.restore(player)
	assert_equal(true, player.active["Master of Flames"])
	assert_equal(true, player.active["Aura of Exposed Weakness"])
end)

test("the client receives the ids of the active stances", function()
	local player = newPlayer(1, true, "Aura of Exposed Weakness;Master of Flames")
	StanceGroup.restore(player)
	assert_equal("304,312", player.sent)
	StanceGroup.toggle(player, "Master of Thunder")
	assert_equal("305,312", player.sent)
	StanceGroup.toggle(player, "Master of Thunder")
	assert_equal("312", player.sent)
end)

test("without the promotion only the crippling stance is restored", function()
	local player = newPlayer(1, false, "Aura of Exposed Weakness;Master of Flames")
	StanceGroup.restore(player)
	assert_equal(nil, player.active["Master of Flames"])
	assert_equal(true, player.active["Aura of Exposed Weakness"])
end)

test("only the promoted vocations cast the stances, except the crippling ones", function()
	local promoted = {
		blood_rage = "elite knight;true",
		protector = "elite knight;true",
		sharpshooter = "royal paladin;true",
		divine_defiance = "royal paladin;true",
		elemental_synthesis = "elder druid;true",
		shared_conservation = "elder druid;true",
		master_of_flames = "master sorcerer;true",
		master_of_thunder = "master sorcerer;true",
		master_of_decay = "master sorcerer;true",
	}
	for file, vocation in pairs(promoted) do
		local spell = loadSpell("support/" .. file)
		assert_equal(1, #spell.vocations, file)
		assert_equal(vocation, spell.vocations[1], file)
	end
	for _, file in ipairs({ "aura_of_exposed_weakness", "aura_of_sapped_strength" }) do
		assert_equal(2, #loadSpell("support/" .. file).vocations, file)
	end
end)

local function knight(shieldSlot)
	local shield = {
		getType = function()
			return {
				getWeaponType = function()
					return WEAPON_SHIELD
				end,
				getDefense = function()
					return 40
				end,
			}
		end,
	}
	return stub({
		getSlotItem = function(_, slot)
			return slot == shieldSlot and shield or nil
		end,
		getEffectiveSkillLevel = function()
			return 100
		end,
		calculateFlatDamageHealing = function()
			return 0
		end,
		getTarget = function()
			return nil
		end,
		getPosition = function()
			return stub()
		end,
	})
end

for _, file in ipairs({ "shield_slam", "shield_bash" }) do
	test(file .. " uses the shield of the right hand slot", function()
		local spell = loadSpell("attack/" .. file)
		assert_equal(true, spell.onCastSpell(knight(CONST_SLOT_RIGHT), {}))
		assert_equal(false, spell.onCastSpell(knight(nil), {}))
		local withShield = onGetFormulaValues(knight(CONST_SLOT_RIGHT))
		assert(withShield < 0, "the shield defense must count")
	end)
end

print(string.format("%d passed, %d failed", passed, failed))
os.exit(failed == 0 and 0 or 1)
