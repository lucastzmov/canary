-- Herald of Fire, boss of the quest "Burning Heart": lever, immunity on fire fields, floor plates and way out.
local TARGUNA = Storage.Quest.Ravyria.Targuna

local FIRE_FIELDS = { 2118, 2119, 2120 }
local PLATE_UNTOUCHED = 53096
local PLATE_PRESSED = 53095
local PORTAL = 25051

local bossName = "Herald of Fire"
local bossPosition = Position(32496, 32656, 15)
local portalPosition = Position(32496, 32661, 15)
local entrance = Position(32418, 32686, 13)
local leverRoom = Position(32435, 32655, 15)
local area = { from = Position(32487, 32649, 15), to = Position(32504, 32664, 15) }
local plates = {
	Position(32496, 32649, 15),
	Position(32503, 32656, 15),
	Position(32496, 32663, 15),
}

local function removePortal()
	local tile = Tile(portalPosition)
	local portal = tile and tile:getItemById(PORTAL)
	if portal then
		portal:remove()
	end
end

local function resetPlates()
	for _, position in ipairs(plates) do
		local tile = Tile(position)
		local plate = tile and tile:getItemById(PLATE_PRESSED)
		if plate then
			plate:transform(PLATE_UNTOUCHED)
		end
	end
end

local function clearFire()
	for x = area.from.x, area.to.x do
		for y = area.from.y, area.to.y do
			local tile = Tile(Position(x, y, area.from.z))
			if tile then
				for _, id in ipairs(FIRE_FIELDS) do
					local field = tile:getItemById(id)
					if field then
						field:remove()
					end
				end
			end
		end
	end
end

local playerPositions = {}
for index = 0, 4 do
	playerPositions[#playerPositions + 1] = {
		pos = Position(32435, 32654 + index, 15),
		teleport = Position(32494 + index, 32661, 15),
		effect = CONST_ME_TELEPORT,
	}
end

local lever = BossLever({
	boss = {
		name = bossName,
		createFunction = function()
			removePortal()
			resetPlates()
			clearFire()
			return Game.createMonster(bossName, bossPosition, true, true)
		end,
	},
	requiredLevel = 12,
	timeToFightAgain = 0,
	-- the boss has no boss cooldown: a character that loses may try again
	disableCooldown = true,
	timeToDefeat = 10 * 60,
	playerPositions = playerPositions,
	specPos = area,
	exit = leverRoom,
	onUseExtra = function(player)
		if player:getStorageValue(TARGUNA.BurningHeart) < 2 then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Everyone must have talked to Emiliana in the Crimson Court before facing the Herald of Fire.")
			return false
		end
		return true
	end,
})
lever:position(Position(32435, 32653, 15))
lever:register()

-- He takes no damage while he stands in fire; the plates put the fire out
local immunity = CreatureEvent("RavyriaHeraldImmunity")

function immunity.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if primaryType ~= COMBAT_HEALING then
		local tile = Tile(creature:getPosition())
		for _, id in ipairs(FIRE_FIELDS) do
			if tile and tile:getItemById(id) then
				creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
				return 0, primaryType, 0, secondaryType
			end
		end
	end
	return primaryDamage, primaryType, secondaryDamage, secondaryType
end

immunity:register()

local plate = MoveEvent()

function plate.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	local tile = player and Tile(position)
	local untouched = tile and tile:getItemById(PLATE_UNTOUCHED)
	if not untouched then
		return true
	end
	untouched:transform(PLATE_PRESSED)
	player:say("Click!", TALKTYPE_MONSTER_SAY, false, nil, position)
	for _, platePosition in ipairs(plates) do
		local plateTile = Tile(platePosition)
		if plateTile and plateTile:getItemById(PLATE_UNTOUCHED) then
			return true
		end
	end
	resetPlates()
	clearFire()
	return true
end

plate:type("stepin")
for _, position in ipairs(plates) do
	plate:position(position)
end
plate:register()

-- Portal that appears after his death, and the catalyst that he drops for the first kill of a character
local CATALYST = 54266

local death = EventCallback("RavyriaHeraldLoot")

function death.monsterOnDropLoot(monster, corpse)
	if not monster or monster:getName() ~= bossName then
		return
	end
	local tile = Tile(portalPosition)
	if tile and not tile:getItemById(PORTAL) then
		Game.createItem(PORTAL, 1, portalPosition)
		portalPosition:sendMagicEffect(CONST_ME_TELEPORT)
	end
	clearFire()
	local player = corpse and Player(corpse:getCorpseOwner())
	if player and player:getStorageValue(TARGUNA.HeraldCatalyst) ~= 1 then
		player:setStorageValue(TARGUNA.HeraldCatalyst, 1)
		corpse:addItem(CATALYST, 1)
	end
end

death:register()

-- Way out of his room: to the entrance of the Crimson Court after his death, otherwise back to the lever
local exits = MoveEvent()

function exits.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	if position == portalPosition then
		local tile = Tile(position)
		if not tile or not tile:getItemById(PORTAL) then
			return true
		end
		player:teleportTo(entrance)
	else
		player:teleportTo(leverRoom)
	end
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

exits:type("stepin")
exits:position(portalPosition)
exits:position(Position(32489, 32656, 15))
exits:register()
