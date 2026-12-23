-- The area arrows of the update 15.25 (TibiaWiki "Updates/15.25.3a4a52"): 13 squares, 100% hit chance.
-- The element comes from items.xml (elementfire, elementearth, elementice and elementenergy): the bow stays physical.
-- ASSUMED(15.40): the damage formula is the one of the diamond arrow; the hit effects were chosen by the element.
local arrows = {
	{ id = 53168, level = 50, attack = 27, shootType = CONST_ANI_SHATTERSTORMARROW, effect = CONST_ME_HITAREA },
	{ id = 53169, level = 125, attack = 0, shootType = CONST_ANI_FIRESTORMARROW, effect = CONST_ME_HITBYFIRE },
	{ id = 53170, level = 125, attack = 0, shootType = CONST_ANI_TERRASTORMARROW, effect = CONST_ME_SMALLPLANTS },
	{ id = 53171, level = 125, attack = 0, shootType = CONST_ANI_FROSTSTORMARROW, effect = CONST_ME_ICEAREA },
	{ id = 53172, level = 125, attack = 0, shootType = CONST_ANI_THUNDERSTORMARROW, effect = CONST_ME_ENERGYHIT },
}

-- 3 is the target, which is also hit
local pattern = {
	{ 0, 0, 1, 0, 0 },
	{ 0, 1, 1, 1, 0 },
	{ 1, 1, 3, 1, 1 },
	{ 0, 1, 1, 1, 0 },
	{ 0, 0, 1, 0, 0 },
}

for _, arrow in ipairs(arrows) do
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
	combat:setParameter(COMBAT_PARAM_EFFECT, arrow.effect)
	combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, arrow.shootType)
	combat:setParameter(COMBAT_PARAM_IMPACTSOUND, SOUND_EFFECT_TYPE_DIAMOND_ARROW_EFFECT)
	combat:setParameter(COMBAT_PARAM_CASTSOUND, SOUND_EFFECT_TYPE_DIST_ATK_BOW)
	combat:setParameter(COMBAT_PARAM_BLOCKARMOR, true)

	-- inside the loop: setCallback clears the global function after reading it
	function onGetFormulaValues(player, skill, attack, factor)
		local distanceSkill = player:getEffectiveSkillLevel(SKILL_DISTANCE)
		local min = (player:getLevel() / 5)
		local max = (0.09 * factor) * distanceSkill * attack + (player:getLevel() / 5)
		return -min, -max
	end

	combat:setCallback(CALLBACK_PARAM_SKILLVALUE, "onGetFormulaValues")
	combat:setOrigin(ORIGIN_RANGED)
	combat:setArea(createCombatArea(pattern))

	local stormArrow = Weapon(WEAPON_AMMO)

	function stormArrow.onUseWeapon(player, variant)
		-- black skull: no area arrows, as in burst_arrow.lua
		if player:getSkull() == SKULL_BLACK then
			return false
		end

		return combat:execute(player, variant)
	end

	stormArrow:id(arrow.id)
	stormArrow:level(arrow.level)
	stormArrow:attack(arrow.attack)
	stormArrow:action("removecount")
	stormArrow:ammoType("arrow")
	stormArrow:shootType(arrow.shootType)
	stormArrow:maxHitChance(100)
	stormArrow:wieldUnproperly(true)
	stormArrow:register()
end
