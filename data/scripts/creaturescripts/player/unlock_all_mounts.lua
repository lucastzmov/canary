-- Servidor de teste Ravyria: libera todas as montarias para quem entra.
local mountIds = {}
do
	local file = io.open(CORE_DIRECTORY .. "/XML/mounts.xml", "r")
	if file then
		for mountId in file:read("*a"):gmatch('<mount%s+id="(%d+)"') do
			mountIds[#mountIds + 1] = tonumber(mountId)
		end
		file:close()
	end
end

local unlockAllMounts = CreatureEvent("UnlockAllMountsLogin")

function unlockAllMounts.onLogin(player)
	for _, mountId in ipairs(mountIds) do
		player:addMount(mountId)
	end
	return true
end

unlockAllMounts:register()
