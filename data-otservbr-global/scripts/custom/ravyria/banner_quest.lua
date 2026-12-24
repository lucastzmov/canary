-- Quest "Banner's Return" (15.40) up to the boss: clues, orbs of the ashen temple, Builders and the Red Gullet. Places and steps from
-- TibiaWiki BR and tibia.gg. The hunting grounds stay open for everyone; only the boss asks for the quest.
-- ASSUMED: the texts, the damage that each Scorch Level adds, how the Blood Cinders grow with it, and that level 4 is the last one.
local Q = RavyriaQuests1540
local BANNER = Storage.Quest.Ravyria.BannersReturn

local WATER, FIRE, WIND, EARTH = 1, 2, 3, 4

----------------------------------------------------------------------------------------------------
-- Clues about the culprit
----------------------------------------------------------------------------------------------------

-- The cracked wall in the cellars of Bounac hides a laboratory. The force field behind it leads back.
Q.use({ Position(32455, 32489, 8), Position(32455, 32488, 8) }, function(player)
	if player:getStorageValue(BANNER.Mission) < 2 then
		Q.message(player, "The wall has some cracks.")
		return
	end
	Q.send(player, Position(32455, 32482, 8))
	Q.bannerClue(player, 2, "Between the flasks of the laboratory you find a plan: the Green Lancers were led into a trap.")
end)

Q.stepIn({ Position(32455, 32484, 8) }, function(player)
	Q.send(player, Position(32455, 32490, 8))
end)

-- The inscription is on the rock. The tiles in front of it count too, because the client does not offer to use every wall.
local function readInscription(player)
	Q.bannerClue(player, 3, "You decipher the ancient inscription. It speaks of a citadel on the Onyx Massif.")
end

Q.use({ Position(33793, 32172, 8) }, readInscription)
Q.stepIn({ Position(33792, 32173, 8), Position(33794, 32174, 8), Position(33793, 32175, 8), Position(33794, 32175, 8) }, readInscription)

----------------------------------------------------------------------------------------------------
-- Notes about the scheme of Boson
----------------------------------------------------------------------------------------------------

local notes = {
	{ position = Position(34079, 32852, 6), name = "an unholy book" },
	{ position = Position(34010, 32857, 7), name = "a torn book" },
	{ position = Position(34014, 32832, 6), name = "a parchment" },
}

for index, note in ipairs(notes) do
	Q.use({ note.position }, function(player, item, position)
		if player:getStorageValue(BANNER.Scheme) ~= 1 or not Q.mark(player, BANNER.SchemeClues, index) then
			Q.message(player, "There is nothing of interest here.")
			return
		end
		position:sendMagicEffect(CONST_ME_POFF)
		Q.message(player, string.format("You found %s about the scheme of Boson. Notes found: %d/3.", note.name, Q.countMarks(player, BANNER.SchemeClues)))
	end)
end

----------------------------------------------------------------------------------------------------
-- Orbs of the ashen temple
----------------------------------------------------------------------------------------------------

local EMPTY_ORB = 55824
local FIERY_ORB = 55780
local BODIES = 10

local orbs = {
	[55779] = { index = WATER, position = Position(34055, 32896, 5), name = "watery orb" },
	[FIERY_ORB] = { index = FIRE, position = Position(34058, 32896, 5), name = "fiery orb" },
	[55778] = { index = WIND, position = Position(34058, 32894, 5), name = "floaty orb" },
	[55777] = { index = EARTH, position = Position(34055, 32894, 5), name = "earthen orb" },
}

local function hasOrb(player, index)
	return bit.band(Q.value(player, BANNER.Orbs), bit.lshift(1, index - 1)) ~= 0
end

for id, orb in pairs(orbs) do
	local action = Action()

	function action.onUse(player, item, fromPosition, target, toPosition, isHotkey)
		if toPosition ~= orb.position then
			player:sendCancelMessage("The orb belongs on its pedestal in the ashen temple.")
			return true
		end
		if player:getStorageValue(BANNER.Mission) < 4 then
			Q.message(player, "The pedestal does not react to you.")
			return true
		end
		if not Q.mark(player, BANNER.Orbs, orb.index) then
			Q.message(player, "You already placed this orb.")
			return true
		end
		item:remove(1)
		toPosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		Q.message(player, string.format("You place the %s on its pedestal. Orbs placed: %d/4.", orb.name, Q.countMarks(player, BANNER.Orbs)))
		return true
	end

	action:id(id)
	action:allowFarUse(false)
	action:register()
end

