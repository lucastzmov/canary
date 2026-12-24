-- "I Smell a Rat" (15.40): the way from Walton to Socrates. Steps and positions from TibiaWiki BR.
-- The labyrinth is in rat_labyrinth.lua and the bosses are in rat_aristocrats.lua and rat_greedking.lua.
local Q = RavyriaQuests1540
local RAT = Storage.Quest.Ravyria.SmellARat

local MUSK_CATCHER = 54769
local ANCIENT_KEY = 55557

----------------------------------------------------------------------------------------------------
-- Musk Catcher: sold by Gorn in Thais, used on three kinds of living rats
----------------------------------------------------------------------------------------------------

-- Gorn is an original NPC, so the item is added to his shop from here
local shop = GlobalEvent("RavyriaMuskCatcherShop")

function shop.onStartup()
	local gorn = Game.createNpcType("Gorn") -- returns the existing type
	local entry = Shop()
	entry:setId(MUSK_CATCHER)
	entry:setNameItem("musk catcher")
	entry:setBuyPrice(100)
	gorn:addShopItem(entry)
	return true
end

shop:register()

local rats = { ["rat"] = 1, ["cave rat"] = 2, ["mutated rat"] = 3 }
local catcher = Action()

function catcher.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local index = target and type(target) == "userdata" and target:isCreature() and target:isMonster() and rats[target:getName():lower()]
	if not index then
		player:sendCancelMessage("You have to use it on a living rat, cave rat or mutated rat.")
		return true
	end
	if player:getStorageValue(RAT.Mission) ~= 1 then
		Q.message(player, "You see no reason to collect the musk of a rat.")
		return true
	end
	if not Q.mark(player, RAT.Musk, index) then
		Q.message(player, "You already have the musk of this kind of rat.")
		return true
	end
	target:getPosition():sendMagicEffect(CONST_ME_POFF)
	Q.message(player, "You successfully gathered the musk of a " .. target:getName():lower() .. ".")
	if Q.countMarks(player, RAT.Musk) == 3 then
		player:setStorageValue(RAT.Mission, 2)
	end
	return true
end

catcher:id(MUSK_CATCHER)
catcher:register()

----------------------------------------------------------------------------------------------------
-- Sewers of Thais: puddle and menhir
----------------------------------------------------------------------------------------------------

Q.stepIn({ Position(32422, 32222, 9) }, function(player, position)
	if player:getStorageValue(RAT.Mission) ~= 2 then
		return
	end
	player:setStorageValue(RAT.Mission, 3)
	position:sendMagicEffect(CONST_ME_GREEN_RINGS)
	Q.message(player, "The dirty water completes your scent. Now you smell like a real rat!")
end)

local hideout = Position(32420, 32267, 8)
local sewer = Position(32418, 32262, 8)

local menhir = Position(32419, 32262, 8)

local function openMenhir(player)
	local mission = player:getStorageValue(RAT.Mission)
	if mission < 3 then
		Q.message(player, "The menhir does not move. You hear sniffing behind it, and then a disgusted squeak.")
		return
	end
	if mission == 3 then
		player:setStorageValue(RAT.Mission, 4)
		Q.message(player, "The musk works! Someone on the other side lets you pass.")
	end
	Q.send(player, hideout)
end

Q.use({ menhir }, function(player)
	if player:getStorageValue(RAT.Mission) >= 4 then
		openMenhir(player)
	else
		Q.message(player, "The stone is stuck. A pick could loosen it.")
	end
end)

-- The pick is an original item: its function is extended here instead of being changed
local tunnel = Position(32373, 32305, 14)
local usePick = onUsePick

function onUsePick(player, item, fromPosition, target, toPosition, isHotkey)
	if toPosition == menhir then
		openMenhir(player)
		return true
	end
	if toPosition == tunnel then
		Q.send(player, Position(32373, 32306, 15))
		return true
	end
	return usePick(player, item, fromPosition, target, toPosition, isHotkey)
end

Q.stepIn({ Position(32419, 32266, 8) }, function(player)
	Q.send(player, sewer)
end)

----------------------------------------------------------------------------------------------------
-- Ratvice: 14 pieces in Rattica
----------------------------------------------------------------------------------------------------

local pieces = {
	Position(32387, 32334, 12),
	Position(32377, 32350, 12),
	Position(32397, 32335, 12),
	Position(32365, 32326, 12),
	Position(32363, 32338, 12),
	Position(32343, 32362, 12),
	Position(32424, 32293, 12),
	Position(32329, 32310, 14),
	Position(32367, 32321, 14),
	Position(32388, 32313, 14),
	Position(32393, 32325, 14),
	Position(32443, 32319, 14),
	Position(32428, 32371, 14),
	Position(32370, 32303, 15), -- under the soft earth at 32373, 32305, 14
}

