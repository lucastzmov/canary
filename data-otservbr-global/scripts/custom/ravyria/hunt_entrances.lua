-- Entrances used by hunts of 13.30, 13.40, 15.10, 15.20 and 15.40: using the object takes the player to the destination.
-- They have no quest requirement.
local entrances = {
	-- Iksupan: old temple <-> Waterways, Last Stand, Undercity and Occupied Sanctuary
	{ from = Position(34038, 31726, 10), to = Position(34000, 31733, 9), effect = CONST_ME_TELEPORT },
	{ from = Position(34000, 31732, 9), to = Position(34038, 31727, 10), effect = CONST_ME_TELEPORT },

	-- Podzilla: steering wheel of the ship, back to Edron (Captain Seahorse takes the player there)
	{ from = Position(33860, 32011, 5), to = Position(33173, 31764, 6), effect = CONST_ME_WATERSPLASH },
	{ from = Position(33860, 32012, 5), to = Position(33173, 31764, 6), effect = CONST_ME_WATERSPLASH },
	{ from = Position(33861, 32012, 5), to = Position(33173, 31764, 6), effect = CONST_ME_WATERSPLASH },

	-- Book World: book in Edron, the four chapters and the way back of each one
	{ from = Position(33185, 31794, 7), to = Position(32520, 32514, 8), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32522, 32512, 8), to = Position(33185, 31795, 7), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32526, 32512, 8), to = Position(32526, 32513, 9), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32536, 32512, 8), to = Position(32552, 32595, 10), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32540, 32512, 8), to = Position(32585, 32558, 11), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32526, 32512, 9), to = Position(32520, 32514, 8), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32552, 32594, 10), to = Position(32520, 32514, 8), effect = CONST_ME_OPENING_MAGIC_BOOK },
	{ from = Position(32585, 32557, 11), to = Position(32520, 32514, 8), effect = CONST_ME_OPENING_MAGIC_BOOK },

	-- Isle of Ada: ropes of the fishing boat, south of Bounac's castle and on the island pier
	{ from = Position(32393, 32513, 7), to = Position(33875, 32249, 7), effect = CONST_ME_WATERSPLASH },
	{ from = Position(33874, 32250, 7), to = Position(32395, 32511, 7), effect = CONST_ME_WATERSPLASH },

	-- Asura Citadel: rocks with moon paintings on the way in, tide veil on the way back
	{ from = Position(33894, 32713, 7), to = Position(33893, 32713, 8), effect = CONST_ME_TELEPORT },
	{ from = Position(33893, 32714, 8), to = Position(33893, 32713, 7), effect = CONST_ME_TELEPORT },

	-- Rattica: lever of the rat hideout, under the farm of Thais
	{ from = Position(32378, 32292, 9), to = Position(32441, 32317, 10), effect = CONST_ME_TELEPORT },
}

-- Isle of Ada: secret passages in the castle walls, crossed from north to south or from south to north
local passages = {
	Position(33865, 32112, 5),
	Position(33877, 32115, 4),
}

for _, entrance in ipairs(entrances) do
	local action = Action()

	function action.onUse(player, item, fromPosition, target, toPosition, isHotkey)
		player:teleportTo(entrance.to)
		entrance.to:sendMagicEffect(entrance.effect)
		return true
	end

	action:position(entrance.from)
	action:register()
end

local passage = Action()

function passage.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local offset = player:getPosition().y < fromPosition.y and 1 or -1
	local destination = Position(fromPosition.x, fromPosition.y + offset, fromPosition.z)
	player:teleportTo(destination)
	destination:sendMagicEffect(CONST_ME_POFF)
	return true
end

for _, position in ipairs(passages) do
	passage:position(position)
end

passage:register()