-- Ornate case above the stairs in the west of the temple
Q.use({ Position(34031, 32910, 6) }, function(player, item, position)
	if player:getStorageValue(BANNER.Mission) < 4 or hasOrb(player, FIRE) or player:getItemCount(EMPTY_ORB) > 0 or player:getItemCount(FIERY_ORB) > 0 then
		Q.message(player, "The case is empty.")
		return
	end
	if not player:addItem(EMPTY_ORB, 1, false) then
		Q.message(player, "You need more room to take the orb.")
		return
	end
	position:sendMagicEffect(CONST_ME_MAGIC_RED)
	Q.message(player, "You take an empty orb. The bodies of ten Fire Elementals could fill it.")
end)

local emptyOrb = Action()

function emptyOrb.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if not target or type(target) ~= "userdata" or not target:isItem() or target:getId() ~= MonsterType("Fire Elemental"):corpseId() then
		player:sendCancelMessage("You have to use it on the body of a Fire Elemental.")
		return true
	end
	if target:getCustomAttribute("ravyria-drained") then
		Q.message(player, "There is no fire left in this body.")
		return true
	end
	target:setCustomAttribute("ravyria-drained", true)
	toPosition:sendMagicEffect(CONST_ME_FIREAREA)
	local charge = (item:getCustomAttribute("ravyria-charge") or 0) + 1
	if charge < BODIES then
		item:setCustomAttribute("ravyria-charge", charge)
		Q.message(player, string.format("The orb absorbs the fire: %d/%d.", charge, BODIES))
		return true
	end
	item:removeCustomAttribute("ravyria-charge")
	item:transform(FIERY_ORB)
	Q.message(player, "The orb is full of fire now.")
	return true
end

emptyOrb:id(EMPTY_ORB)
emptyOrb:register()

-- Small boat to the island of the Ashen Beast
Q.use({ Position(34099, 32928, 7), Position(34101, 32928, 7) }, function(player)
	if not player:kv():scoped("ravyria"):get("ashen-beast-boat") then
		Q.message(player, "The boat belongs to Angler. Ask about the last haul first.")
		return
	end
	Q.send(player, Position(33998, 32880, 7))
end)

----------------------------------------------------------------------------------------------------
-- Red Gullet: Scorch Level, Blood Cinders and the Blood Onyx Core
----------------------------------------------------------------------------------------------------

local MAX_SCORCH = 3 -- steps above level 1
local CHARGES = 150
local CHARGES_PER_KILL = 3
local BUILDERS = 25
local builders = { ["Omega Cinderflayer"] = true, ["Omega Moonbreaker"] = true, ["Omega Rampart"] = true }
local CORE = 55340
local corePosition = Position(34040, 32768, 8)
local ICON = "ravyria-scorch"

local gullet = Zone("ravyria.red-gullet")
gullet:addArea(Position(34030, 32750, 8), Position(34102, 32832, 10))

local rings = { [55236] = 55237, [55242] = 55243, [55244] = 55245, [55555] = 55556 } -- asleep = awake
local awakeRings = {}
for asleep, awake in pairs(rings) do
	awakeRings[awake] = asleep
end

-- The items have no transformEquipTo and transformDeEquipTo, because a worn ring has to change when its owner enters or leaves.
-- Changing the id of a worn ring does not give its bonus, so a new ring with the same duration takes its place.
local function changeWornRing(player, ring, id)
	local item = Game.createItem(id, 1)
	local duration = ring:getAttribute(ITEM_ATTRIBUTE_DURATION)
	if duration and duration > 0 then
		item:setAttribute(ITEM_ATTRIBUTE_DURATION, duration)
	end
	ring:remove()
	player:addItemEx(item, true, CONST_SLOT_RING)
	if awakeRings[id] then
		item:decay()
	end
end

local function inGullet(creature)
	return gullet:isInZone(creature:getPosition())
end

local function updateIcon(player)
	player:setIcon(ICON, CreatureIconCategory_Quests, CreatureIconQuests_Fire, Q.value(player, BANNER.Scorch) + 1)
end

local gulletEvent = ZoneEvent(gullet)

function gulletEvent.afterEnter(_zone, creature)
	local player = creature:getPlayer()
	if player then
		player:registerEvent("RavyriaScorch")
		updateIcon(player)
	elseif creature:isMonster() and not creature:getMaster() then
		-- the creatures of the Red Gullet leave Blood Cinders instead of loot
		creature:setDropLoot(false)
	end
end

function gulletEvent.afterLeave(_zone, creature)
	local player = creature:getPlayer()
	if not player then
		return
	end
	player:unregisterEvent("RavyriaScorch")
	player:removeIcon(ICON)
	local ring = player:getSlotItem(CONST_SLOT_RING)
	if ring and awakeRings[ring:getId()] then
		changeWornRing(player, ring, awakeRings[ring:getId()])
	end
