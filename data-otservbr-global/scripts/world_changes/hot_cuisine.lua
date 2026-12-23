-- Hot Cuisine: Jean Pierre only stays west of the fortress of the blue djinns in August.
-- HotCuisineActive comes from the script of the event (data/json/eventscheduler/scripts).
-- The official map file already has the NPC all year: then this does not place a second one.
local startup = GlobalEvent("HotCuisineStartup")
function startup.onStartup()
	if HotCuisineActive and not Npc("Jean Pierre") then
		WorldQuest.placeNpc("Jean Pierre", Position(33066, 32530, 6))
	end
	return true
end
startup:register()
