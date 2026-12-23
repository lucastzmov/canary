-- Hunt Finder (janela do OTClient): lista as hunts e os bosses de data/hunt_finder/ e leva o jogador até eles.
-- O client pede a lista e o teleporte por extended opcode; quem decide é sempre o servidor (nível, premium, combate,
-- cooldown do boss). Para criar ou editar hunts e bosses, mexa só nos arquivos de data/hunt_finder/.
--
-- Mensagens (campos separados por TAB):
--   client -> servidor: "list"  |  "go\t<id>"
--   servidor -> client: "reset", "hunt\t...", "boss\t...", "done", "go\tok\t<nome>", "go\terr\t<mensagem>"
local OPCODE_HUNT_FINDER = 240
local GO_COOLDOWN = 2000 -- ms entre dois teleportes do mesmo jogador
local SEP = "\t"

local lastGo = {}

local function loadEntries(file)
	local ok, entries = pcall(dofile, CORE_DIRECTORY .. "/hunt_finder/" .. file)
	if not ok or type(entries) ~= "table" then
		logger.error("[HuntFinder] could not load data/hunt_finder/{}: {}", file, tostring(entries))
		return {}
	end
	return entries
end

local function entries()
	-- relido a cada pedido: editar os arquivos vale na hora, sem reiniciar o servidor
	return loadEntries("hunts.lua"), loadEntries("bosses.lua")
end

-- "34,39,ex1234": looktype de cada monstro (ou "ex" + id do item, para os que usam lookTypeEx)
local function looksOf(names)
	local looks = {}
	for _, name in ipairs(names) do
		local monsterType = MonsterType(name)
		local outfit = monsterType and monsterType:outfit()
		if outfit then
			if outfit.lookType and outfit.lookType > 0 then
				looks[#looks + 1] = tostring(outfit.lookType)
			elseif outfit.lookTypeEx and outfit.lookTypeEx > 0 then
				looks[#looks + 1] = "ex" .. outfit.lookTypeEx
			end
		end
	end
	return table.concat(looks, ",")
end

local function clean(text)
	return (tostring(text or ""):gsub("[\t\n\r]", " "))
end

local function bossRemaining(player, monster)
	if not MonsterType(monster) then
		return 0
	end
	local untilTime = player:getBossCooldown(monster) or 0
	return math.max(0, untilTime - os.time())
end

local function sendList(player)
	local hunts, bosses = entries()
	player:sendExtendedOpcode(OPCODE_HUNT_FINDER, "reset")
	for _, hunt in ipairs(hunts) do
		player:sendExtendedOpcode(
			OPCODE_HUNT_FINDER,
			table.concat({
				"hunt",
				hunt.id,
				clean(hunt.name),
				hunt.level or 1,
				hunt.xp or 0,
				hunt.loot or 0,
				clean(hunt["local"]),
				hunt.group or 1,
				table.concat(hunt.vocations or {}, ","),
				looksOf(hunt.monsters or {}),
				clean(hunt.note),
			}, SEP)
		)
	end
	for _, boss in ipairs(bosses) do
		player:sendExtendedOpcode(
			OPCODE_HUNT_FINDER,
			table.concat({
				"boss",
				boss.id,
				clean(boss.name),
				boss.level or 1,
				boss.players or 1,
				boss.cooldown or 0,
				clean(boss["local"]),
				looksOf({ boss.monster }),
				bossRemaining(player, boss.monster),
			}, SEP)
		)
	end
	player:sendExtendedOpcode(OPCODE_HUNT_FINDER, "done")
end

local function findEntry(id)
	local hunts, bosses = entries()
	for _, hunt in ipairs(hunts) do
		if hunt.id == id then
			return hunt, "hunt"
		end
	end
	for _, boss in ipairs(bosses) do
		if boss.id == id then
			return boss, "boss"
		end
	end
end

local function goError(player, message)
	player:sendExtendedOpcode(OPCODE_HUNT_FINDER, "go" .. SEP .. "err" .. SEP .. message)
end

local function go(player, id)
	local now = systemTime()
	local playerId = player:getId()
	if now - (lastGo[playerId] or 0) < GO_COOLDOWN then
		return goError(player, "Aguarde um instante.")
	end
	lastGo[playerId] = now

	local entry, kind = findEntry(id)
	if not entry then
		return goError(player, "Esse destino não existe mais.")
	end
	if player:getLevel() < (entry.level or 1) then
		return goError(player, string.format("Você precisa do nível %d.", entry.level))
	end
	if entry.premium and not player:isPremium() then
		return goError(player, "Esse destino exige conta premium.")
	end
	if player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		return goError(player, "Você não pode viajar em combate.")
	end
	if kind == "boss" and bossRemaining(player, entry.monster) > 0 then
		return goError(player, "Você ainda está no cooldown desse boss.")
	end

	local destination = entry.position
	local tile = destination and Tile(destination)
	if not tile or tile:hasProperty(CONST_PROP_BLOCKSOLID) then
		logger.warn("[HuntFinder] invalid destination for '{}'", id)
		return goError(player, "Destino indisponível no momento.")
	end

	local origin = player:getPosition()
	player:teleportTo(destination)
	origin:sendMagicEffect(CONST_ME_POFF)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
	player:sendExtendedOpcode(OPCODE_HUNT_FINDER, "go" .. SEP .. "ok" .. SEP .. clean(entry.name))
end

local huntFinder = CreatureEvent("HuntFinder")

function huntFinder.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE_HUNT_FINDER then
		return true
	end

	if buffer == "list" then
		sendList(player)
		return true
	end

	local id = buffer:match("^go\t([%w%-_]+)$")
	if id then
		go(player, id)
	end
	return true
end

huntFinder:register()

-- liga o evento acima em quem entra (o evento de login só precisa existir uma vez)
local huntFinderLogin = CreatureEvent("HuntFinderLogin")

function huntFinderLogin.onLogin(player)
	player:registerEvent("HuntFinder")
	return true
end

huntFinderLogin:register()
