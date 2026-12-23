-- Healing spells of the Knight since the update 15.25 (TibiaWiki "Updates/15.25.3a4a52"): lower base powers, more from
-- magic level and shielding.
-- ASSUMED(15.40): the official formula is not public. This one gives about the old Wound Cleansing with magic level 10
-- and shielding 100, and keeps the official proportion between the base powers of the four spells.
function getKnightHealingValues(player, level, magicLevel, basePower)
	local shielding = player:getEffectiveSkillLevel(SKILL_SHIELD)
	local healing = basePower * (0.3 + shielding * 0.006 + magicLevel * 0.05)
	return level * 0.2 + healing * 0.85, level * 0.2 + healing * 1.15
end
