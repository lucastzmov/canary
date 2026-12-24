-- Quests of 15.40, "I Smell a Rat" and "Banner's Return": storages, quest log, currencies and helpers shared by the scripts and NPCs in the
-- custom/ravyria folders. The hunting grounds themselves stay open for everyone.

-- Storages 48241 - 48300 are reserved for these quests
-- The server loads the files of this folder in any order, so every one of them creates the table that they share
Storage.Quest.Ravyria = Storage.Quest.Ravyria or {}
Storage.Quest.Ravyria.SmellARat = {
	Questline = 48241,
	-- 1 = heard about Rattica, 2 = three musks gathered, 3 = scent completed, 4 = door open, 5 = all Ratvice pieces, 6 = has the potion,
	-- 7 = Socrates freed, 8 = noble rat, 9 = the three aristocrats defeated, 10 = The Greedking defeated, 11 = told Walton
	Mission = 48242,
	Musk = 48243, -- bits: rat, cave rat, mutated rat
	Ratvice = 48244, -- bits: the 14 pieces
	Aristocrats = 48245, -- bits: Ratasha, Rathilda, Rathena
	Hex = 48246, -- highest hex in which The Greedking was defeated (0 to 3)
	Rolls = 48247, -- attempts at the Greed Monger
	Reward = 48248, -- treasure room that waits for the player: 1 to 3 = hex
}

Storage.Quest.Ravyria.BannersReturn = {
	Questline = 48251,
	-- 1 = has the key from Onfroi, 2 = investigates for Captain Banner, 3 = the culprit is known, 4 = on the way to the Onyx Massif,
	-- 5 = the ashen temple is awake, 6 = 25 Builders defeated, 7 = Boson defeated together with Captain Banner, 8 = finished
	Mission = 48252,
	Clues = 48253, -- bits: Gaultier, plan, location, Kesar, Onfroi
	Builders = 48254,
	Orbs = 48255, -- bits: water, fire, wind, earth
	Scheme = 48256, -- 1 = looks for the plans of Boson, 2 = finished
	SchemeClues = 48257, -- bits: Unholy Book, Torn Book, Parchment
	Scorch = 48258, -- steps above Scorch Level 1 (0 to 3)
	Charges = 48259, -- agony charges for the Blood Onyx Core
}

RavyriaQuests1540 = {}
local Quests1540 = RavyriaQuests1540

-- Greed Marks and Blood Cinders have no item in the client, so they are kept in the player's key-value store
local function currency(key, name)
	return {
		name = name,
		get = function(player)
			return player:kv():scoped("ravyria"):get(key) or 0
		end,
		add = function(player, amount)
			local total = (player:kv():scoped("ravyria"):get(key) or 0) + amount
			player:kv():scoped("ravyria"):set(key, total)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You received %d %s. You have %d now.", amount, name, total))
			return total
		end,
		take = function(player, amount)
			local total = player:kv():scoped("ravyria"):get(key) or 0
			if total < amount then
				return false
			end
			player:kv():scoped("ravyria"):set(key, total - amount)
			return true
		end,
	}
end

Quests1540.greedMarks = currency("greed-marks", "Greed Marks")
Quests1540.bloodCinders = currency("blood-cinders", "Blood Cinders")

function Quests1540.value(player, storage)
	return math.max(player:getStorageValue(storage), 0)
end

function Quests1540.raise(player, storage, value)
	if player:getStorageValue(storage) < value then
		player:setStorageValue(storage, value)
	end
end

-- Marks one bit of a storage. Returns true when it was not marked before.
function Quests1540.mark(player, storage, index)
	local value = Quests1540.value(player, storage)
	local mask = bit.lshift(1, index - 1)
	if bit.band(value, mask) ~= 0 then
		return false
	end
	player:setStorageValue(storage, bit.bor(value, mask))
	return true
end

function Quests1540.countMarks(player, storage)
	local value, total = Quests1540.value(player, storage), 0
	while value > 0 do
		total = total + value % 2
		value = math.floor(value / 2)
	end
	return total
end

function Quests1540.message(player, text)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, text)
end

function Quests1540.send(player, destination)
	player:getPosition():sendMagicEffect(CONST_ME_POFF)
	player:teleportTo(destination)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
end

-- Calls callback(player, position, fromPosition) when a player steps on one of the positions
function Quests1540.stepIn(positions, callback)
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

