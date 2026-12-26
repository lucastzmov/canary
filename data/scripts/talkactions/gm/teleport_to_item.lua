-- RAVYRIA: /item <name or id> teleports to an item placed on the map. Use the same command again, or only /item, to go to the next place.
-- The positions come from the map files, read in small parts so the server does not freeze. Items created by scripts are not found.
local teleportToItem = TalkAction("/item")

local ffi = require("ffi")
local bytePointer = ffi.typeof("const uint8_t*")

local CHUNK_SIZE = 4 * 1024 * 1024
local HEADER_SIZE = 64 -- enough for the header of any node, with the escapes
local CHUNK_INTERVAL = 50 -- ms, the shortest that addEvent accepts
local CELL_SIZE = 10 -- items closer than this count as one place
local MAX_PLACES = 2000
local CUSTOM_MAPS = {
	"make-believe",
	"otservbr-custom",
	"ravyria-hunts-13",
	"ravyria-hunts-15",
	"ravyria-hunts-1540",
	"ravyria-newhaven",
	"ravyria-targuna",
}

local NODE_START, NODE_END, NODE_ESCAPE = 0xFE, 0xFF, 0xFD
local NODE_TILE_AREA, NODE_TILE, NODE_ITEM, NODE_HOUSE_TILE = 4, 5, 6, 14
local ATTRIBUTE_FLAGS, ATTRIBUTE_ITEM = 3, 9

local placesCache = {}
local lastSearch = {}
local searching = false

local function readByte(data, index)
	local value = data[index]
	if value == NODE_ESCAPE then
		return data[index + 1], index + 2
	end
	return value, index + 1
end

local function readU16(data, index)
	local low, high
	low, index = readByte(data, index)
	high, index = readByte(data, index)
	return low + high * 256, index
end

local function addPlace(state, x, y, z, itemId)
	local key = string.format("%d:%d:%d", math.floor(x / CELL_SIZE), math.floor(y / CELL_SIZE), z)
	if not state.cells[key] then
		state.cells[key] = true
		table.insert(state.places, { x = x, y = y, z = z, itemId = itemId })
	end
end

-- Reads one part of a map file and returns how many bytes were used
local function parseChunk(state, chunk, isLast)
	local data = ffi.cast(bytePointer, chunk)
	local size = #chunk
	local limit = isLast and size or size - HEADER_SIZE
	local wanted = state.wanted
	local index = 0
	while index < limit do
		local value = data[index]
		if value == NODE_ESCAPE then
			index = index + 2
		elseif value == NODE_END then
			state.depth = state.depth - 1
			index = index + 1
		elseif value == NODE_START then
			state.depth = state.depth + 1
			local nodeType = data[index + 1]
			local cursor = index + 2
			if nodeType == NODE_ITEM then
				if state.depth == state.tileDepth + 1 then
					local itemId = readU16(data, cursor)
					if wanted[itemId] == 1 then
						addPlace(state, state.x, state.y, state.areaZ, itemId)
					end
				end
			elseif nodeType == NODE_TILE or nodeType == NODE_HOUSE_TILE then
				local offsetX, offsetY
				offsetX, cursor = readByte(data, cursor)
				offsetY, cursor = readByte(data, cursor)
				state.x, state.y = state.areaX + offsetX, state.areaY + offsetY
				state.tileDepth = state.depth
				if nodeType == NODE_HOUSE_TILE then
					for _ = 1, 4 do
						_, cursor = readByte(data, cursor)
					end
				end
				local attribute = data[cursor]
				if attribute == ATTRIBUTE_FLAGS then
					cursor = cursor + 1
					for _ = 1, 4 do
						_, cursor = readByte(data, cursor)
					end
					attribute = data[cursor]
				end
				if attribute == ATTRIBUTE_ITEM then
					local itemId = readU16(data, cursor + 1)
					if wanted[itemId] == 1 then
						addPlace(state, state.x, state.y, state.areaZ, itemId)
					end
				end
			elseif nodeType == NODE_TILE_AREA then
				state.areaX, cursor = readU16(data, cursor)
				state.areaY, cursor = readU16(data, cursor)
				state.areaZ = readByte(data, cursor)
			end
			index = index + 2
		else
			index = index + 1
		end
	end
	return index
end

local function finishSearch(state)
	if state.file then
		state.file:close()
		state.file = nil
	end
	searching = false
end

