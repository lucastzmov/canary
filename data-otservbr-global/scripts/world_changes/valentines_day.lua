-- Valentine's Day: Valentina sells her presents in Greenshore on February 14 only.
-- ValentinesDayActive comes from the script of the event (data/json/eventscheduler/scripts).
-- The official map file already has the NPC all year: then this does not place a second one.
local startup = GlobalEvent("ValentinesDayStartup")
function startup.onStartup()
	if ValentinesDayActive and not Npc("Valentina") then
		WorldQuest.placeNpc("Valentina", Position(32271, 32052, 7))
	end
	return true
end
startup:register()
