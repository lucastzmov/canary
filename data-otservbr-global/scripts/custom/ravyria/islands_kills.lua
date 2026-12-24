-- Newhaven and Targuna: monsters that count for the quests. Everyone who gets the kill (also in a party) gets the progress.
local NEWHAVEN = Storage.Quest.Ravyria.Newhaven
local TARGUNA = Storage.Quest.Ravyria.Targuna

local function count(player, mission, step, storage, required, message)
	if player:getStorageValue(mission) ~= step then
		return
	end
	local kills = math.max(player:getStorageValue(storage), 0)
	if kills >= required then
		return
	end
	player:setStorageValue(storage, kills + 1)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format(message, kills + 1, required))
end

local function muglex(player)
	count(player, NEWHAVEN.ProtectTheVillage, 1, NEWHAVEN.MuglexKills, 20, "Muglex goblin slain. (%d/%d)")
end

local function pirate(player)
	count(player, TARGUNA.Treasure, 2, TARGUNA.PirateKills, 20, "Pirate slain. (%d/%d)")
end

local kills = {
	["muglex clan assassin"] = muglex,
	["muglex clan footman"] = muglex,
	["muglex clan chief"] = muglex,
	["pirate cook"] = pirate,
	["pirate gunner"] = pirate,
	["pirate navigator"] = pirate,
	["pirate quartermaster"] = pirate,
	["sea captain"] = pirate,
	["lizard commander"] = function(player)
		if player:getStorageValue(TARGUNA.AncientEnemy) == 2 and player:getStorageValue(TARGUNA.CommanderKilled) ~= 1 then
			player:setStorageValue(TARGUNA.CommanderKilled, 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated the Lizard Commander! Report back to Lizzie on Targuna.")
		end
	end,
	["herald of fire"] = function(player)
		local mission = player:getStorageValue(TARGUNA.BurningHeart)
		if mission >= 1 and mission < 3 then
			player:setStorageValue(TARGUNA.HeraldKilled, 1)
			player:setStorageValue(TARGUNA.BurningHeart, 3)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have defeated the Herald of Fire! Use the portal to the south and report back to Emiliana on Targuna.")
		end
	end,
}

local callback = EventCallback("RavyriaIslandsOnKill")

function callback.playerOnKill(player, monster)
	local onKill = player and monster and kills[monster:getName():lower()]
	if onKill and not monster:getMaster() then
		onKill(player)
	end
end

callback:register()