function Quests1540.use(positions, callback)
	local action = Action()

	function action.onUse(player, item, fromPosition, target, toPosition, isHotkey)
		callback(player, item, fromPosition)
		return true
	end

	for _, position in ipairs(positions) do
		action:position(position)
	end
	action:register()
end

function Quests1540.distance(a, b)
	if a.z ~= b.z then
		return 255
	end
	return math.max(math.abs(a.x - b.x), math.abs(a.y - b.y))
end

-- Free tile of an area, for summons and for things that appear on the floor
function Quests1540.freeTile(from, to)
	for _ = 1, 50 do
		local position = Position(math.random(from.x, to.x), math.random(from.y, to.y), from.z)
		local tile = Tile(position)
		if tile and tile:getGround() and not tile:hasFlag(TILESTATE_BLOCKSOLID) and not tile:hasFlag(TILESTATE_FLOORCHANGE) and not tile:hasFlag(TILESTATE_TELEPORT) and not tile:getTopCreature() then
			return position
		end
	end
	return nil
end

-- Rock or furniture of the map in front of a portal: it disappears for some seconds
function Quests1540.openGate(position, itemId, seconds)
	local tile = Tile(position)
	local item = tile and tile:getItemById(itemId)
	if not item then
		return
	end
	item:remove()
	position:sendMagicEffect(CONST_ME_POFF)
	addEvent(function()
		if not Tile(position):getItemById(itemId) then
			Game.createItem(itemId, 1, position)
		end
	end, seconds * 1000)
end

-- Damage in percent of the maximum health, for mechanics that hurt every character alike
function Quests1540.hurt(player, damageType, percent, effect)
	local damage = math.ceil(player:getMaxHealth() * percent / 100)
	doTargetCombatHealth(0, player, damageType, -damage, -damage, effect or CONST_ME_NONE)
end

local RAT = Storage.Quest.Ravyria.SmellARat

-- The quest catalog has no custom folder: the quests are appended to it. A reload replaces them instead of adding them again.
function Quests1540.addToLog(quest)
	local index = #Quests + 1
	for questId, existing in ipairs(Quests) do
		if existing.startStorageId == quest.startStorageId then
			index = questId
			break
		end
	end
	Quests[index] = quest
end

Quests1540.addToLog({
	name = "I Smell a Rat",
	startStorageId = RAT.Questline,
	startStorageValue = 1,
	missions = {
		[1] = {
			name = "The City under Thais",
			storageId = RAT.Mission,
			missionId = 11201,
			startValue = 1,
			endValue = 11,
			states = {
				[1] = function(player)
					return string.format(
						"Walton told you about Rattica, a city of rats under Thais. The doorkeeper of the city smells humans, so you need the scent of a rat.\n\nAsk Gorn in Thais for a Musk Catcher and use it on a living rat, a cave rat and a mutated rat.\n\nScents gathered: %d/3.",
						Quests1540.countMarks(player, RAT.Musk)
					)
				end,
				[2] = "You have the musk of three rats. Something is still missing: enter the sewers below the farm of Thais, go one floor further down and step into the dirty puddle.",
				[3] = "You smell like a rat. Now go to the menhir in the sewers and use it. You need a pick to loosen the stone.",
				[4] = function(player)
					return string.format(
						"The way into the hideout is open. Ratcket knows the passage to Rattica, and the lever beside him leads into the labyrinth.\n\nFind the pieces of the Ratvice in Rattica.\n\nPieces found: %d/14.",
						Quests1540.countMarks(player, RAT.Ratvice)
					)
				end,
				[5] = "You found every piece of the Ratvice. The scholar Paratcelsus in Rattica should be able to read them.",
				[6] = "Paratcelsus gave you a Ratstorative Potion for the petrified king Socrates.\n\nClose the four valves of Rattica at the same time to open the portal in the north-west of the lower floor to Ratlantis. The crabs and sharks there guard an Ancient Key for the eastern portal.",
				[7] = "The potion freed Socrates. Talk to the king.",
				[8] = function(player)
					return string.format(
						"Socrates made you a noble of the rats, and the blue portal in the north-east of Rattica accepts you now.\n\nDefeat the aristocrats Ratasha, Rathilda and Rathena.\n\nAristocrats defeated: %d/3.",
						Quests1540.countMarks(player, RAT.Aristocrats)
					)
				end,
				[9] = "The three aristocrats are defeated. The portal behind the throne leads to Rattila and The Greedking.",
				[10] = "The Greedking is defeated. Tell Walton in the Hushwell Asylum that the rats have other worries now.",
				[11] = "Walton knows what happened under Thais. He prefers to stay where he is.",
			},
		},
	},
})