end

gulletEvent:register()

-- The rings of the Gullet wake up inside
local ringCheck = GlobalEvent("RavyriaGulletRings")

function ringCheck.onThink(interval)
	for _, player in ipairs(gullet:getPlayers()) do
		local ring = player:getSlotItem(CONST_SLOT_RING)
		if ring and rings[ring:getId()] then
			changeWornRing(player, ring, rings[ring:getId()])
			player:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
		end
	end
	return true
end

ringCheck:interval(2000)
ringCheck:register()

-- and fall asleep when they are taken off
local ringOff = EventCallback("RavyriaGulletRingOff")

function ringOff.playerOnItemMoved(player, item, count, fromPosition, toPosition, fromCylinder, toCylinder)
	if awakeRings[item:getId()] and not (toPosition.x == CONTAINER_POSITION and toPosition.y == CONST_SLOT_RING) then
		local duration = item:getAttribute(ITEM_ATTRIBUTE_DURATION)
		item:transform(awakeRings[item:getId()])
		item:setAttribute(ITEM_ATTRIBUTE_DURATION, duration)
	end
end

ringOff:register()

local scorch = CreatureEvent("RavyriaScorch")

function scorch.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType == COMBAT_HEALING or not attacker or not attacker:isMonster() or attacker:getMaster() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end
	local factor = 1 + 0.1 * Q.value(creature, BANNER.Scorch)
	return math.floor(primaryDamage * factor), primaryType, math.floor(secondaryDamage * factor), secondaryType
end

scorch:register()

local core = GlobalEvent("RavyriaBloodOnyxCore")

function core.onStartup()
	local tile = Tile(corePosition)
	if tile and not tile:getItemById(CORE) then
		local item = Game.createItem(CORE, 1, corePosition)
		if item then
			item:setActionId(IMMOVABLE_ACTION_ID)
		end
	end
	return true
end

core:register()

local onyxBeast -- id of the living one

Q.use({ corePosition }, function(player)
	if Q.value(player, BANNER.Scorch) >= MAX_SCORCH then
		Q.message(player, "The core cannot heat you up any further.")
		return
	end
	local charges = Q.value(player, BANNER.Charges)
	if charges < CHARGES then
		Q.message(player, string.format("The core needs %d charges. You have %d.", CHARGES, charges))
		return
	end
	if onyxBeast and Monster(onyxBeast) then
		Q.message(player, "The Onyx Beast is already here.")
		return
	end
	local position = Q.freeTile(Position(corePosition.x - 3, corePosition.y - 3, corePosition.z), Position(corePosition.x + 3, corePosition.y + 3, corePosition.z))
	local beast = position and Game.createMonster("Onyx Beast", position, true, true)
	if not beast then
		return
	end
	onyxBeast = beast:getId()
	player:setStorageValue(BANNER.Charges, 0)
	corePosition:sendMagicEffect(CONST_ME_FIREAREA)
	position:sendMagicEffect(CONST_ME_GROUNDSHAKER)
	Q.message(player, "The core calls an Onyx Beast!")
end)

local kills = EventCallback("RavyriaBannersReturnOnKill")

function kills.playerOnKill(player, monster)
	if not player or not monster or not monster:isMonster() or monster:getMaster() then
		return
	end
	local name = monster:getName()
	if name == "Onyx Beast" then
		local value = Q.value(player, BANNER.Scorch)
		player:setStorageValue(BANNER.Charges, 0)
		if value < MAX_SCORCH then
			player:setStorageValue(BANNER.Scorch, value + 1)
			Q.message(player, string.format("Your Scorch Level rises to %d/4.", value + 2))
			if inGullet(player) then
				updateIcon(player)
			end
		end
		return
	end

	if not builders[name] then
		return
	end
	local defeated = Q.value(player, BANNER.Builders)
	if defeated < BUILDERS and player:getStorageValue(BANNER.Questline) >= 1 then
		player:setStorageValue(BANNER.Builders, defeated + 1)
		if defeated + 1 == BUILDERS and player:getStorageValue(BANNER.Mission) == 5 then
			player:setStorageValue(BANNER.Mission, 6)
			Q.message(player, "You defeated 25 Builders. The way to Boson is open.")
		end
	end
	if inGullet(monster) then
		local level = Q.value(player, BANNER.Scorch) + 1
		Q.bloodCinders.add(player, math.random(level, 2 * level))
		local charges = Q.value(player, BANNER.Charges)
		if level <= MAX_SCORCH and charges < CHARGES then
			player:setStorageValue(BANNER.Charges, math.min(charges + CHARGES_PER_KILL, CHARGES))
			if charges + CHARGES_PER_KILL >= CHARGES then
				Q.message(player, "You have enough charges for the Blood Onyx Core.")
			end
		end
	end
