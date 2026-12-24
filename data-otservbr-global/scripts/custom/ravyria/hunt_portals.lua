-- Portals of hunts of 13.30, 13.40, 15.10, 15.20, 15.30 and 15.40.
-- They have no quest requirement.

-- Teleport items that come from the map without a destination
local portals = {
	-- Norcferatu Fortress: gate of the inner court, where the stairs to the Norcferatu Dungeons are
	{ from = Position(32912, 31431, 7), to = Position(32912, 31430, 7) },
	{ from = Position(32912, 31429, 7), to = Position(32912, 31432, 7) },

	-- Forgotten Crypt and Unhallowed Crypt, under the Draconia tunnels
	{ from = Position(32821, 31533, 10), to = Position(32881, 31599, 11) },
	{ from = Position(32881, 31598, 11), to = Position(32821, 31534, 10) },
	{ from = Position(32823, 31533, 10), to = Position(32936, 31546, 13) },
	{ from = Position(32936, 31545, 13), to = Position(32823, 31534, 10) },

	-- Radiant Skyhold and Radiant Ascendancy: beam in Thalassara
	{ from = Position(34054, 32655, 6), to = Position(33987, 32639, 6) },
	{ from = Position(33988, 32639, 6), to = Position(34054, 32656, 6) },

	-- Portals beside Wayland Smythers: hall of the Make Believe bosses
	{ from = Position(33973, 32632, 6), to = Position(34328, 32327, 4) },
	{ from = Position(33973, 32636, 6), to = Position(34328, 32327, 4) },
	{ from = Position(33973, 32640, 6), to = Position(34328, 32327, 4) },

	-- Rattica (15.40): way out to the rat hideout, and the way back of the Greed Dimension. The portal at the west end of the lower floor,
	-- which leads to the Greed Dimension or to Ratlantis, is in rat_quest.lua.
	{ from = Position(32443, 32316, 10), to = Position(32379, 32291, 9) },
	{ from = Position(32223, 32201, 14), to = Position(32298, 32299, 14) },
}

local startup = GlobalEvent("HuntPortals")
function startup.onStartup()
	for _, portal in ipairs(portals) do
		local tile = Tile(portal.from)
		local found = false
		for _, item in ipairs(tile and tile:getItems() or {}) do
			if item:isTeleport() then
				item:setDestination(portal.to)
				found = true
			end
		end
		if not found then
			logger.warn("[HuntPortals] no teleport at {}", portal.from:toString())
		end
	end
	return true
end
startup:register()

-- Other items that take the player away when stepped on
local steps = {
	-- Bulltaur Lair, under the cemetery of the Plains of Havoc
	{ from = Position(32799, 32365, 8), to = Position(32874, 32375, 8) },
	{ from = Position(32875, 32376, 8), to = Position(32800, 32366, 8) },

	-- Podzilla: vortex of the ground floor and the way back
	{ from = Position(33815, 31997, 7), to = Position(33826, 31999, 8) },
	{ from = Position(33825, 32000, 8), to = Position(33815, 31998, 7) },

	-- Forgotten Crypt <-> Forsaken Crypt
	{ from = Position(32881, 31594, 11), to = Position(32874, 31629, 11) },
	{ from = Position(32874, 31628, 11), to = Position(32881, 31595, 11) },
}

for _, step in ipairs(steps) do
	local moveEvent = MoveEvent()

	function moveEvent.onStepIn(creature, item, position, fromPosition)
		local player = creature:getPlayer()
		if not player then
			return true
		end

		player:teleportTo(step.to)
		step.to:sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end

	moveEvent:type("stepin")
	moveEvent:position(step.from)
	moveEvent:register()
end
