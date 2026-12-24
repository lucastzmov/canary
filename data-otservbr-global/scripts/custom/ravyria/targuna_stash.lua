-- Targuna tasks "Stash an item" and "Take an item from your stash".
-- The engine has no event for the stash, so its content is compared from time to time while one of the tasks is open.
local TARGUNA = Storage.Quest.Ravyria.Targuna
local INTERVAL = 2000
local LAST_ITEM_ID = 65535

local stowable
local watched = {}

local function stowableIds()
	if not stowable then
		stowable = {}
		for id = 100, LAST_ITEM_ID do
			local itemType = ItemType(id)
			if itemType and itemType:getId() ~= 0 and itemType:isStowable() then
				stowable[#stowable + 1] = id
			end
		end
	end
	return stowable
end

local function countItems(player)
	local total = 0
	for _, id in ipairs(stowableIds()) do
		total = total + player:getStashItemCount(id)
	end
	return total
end

local think = EventCallback("RavyriaTargunaStashTasks")

function think.playerOnThink(player, interval)
	if not player then
		return
	end

	local stashing = player:getStorageValue(TARGUNA.StashItem) == 1
	local taking = player:getStorageValue(TARGUNA.TakeFromStash) == 1
	local playerId = player:getId()
	if not stashing and not taking then
		watched[playerId] = nil
		return
	end

	-- the stash is only reachable from the lockers, which are in protection zones
	local tile = Tile(player:getPosition())
	if not tile or not tile:hasFlag(TILESTATE_PROTECTIONZONE) then
		watched[playerId] = nil
		return
	end

	local data = watched[playerId]
	if not data then
		watched[playerId] = { elapsed = 0, items = countItems(player) }
		return
	end
	data.elapsed = data.elapsed + interval
	if data.elapsed < INTERVAL then
		return
	end
	data.elapsed = 0

	local items = countItems(player)
	if stashing and items > data.items then
		player:setStorageValue(TARGUNA.StashItem, 2)
	elseif taking and items < data.items then
		player:setStorageValue(TARGUNA.TakeFromStash, 2)
	end
	data.items = items
end

think:register()

local logout = CreatureEvent("RavyriaTargunaStashLogout")

function logout.onLogout(player)
	watched[player:getId()] = nil
	return true
end

logout:register()

-- Characters that arrived before these two tasks existed
local login = CreatureEvent("RavyriaTargunaStashLogin")

function login.onLogin(player)
	if player:getStorageValue(TARGUNA.Arrival) == 1 then
		RavyriaIslands.raiseStorage(player, TARGUNA.StashItem, 1)
		RavyriaIslands.raiseStorage(player, TARGUNA.TakeFromStash, 1)
	end
	return true
end

login:register()