for index, position in ipairs(pieces) do
	Q.use({ position }, function(player)
		local mission = player:getStorageValue(RAT.Mission)
		if mission < 4 then
			Q.message(player, "The scribbles on this piece make no sense to you.")
			return
		end
		if mission > 4 or not Q.mark(player, RAT.Ratvice, index) then
			Q.message(player, "You already copied this piece of the Ratvice.")
			return
		end
		position:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		local found = Q.countMarks(player, RAT.Ratvice)
		if found == #pieces then
			player:setStorageValue(RAT.Mission, 5)
			Q.message(player, "This was the last piece of the Ratvice. The scholar of the rats should be able to read it.")
		else
			Q.message(player, string.format("You copied a piece of the Ratvice. (%d/%d)", found, #pieces))
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- Valves: each one stays closed for four minutes, and the portal to Ratlantis needs all of them
----------------------------------------------------------------------------------------------------

local VALVE_TIME = 4 * 60
local valves = {
	Position(32424, 32322, 12),
	Position(32369, 32369, 12),
	Position(32344, 32361, 14),
	Position(32434, 32317, 14),
}
local closedUntil = { 0, 0, 0, 0 }

local function closedValves()
	local closed = 0
	for index in ipairs(valves) do
		if closedUntil[index] > os.time() then
			closed = closed + 1
		end
	end
	return closed
end

for index, position in ipairs(valves) do
	Q.use({ position }, function(player)
		if player:getStorageValue(RAT.Mission) < 6 then
			Q.message(player, "You do not know what this valve is good for. Better leave it alone.")
			return
		end
		closedUntil[index] = os.time() + VALVE_TIME
		position:sendMagicEffect(CONST_ME_BUBBLES)
		Q.message(player, string.format("You closed the valve. (%d/%d closed)", closedValves(), #valves))
		if closedValves() == #valves then
			Q.message(player, "The water of Rattica stands still. The portal in the north-west of the lower floor leads to Ratlantis for a short time.")
		end
	end)
end

-- Without the valves the portal leads to the Greed Dimension, which has no quest requirement
Q.stepIn({ Position(32297, 32299, 14) }, function(player)
	if player:getStorageValue(RAT.Mission) >= 6 and closedValves() == #valves then
		Q.send(player, Position(32135, 32217, 15))
	else
		Q.send(player, Position(32224, 32203, 14))
	end
end)

----------------------------------------------------------------------------------------------------
-- Ratlantis: two players at most, with a time limit. The animals there have the key of the eastern portal.
----------------------------------------------------------------------------------------------------

-- ASSUMED: the time limit and the number of animals are not published
local WATERS_TIME = 10 * 60
local WATERS_COOLDOWN = 20 * 60
local ANIMALS = 12
local rattica = Position(32298, 32299, 14)
local pipeRoom = Position(32135, 32217, 15)
local waters = Zone("ravyria.ratlantis")
waters:addArea(Position(32136, 32237, 15), Position(32199, 32285, 15))
waters:setRemoveDestination(pipeRoom)
local watersEvent

local function leaveWaters(player, destination)
	player:removeCondition(CONDITION_DROWN)
	Q.send(player, destination)
end

local watersLever = Action()

function watersLever.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local group = {}
	for _, position in ipairs({ Position(32133, 32213, 15), Position(32134, 32213, 15) }) do
		local tile = Tile(position)
		local creature = tile and tile:getTopCreature()
		if creature and creature:isPlayer() then
			group[#group + 1] = creature
		end
	end
	if #group == 0 then
		Q.message(player, "Stand beside the lever before you pull it.")
		return true
	end
	if waters:countPlayers() > 0 then
		Q.message(player, "Someone else is already diving in Ratlantis.")
		return true
	end
	for _, member in ipairs(group) do
		if member:getStorageValue(RAT.Mission) < 6 or member:hasExhaustion("ravyria-ratlantis") then
			Q.message(player, string.format("%s is not ready to dive yet.", member:getName()))
			return true
		end
	end

	waters:removeMonsters()
	for index = 1, ANIMALS do
		local position = Q.freeTile(Position(32140, 32241, 15), Position(32185, 32274, 15))
		if position then
			Game.createMonster(index % 2 == 0 and "Angry Crab" or "Hungry Shark", position, true, true)
		end
	end
	for _, member in ipairs(group) do
		Q.send(member, Position(32144, 32245, 15))
		Q.message(member, "Find an Ancient Key and use the eastern portal before you run out of time.")
	end
	stopEvent(watersEvent)
	watersEvent = addEvent(function()
		for _, member in ipairs(waters:getPlayers()) do
			member:setExhaustion("ravyria-ratlantis", WATERS_COOLDOWN)
			leaveWaters(member, pipeRoom)
			Q.message(member, "You ran out of time. The waters of Ratlantis need a while to calm down.")
		end
		waters:removeMonsters()
	end, WATERS_TIME * 1000)
	return true
end

watersLever:position(Position(32132, 32213, 15))
watersLever:register()

-- Ways back
Q.stepIn({ Position(32136, 32217, 15) }, function(player)
	leaveWaters(player, rattica)
end)
Q.stepIn({ Position(32143, 32245, 15), Position(32190, 32217, 15) }, function(player)
	leaveWaters(player, pipeRoom)
end)
Q.stepIn({ Position(32190, 32217, 14) }, function(player)
	leaveWaters(player, rattica)
end)

-- Eastern portal: the hall of the petrified king, or the hall of the living one after he was freed
Q.stepIn({ Position(32182, 32261, 15) }, function(player, position, fromPosition)
	if not player:removeItem(ANCIENT_KEY, 1) then
		player:teleportTo(fromPosition, true)
		Q.message(player, "The portal is locked. The crabs and sharks around here seem to guard something.")
		return
	end
	leaveWaters(player, Position(32190, 32216, player:getStorageValue(RAT.Mission) >= 7 and 14 or 15))
end)

Q.use({ Position(32190, 32205, 15) }, function(player, item, position)
	if player:getStorageValue(RAT.Mission) ~= 6 then
		Q.message(player, "The statue of a crowned rat. It looks surprisingly alive.")
		return
	end
	player:setStorageValue(RAT.Mission, 7)
	position:sendMagicEffect(CONST_ME_MAGIC_GREEN)
	Q.send(player, Position(32190, 32208, 14))
	Q.message(player, "The Ratstorative Potion runs down the stone, and the king opens his eyes.")
end)

----------------------------------------------------------------------------------------------------
-- Portals to the bosses
----------------------------------------------------------------------------------------------------

Q.stepIn({ Position(32428, 32270, 12), Position(32429, 32270, 12) }, function(player, position, fromPosition)
	if player:getStorageValue(RAT.Mission) < 8 then
		player:teleportTo(fromPosition, true)
		Q.message(player, "Only the nobles of the rats may enter.")
		return
	end
	Q.send(player, Position(32428, 32251, 13))
end)

-- ASSUMED: which of the three portals leads to which aristocrat is not published
local hall = Position(32428, 32242, 13)
for from, to in pairs({
	[Position(32424, 32239, 13)] = Position(32494, 32233, 12), -- Ratasha
	[Position(32428, 32239, 13)] = Position(32487, 32251, 12), -- Rathilda
	[Position(32432, 32239, 13)] = Position(32510, 32232, 12), -- Rathena
}) do
	Q.stepIn({ from }, function(player)
		Q.send(player, to)
	end)
end

Q.stepIn({ Position(32494, 32232, 12), Position(32486, 32251, 12), Position(32510, 32231, 12) }, function(player)
	Q.send(player, hall)
end)

-- Behind the throne: Rattila
Q.stepIn({ Position(32428, 32232, 13) }, function(player, position, fromPosition)
	if player:getStorageValue(RAT.Mission) < 9 then
		player:teleportTo(fromPosition, true)
		Q.message(player, "Defeat Ratasha, Rathilda and Rathena before you face their lord.")
		return
	end
	Q.send(player, Position(32598, 32272, 12))
end)

-- Greed Dimension, for those who defeated The Greedking with the highest hex
Q.stepIn({ Position(32599, 32265, 12) }, function(player, position, fromPosition)
	if player:getStorageValue(RAT.Hex) < 3 then
		player:teleportTo(fromPosition, true)
		Q.message(player, "The portal rejects you. Defeat The Greedking under all three hexes first.")
		return
	end
	Q.send(player, Position(32224, 32203, 14))
end)

-- Room of The Count, above the study of Paratcelsus
Q.stepIn({ Position(32433, 32325, 11) }, function(player)
	Q.send(player, Position(32453, 32330, 11))
end)

----------------------------------------------------------------------------------------------------
-- Wheel of cheese: The Greedking can be faced again right away
----------------------------------------------------------------------------------------------------

local wheel = Action()

function wheel.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getBossCooldown("The Greedking") <= os.time() then
		Q.message(player, "The Greedking is already waiting for you.")
		return true
	end
	player:setBossCooldown("The Greedking", 0)
	item:remove(1)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	Q.message(player, "The smell of the cheese lures The Greedking out of his hiding place. You can face him again.")
	return true
end

wheel:id(55382)
wheel:register()