local function searchStep(state)
	if not state.file then
		state.fileIndex = state.fileIndex + 1
		local path = state.files[state.fileIndex]
		if not path or #state.places >= MAX_PLACES then
			finishSearch(state)
			placesCache[state.key] = state.places
			state.callback(state.places)
			return
		end

		state.file = io.open(path, "rb")
		state.offset = 4 -- file identifier
		state.depth, state.tileDepth = 0, -10
		state.areaX, state.areaY, state.areaZ, state.x, state.y = 0, 0, 0, 0, 0
	end

	if state.file then
		state.file:seek("set", state.offset)
		local chunk = state.file:read(CHUNK_SIZE)
		local isLast = not chunk or #chunk < CHUNK_SIZE
		if chunk then
			state.offset = state.offset + parseChunk(state, chunk, isLast)
		end
		if isLast or #state.places >= MAX_PLACES then
			state.file:close()
			state.file = nil
		end
	end

	addEvent(function()
		local ok, errorMessage = pcall(searchStep, state)
		if not ok then
			finishSearch(state)
			logger.error("[/item] - Search failed: {}", errorMessage)
		end
	end, CHUNK_INTERVAL)
end

-- An id gives one item. A name gives every item with that name or, if there is none, every item that has it as part of the name
local function getItemIds(param)
	local id = tonumber(param)
	if id then
		return ItemType(id):getId() ~= 0 and { id } or {}
	end

	local exact, partial = {}, {}
	for itemId = 100, 65535 do
		local itemType = ItemType(itemId)
		if itemType:getId() ~= 0 then
			local name = itemType:getName():lower()
			if name == param then
				table.insert(exact, itemId)
			elseif name:find(param, 1, true) then
				table.insert(partial, itemId)
			end
		end
	end
	return #exact > 0 and exact or partial
end

local function goToNext(player, search)
	local total = #search.places
	for _ = 1, total do
		search.index = search.index % total + 1
		local place = search.places[search.index]
		local position = Position(place.x, place.y, place.z)
		local tile = Tile(position)
		-- skips what changed since the map was loaded
		if tile and tile:getItemById(place.itemId) then
			player:teleportTo(position)
			local name = ItemType(place.itemId):getName()
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Place %d/%d%s: %s (%d) at %d, %d, %d.", search.index, total, total >= MAX_PLACES and "+" or "", name ~= "" and name or "item", place.itemId, place.x, place.y, place.z))
			return
		end
	end
	player:sendCancelMessage("This item is not on the map.")
end

local function startSearch(player, key, places)
	local from = player:getPosition()
	local function distance(place)
		return math.max(math.abs(place.x - from.x), math.abs(place.y - from.y)) + math.abs(place.z - from.z)
	end

	local sorted = {}
	for _, place in ipairs(places) do
		table.insert(sorted, place)
	end
	table.sort(sorted, function(a, b)
		return distance(a) < distance(b)
	end)

	local search = { key = key, places = sorted, index = 0 }
	lastSearch[player:getGuid()] = search
	goToNext(player, search)
end

function teleportToItem.onSay(player, words, param)
	-- create log
	logCommand(player, words, param)

	local key = param:lower():trim()
	local search = lastSearch[player:getGuid()]
	if key == "" and not search then
		player:sendCancelMessage("Usage: /item name or id")
		return true
	end

	if search and (key == "" or key == search.key) then
		goToNext(player, search)
		return true
	end

	if placesCache[key] then
		startSearch(player, key, placesCache[key])
		return true
	end

	if searching then
		player:sendCancelMessage("Another search is running, try again in a few seconds.")
		return true
	end

	local itemIds = getItemIds(key)
	if #itemIds == 0 then
		player:sendCancelMessage("There is no item with that id or name.")
		return true
	end

	local wanted = ffi.new("uint8_t[65536]")
	for _, itemId in ipairs(itemIds) do
		wanted[itemId] = 1
	end

	local world = configManager.getString(configKeys.DATA_DIRECTORY) .. "/world/"
	local files = { world .. configManager.getString(configKeys.MAP_NAME) .. ".otbm" }
	for _, mapName in ipairs(CUSTOM_MAPS) do
		table.insert(files, world .. "custom/" .. mapName .. ".otbm")
	end

	local playerId = player:getId()
	searching = true
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Searching the map, wait a few seconds...")
	searchStep({
		key = key,
		wanted = wanted,
		files = files,
		fileIndex = 0,
		cells = {},
		places = {},
		callback = function(places)
			local searchPlayer = Player(playerId)
			if searchPlayer then
				startSearch(searchPlayer, key, places)
			end
		end,
	})
	return true
end

teleportToItem:separator(" ")
teleportToItem:groupType("gamemaster")
teleportToItem:register()
