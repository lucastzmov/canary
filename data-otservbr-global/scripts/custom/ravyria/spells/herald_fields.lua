-- Herald of Fire: flames warn on a grid around the middle of his room and become fire fields afterwards.
local FIRE_FIELD = 2118
local FIRE_FIELDS = { 2118, 2119, 2120 }
local WARNING_TIME = 1500

local grid = {}
for x = 32492, 32500, 2 do
	for y = 32652, 32660, 2 do
		grid[#grid + 1] = Position(x, y, 15)
	end
end

local function lightField(position)
	local tile = Tile(position)
	if not tile then
		return
	end
	for _, id in ipairs(FIRE_FIELDS) do
		local old = tile:getItemById(id)
		if old then
			old:remove()
		end
	end
	local field = Game.createItem(FIRE_FIELD, 1, position)
	if field then
		field:decay()
	end
end

local function lightFields(bossId)
	-- he may have died during the warning
	if not Creature(bossId) then
		return
	end
	for _, position in ipairs(grid) do
		lightField(position)
	end
end

local spell = Spell("instant")

function spell.onCastSpell(creature, var)
	for _, position in ipairs(grid) do
		position:sendMagicEffect(CONST_ME_HITBYFIRE)
	end
	addEvent(lightFields, WARNING_TIME, creature:getId())
	return true
end

spell:name("ravyria herald fields")
spell:words("###ravyria_herald_fields")
spell:needLearn(true)
spell:isSelfTarget(true)
spell:register()