end

kills:register()

----------------------------------------------------------------------------------------------------
-- Volcanic Charge and Dark Shackles: they work when they are thrown on the floor of the Red Gullet
----------------------------------------------------------------------------------------------------

local VOLCANIC_CHARGE, VOLCANIC_CHARGE_FIELD = 55246, 55247
local SHACKLES = 55251
local SHACKLES_ACTION = 48251

local function monstersAround(position, range)
	local result = {}
	for _, creature in ipairs(Game.getSpectators(position, false, false, range, range, range, range)) do
		if creature:isMonster() and not creature:getMaster() then
			result[#result + 1] = creature
		end
	end
	return result
end

local function explode(playerId, position, left)
	for x = -1, 1 do
		for y = -1, 1 do
			Position(position.x + x, position.y + y, position.z):sendMagicEffect(CONST_ME_EXPLOSIONAREA)
		end
	end
	local player = Player(playerId)
	for _, monster in ipairs(monstersAround(position, 1)) do
		doTargetCombatHealth(player or 0, monster, COMBAT_FIREDAMAGE, -25000, -25000, CONST_ME_NONE)
	end
	if left > 1 then
		addEvent(explode, 6000, playerId, position, left - 1)
		return
	end
	local tile = Tile(position)
	local field = tile and tile:getItemById(VOLCANIC_CHARGE_FIELD)
	if field then
		field:remove()
	end
end

local function removeShackles(position)
	local tile = Tile(position)
	for _, item in ipairs(tile and tile:getItems() or {}) do
		if item:getId() == SHACKLES and item:getActionId() == SHACKLES_ACTION then
			item:remove()
			return
		end
	end
end

local slowed = {} -- by monster id

local function slow(monster)
	local id = monster:getId()
	if slowed[id] then
		return
	end
	local delta = math.floor(monster:getBaseSpeed() / 2)
	slowed[id] = true
	monster:changeSpeed(-delta)
	monster:getPosition():sendMagicEffect(CONST_ME_SMALLCLOUDS)
	addEvent(function()
		slowed[id] = nil
		local target = Monster(id)
		if target then
			target:changeSpeed(delta)
		end
	end, 10000)
end

local thrown = EventCallback("RavyriaGulletThrownItems")

function thrown.playerOnItemMoved(player, item, count, fromPosition, toPosition, fromCylinder, toCylinder)
	local id = item:getId()
	if (id ~= VOLCANIC_CHARGE and id ~= SHACKLES) or toPosition.x == CONTAINER_POSITION or item:getActionId() == SHACKLES_ACTION or not gullet:isInZone(toPosition) then
		return
	end
	local tile = Tile(toPosition)
	local onFloor = tile and tile:getItemById(id)
	if not onFloor then
		return
	end
	onFloor:remove(1)
	if id == VOLCANIC_CHARGE then
		Game.createItem(VOLCANIC_CHARGE_FIELD, 1, toPosition)
		addEvent(explode, 1000, player:getId(), Position(toPosition.x, toPosition.y, toPosition.z), 3)
		return
	end
	-- 16 pieces, four by four
	for x = -1, 2 do
		for y = -1, 2 do
			local position = Position(toPosition.x + x, toPosition.y + y, toPosition.z)
			local floor = Tile(position)
			if floor and floor:getGround() and not floor:hasFlag(TILESTATE_BLOCKSOLID) then
				local piece = Game.createItem(SHACKLES, 1, position)
				if piece then
					piece:setActionId(SHACKLES_ACTION)
					addEvent(removeShackles, 10000, position)
				end
				local creature = floor:getTopCreature()
				if creature and creature:isMonster() and not creature:getMaster() then
					slow(creature)
				end
			end
		end
	end
end

thrown:register()

-- The pieces on the floor belong to the trap and cannot be picked up again
local pieces = EventCallback("RavyriaGulletShacklePieces")

function pieces.playerOnMoveItem(player, item)
	return item:getActionId() ~= SHACKLES_ACTION
end

pieces:register()

local shackles = MoveEvent()

function shackles.onStepIn(creature, item, position, fromPosition)
	if creature:isMonster() and not creature:getMaster() then
		slow(creature)
	end
	return true
end

shackles:type("stepin")
shackles:aid(SHACKLES_ACTION)
shackles:register()