local BANNER = Storage.Quest.Ravyria.BannersReturn

-- One of the five clues about the culprit. The last one leads to the next mission. Returns false when it is not needed.
function Quests1540.bannerClue(player, index, text)
	if player:getStorageValue(BANNER.Mission) ~= 2 or not Quests1540.mark(player, BANNER.Clues, index) then
		return false
	end
	Quests1540.message(player, text)
	if Quests1540.countMarks(player, BANNER.Clues) == 5 then
		player:setStorageValue(BANNER.Mission, 3)
	end
	return true
end

Quests1540.addToLog({
	name = "Banner's Return",
	startStorageId = BANNER.Questline,
	startStorageValue = 1,
	missions = {
		[1] = {
			name = "The Lost Captain",
			storageId = BANNER.Mission,
			missionId = 11202,
			startValue = 1,
			endValue = 8,
			states = {
				[1] = "Onfroi gave you the key to a hideout below a house in Bounac. Captain Banner should be there. Ask how you can join the search for the truth.",
				[2] = function(player)
					local function state(index)
						return bit.band(Quests1540.value(player, BANNER.Clues), bit.lshift(1, index - 1)) ~= 0 and 1 or 0
					end
					return string.format(
						"Captain Banner wants to know who destroyed the Green Lancers.\n\nLieutenant Gaultier in the Hushwell Asylum: %d/1.\nPerpetrator's Plan, in a laboratory behind a cracked wall under Bounac: %d/1.\nPerpetrator's Location, an inscription in the Bloodfire Gorge on the Isle of Ada: %d/1.\nPerpetrator's Identity, from Kesar The Younger and then from Onfroi: %d/2.",
						state(1),
						state(2),
						state(3),
						state(4) + state(5)
					)
				end,
				[3] = "The name of the culprit is Boson. Tell Captain Banner in the hideout in Bounac.",
				[4] = function(player)
					local orbs = Quests1540.value(player, BANNER.Orbs)
					return string.format(
						"Angler sails to the Onyx Massif. The Ash Sentry in the ashen temple needs the orbs of water and fire.\n\nAngler can fish for jellyfish that carry the orb of water. The empty orb of fire lies in an ornate case above the stairs in the west of the temple; ten bodies of Fire Elementals charge it.\n\nPlaced a watery orb in the ashen temple: %d/1.\nPlaced a fiery orb in the ashen temple: %d/1.\n\nThen ask the Ash Sentry for its behest.",
						orbs % 2,
						math.floor(orbs / 2) % 2
					)
				end,
				[5] = function(player)
					return string.format(
						"The ashen temple is awake. Weaken the citadel of Boson: defeat the Omega Cinderflayers, Moonbreakers and Ramparts of the Darkfire Gorge.\n\nBuilders defeated: %d/25.",
						Quests1540.value(player, BANNER.Builders)
					)
				end,
				[6] = function(player)
					return string.format(
						"The way to Boson is open. The pedestal in the north of the Red Gullet only accepts those who reached Scorch Level 4.\n\nEvery victory in the Red Gullet gives you 3 charges. With 150 charges the Blood Onyx Core calls an Onyx Beast, and its defeat raises the level.\n\nScorch Level: %d/4.\nCharges: %d/150.\n\nCaptain Banner has to survive the fight against Boson.",
						Quests1540.value(player, BANNER.Scorch) + 1,
						Quests1540.value(player, BANNER.Charges)
					)
				end,
				[7] = "Boson is defeated and Captain Banner lives. Talk to the captain at the entrance of the Onyx Massif about the strike.",
				[8] = "The Green Lancers are avenged and the name of Captain Banner is clean.",
			},
		},
		[2] = {
			name = "Boson's Scheme",
			storageId = BANNER.Scheme,
			missionId = 11203,
			startValue = 1,
			endValue = 2,
			states = {
				[1] = function(player)
					return string.format("Captain Banner looks for notes about the scheme of Boson. They are hidden in chests and ashes in the Darkfire Gorge.\n\nNotes found: %d/3.", Quests1540.countMarks(player, BANNER.SchemeClues))
				end,
				[2] = "Captain Banner has all the notes about the scheme of Boson.",
			},
		},
	},
})
