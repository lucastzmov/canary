-- Servidor de teste Ravyria: libera todos os familiares para quem entra.
local lookTypes = {}
do
	local file = io.open(CORE_DIRECTORY .. "/XML/familiars.xml", "r")
	if file then
		local seen = {}
		for lookType in file:read("*a"):gmatch('lookType="(%d+)"') do
			lookType = tonumber(lookType)
			if not seen[lookType] then
				seen[lookType] = true
				lookTypes[#lookTypes + 1] = lookType
			end
		end
		file:close()
	end
end

local unlockAllFamiliars = CreatureEvent("UnlockAllFamiliarsLogin")

function unlockAllFamiliars.onLogin(player)
	for _, lookType in ipairs(lookTypes) do
		player:addFamiliar(lookType)
	end
	return true
end

unlockAllFamiliars:register()
