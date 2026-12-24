-- Chains of the Greater Greed (15.40)
local chains = {
	{ name = "greater greed holy chain", words = "###greater_greed_holy_chain", type = COMBAT_HOLYDAMAGE, effect = CONST_ME_HOLYDAMAGE, chain = CONST_ME_HOLYAREA },
	{ name = "greater greed ice chain", words = "###greater_greed_ice_chain", type = COMBAT_ICEDAMAGE, effect = CONST_ME_ICEATTACK, chain = CONST_ME_ICEAREA },
}

for _, chain in ipairs(chains) do
	local combat = Combat()
	combat:setParameter(COMBAT_PARAM_TYPE, chain.type)
	combat:setParameter(COMBAT_PARAM_EFFECT, chain.effect)
	combat:setParameter(COMBAT_PARAM_CHAIN_EFFECT, chain.chain)

	-- setCallback takes the global function away, so each combat needs its own definition
	function onGetGreaterGreedChainValue(creature)
		return 3, 3, false
	end

	combat:setCallback(CALLBACK_PARAM_CHAINVALUE, "onGetGreaterGreedChainValue")

	local spell = Spell("instant")

	function spell.onCastSpell(creature, var)
		return combat:execute(creature, var)
	end

	spell:name(chain.name)
	spell:words(chain.words)
	spell:needLearn(true)
	spell:cooldown("2000")
	spell:isSelfTarget(true)
	spell:register()
end
