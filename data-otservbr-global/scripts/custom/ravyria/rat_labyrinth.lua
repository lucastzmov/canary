-- Labyrinth of Ratcket, on the way to Rattica (15.40): one player, four minutes, a cat and traps. From TibiaWiki BR.
-- ASSUMED: every coin on the floor is worth one Greed Mark, and the moment in which the cat appears.
local Q = RavyriaQuests1540

local TIME = 4 * 60
local COOLDOWN = 20 * 60
local CAT_DELAY = 10 -- seconds
local CAT_WARNING = 1200 -- milliseconds
local VOUCHER = 55825
local COIN = 54765
local BURNING_GREED = 55515
local TRAP_PLANT = 54766

local lobby = Position(32378, 32291, 9)
local start = Position(32335, 32310, 9)
local countRoom = Position(32453, 32330, 11)

local maze = Zone("ravyria.labyrinth")
maze:addArea(Position(32333, 32297, 9), Position(32401, 32347, 9))
maze:setRemoveDestination(lobby)

local coins = {}
local run -- { player = id, marks = n, cat = id, events = {} }

local drunk = Condition(CONDITION_DRUNK)
drunk:setParameter(CONDITION_PARAM_TICKS, 3000)

local rooted = Condition(CONDITION_ROOTED)
rooted:setParameter(CONDITION_PARAM_TICKS, 5000)

local function finish()
	if not run then
		return
	end
	for _, event in ipairs(run.events) do
		stopEvent(event)
	end
	local cat = run.cat and Monster(run.cat)
	if cat then
		cat:remove()
	end
	run = nil
end

local function fail(player, message)
	finish()
	player:setExhaustion("ravyria-labyrinth", COOLDOWN)
	Q.send(player, lobby)
	Q.message(player, message)
end

local function runner()
	local player = run and Player(run.player)
	if not player or not maze:isInZone(player:getPosition()) then
		finish()
		return nil
	end
	return player
end

local function later(delay, callback)
	local current = run
	run.events[#run.events + 1] = addEvent(function()
		if run == current and runner() then
			callback(Player(current.player))
		end
	end, delay)
end

-- The cat strikes the tiles around it after a short warning
local function strike(player)
	local cat = Monster(run.cat)
	if not cat then
		return
	end
	local center = cat:getPosition()
	for x = -1, 1 do
		for y = -1, 1 do
			Position(center.x + x, center.y + y, center.z):sendMagicEffect(CONST_ME_HITAREA)
		end
	end
	if Q.distance(center, player:getPosition()) <= 1 then
		fail(player, "The cat caught you and threw you out of the labyrinth.")
	end
end

local function hunt(player)
	local cat = Monster(run.cat)
	if not cat then
		cat = Game.createMonster("Labyrinth Cat", start, true, true)
		if cat then
			run.cat = cat:getId()
			cat:setFollowCreature(player)
		end
	elseif Q.distance(cat:getPosition(), player:getPosition()) <= 1 then
		cat:say("Meow!", TALKTYPE_MONSTER_SAY)
		later(CAT_WARNING, strike)
	else
		cat:setFollowCreature(player)
	end
	later(2000, hunt)
end

local function setUpCoins()
	if #coins == 0 then
		for x = 32333, 32401 do
			for y = 32297, 32347 do
				local position = Position(x, y, 9)
				local tile = Tile(position)
				if tile and tile:getItemById(COIN) then
					coins[#coins + 1] = position
				end
			end
		end
		return
	end
	for _, position in ipairs(coins) do
		if not Tile(position):getItemById(COIN) then
			Game.createItem(COIN, 1, position)
		end
	end
end

local lever = Action()

function lever.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getPosition() ~= lobby then
		Q.message(player, "Stand in front of the lever before you pull it.")
		return true
	end
	if player:getLevel() < 150 then
		Q.message(player, "You need to be at least level 150 to enter the labyrinth.")
		return true
	end
	if run and runner() then
		Q.message(player, "Someone else is already running through the labyrinth.")
		return true
	end
	if player:hasExhaustion("ravyria-labyrinth") then
		if not player:removeItem(VOUCHER, 1) then
			Q.message(player, string.format("You have to wait %s before you can enter the labyrinth again. A Labyrinth Voucher would let you in now.", Game.getTimeInWords(player:getExhaustion("ravyria-labyrinth"))))
			return true
		end
		player:setExhaustion("ravyria-labyrinth", 0)
	end

	maze:removeMonsters()
	setUpCoins()
	Q.send(player, start)
	Q.message(player, "Find the way through the labyrinth. You have four minutes, and you are not alone.")
	run = { player = player:getId(), marks = 0, events = {} }
	later(CAT_DELAY * 1000, hunt)
	later(TIME * 1000, function(runningPlayer)
		fail(runningPlayer, "You ran out of time and were thrown out of the labyrinth.")
	end)
	return true
end

lever:position(Position(32378, 32292, 9))
lever:register()

local function isRunner(creature)
	local player = creature:getPlayer()
	return player and run and run.player == player:getId() and player or nil
end

local floor = MoveEvent()

function floor.onStepIn(creature, item, position, fromPosition)
	local player = isRunner(creature)
	if not player or not maze:isInZone(position) then
		return true
	end
	if item:getId() == COIN then
		run.marks = run.marks + 1
		player:say("+1", TALKTYPE_MONSTER_SAY, false, player, position)
		item:remove()
	elseif item:getId() == BURNING_GREED then
		player:addCondition(drunk)
	elseif item:getId() == TRAP_PLANT then
		player:addCondition(rooted)
		position:sendMagicEffect(CONST_ME_CARNIPHILA)
	end
	return true
end

floor:type("stepin")
floor:id(COIN, BURNING_GREED, TRAP_PLANT)
floor:register()

-- West end: giving up
Q.stepIn({ Position(32333, 32310, 9) }, function(player)
	if isRunner(player) then
		fail(player, "You left the labyrinth.")
	else
		Q.send(player, lobby)
	end
end)

-- East end: The Count adds up the marks
Q.stepIn({ Position(32401, 32339, 9) }, function(player)
	if not isRunner(player) then
		Q.send(player, lobby)
		return
	end
	local marks = run.marks
	finish()
	Q.send(player, countRoom)
	if marks > 0 then
		Q.greedMarks.add(player, marks)
	end
	Q.message(player, string.format("You found the way out with %d Greed Marks. The Count can take you {out} to Rattica.", marks))
end)
