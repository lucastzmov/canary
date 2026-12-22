-- Servidor de teste Ravyria: libera todos os outfits com os dois addons para quem entra.
local lookTypes = {}
do
	local file = io.open(CORE_DIRECTORY .. "/XML/outfits.xml", "r")
	if file then
		local seen = {}
		for lookType in file:read("*a"):gmatch('looktype="(%d+)"') do
			lookType = tonumber(lookType)
			if not seen[lookType] then
				seen[lookType] = true
				lookTypes[#lookTypes + 1] = lookType
			end
		end
		file:close()
	end
end

local unlockAllOutfits = CreatureEvent("UnlockAllOutfitsLogin")

function unlockAllOutfits.onLogin(player)
	for _, lookType in ipairs(lookTypes) do
		player:addOutfitAddon(lookType, 3)
	end
	return true
end

unlockAllOutfits:register()
