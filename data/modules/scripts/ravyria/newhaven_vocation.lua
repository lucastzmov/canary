-- 0x6E: vocation picked in the "Welcome to Newhaven" window (u8 vocation id of the client).
-- Registered in data/modules/modules.xml. The engine ignores this message, so nothing is lost for the other cases.
function onRecvbyte(player, msg, byte)
	local clientVocation = msg:getByte()
	local islands = rawget(_G, "RavyriaIslands")
	if islands and islands.chooseVocation then
		islands.chooseVocation(player, clientVocation)
	end
	return true
end
