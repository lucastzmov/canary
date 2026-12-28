-- Teleports window of the client: luajit tests/lua/test_hunt_teleports.lua (from the root of the repository)
CONDITION_INFIGHT, CONDITIONID_DEFAULT = 1, 0
CONST_ME_POFF, CONST_ME_TELEPORT = 3, 11

local events, clock, tiles = {}, 0, true
function systemTime()
	return clock
end
function CreatureEvent(name)
	events[name] = { register = function() end }
	return events[name]
end
function Position(x, y, z)
	return { x = x, y = y, z = z, sendMagicEffect = function() end }
end
function Tile()
	return tiles
end

local function newPlayer(id, level)
	local player = { level = level }
	function player:getId()
		return id
	end
	function player:getLevel()
		return self.level
	end
	function player:isPzLocked()
		return self.pzLocked
	end
	function player:getCondition()
		return self.inFight
	end
	function player:getPosition()
		return self.position or Position(32369, 32241, 7)
	end
	function player:teleportTo(position)
		self.position = position
		return true
	end
	function player:sendExtendedOpcode(opcode, text)
		assert(opcode == 233)
		self.answer = text
	end
	function player:registerEvent(name)
		assert(name == "HuntTeleports")
	end
	return player
end

dofile("data-otservbr-global/scripts/custom/ravyria/hunt_teleports.lua")
local request = events.HuntTeleports.onExtendedOpcode
local logout = events.HuntTeleportsLogout.onLogout

local function ask(player, text, opcode)
	player.answer = nil
	clock = clock + 5000
	request(player, opcode or 233, text)
	return player.answer
end

-- Darashia Rotworm Caves (level 8) and Podzilla Quara (level 1100)
local low, high = "go:142", "go:1"
local player = newPlayer(1, 100)
events.HuntTeleportsLogin.onLogin(player)
assert(ask(player, low, 232) == nil and not player.position)
-- REQUIRE_LEVEL is off: any level can go
assert(ask(player, high) == "ok:1" and player.position.x == 33816)
player.position = nil
assert(ask(player, low) == "ok:142" and player.position.x == 33144)

-- twice in a row, and again after leaving the game
player.position = nil
request(player, 233, low)
assert(player.answer == "wait" and not player.position)
logout(player)
request(player, 233, low)
assert(player.answer == "ok:142")

player.position = nil
player.inFight = true
assert(ask(player, low) == "fight" and not player.position)
player.inFight, player.pzLocked = nil, true
assert(ask(player, low) == "fight" and not player.position)
player.pzLocked = false

-- requests that the client never makes
for _, text in ipairs({ "", "go:", "go:0", "go:99999", "go:-1", "go:1e2", "ok:142" }) do
	assert(ask(player, text) == "error" and not player.position, text)
end

-- a map without the place
tiles = nil
assert(ask(player, low) == "error" and not player.position)

print("hunt teleports: ok")
