-- Welcome gift: every new character chooses one exercise weapon, once. OTClient shows a box with a present over the
-- game window (modules/game_welcomegift) and talks to the server by extended opcode.
-- Request: "status", or "open:pt" / "open:en" to open the window in that language.
-- Answer: "1" while the present can be opened, "0" otherwise.
local OPCODE_WELCOME_GIFT = 232
local COOLDOWN = 300 -- ms

-- The same storage of the !reward command, so that a character never gets both.
-- No value: a character from before the gift. The value is saved together with the items of the player.
local STORAGE = Storage.PlayerWeaponReward
local PENDING, RECEIVED = 0, 1

local CHARGES = 1800 -- as in the Store
local weapons = {
	35279, -- durable exercise sword
	35280, -- durable exercise axe
	35281, -- durable exercise club
	35282, -- durable exercise bow
	35283, -- durable exercise rod
	35284, -- durable exercise wand
	44066, -- durable exercise shield
	50294, -- durable exercise wraps
}

-- The client gets these texts as they are, one byte per character: no accents here
local texts = {
	en = {
		title = "Welcome Gift",
		message = "Choose your training weapon. Each character can choose only once.",
		select = "Select",
		close = "Close",
	},
	pt = {
		title = "Presente de boas-vindas",
		message = "Escolha a sua arma de treino. Cada personagem escolhe apenas uma vez.",
		select = "Escolher",
		close = "Fechar",
	},
}

local lastRequest = {}

local function isPending(player)
	return player:getStorageValue(STORAGE) == PENDING
end

local function sendStatus(player)
	player:sendExtendedOpcode(OPCODE_WELCOME_GIFT, isPending(player) and "1" or "0")
end

local function giveWeapon(player, itemId)
	-- an older window may still be open: the gift is only given once
	if not isPending(player) then
		player:sendTextMessage(MESSAGE_FAILURE, "You already received your welcome gift.")
		return
	end

	local inbox = player:getStoreInbox()
	if not inbox or #inbox:getItems() >= inbox:getMaxCapacity() then
		player:sendTextMessage(MESSAGE_FAILURE, "Your Store inbox is full. Free up a slot and open the gift again.")
		return
	end

	-- a store item with owner cannot be traded, sold or sent; the action id keeps it in the Store inbox
	local item = player:addItemStoreInbox(itemId, CHARGES, false, true)
	if not item then
		player:sendTextMessage(MESSAGE_FAILURE, "Something went wrong and we could not deliver your reward.")
		return
	end
	player:setStorageValue(STORAGE, RECEIVED)
	item:setActionId(IMMOVABLE_ACTION_ID)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Your %s with %d charges is now in your Store inbox.", ItemType(itemId):getName(), CHARGES))
end

local function openWindow(player, language)
	local text = texts[language] or texts.en
	local window = ModalWindow({ title = text.title, message = text.message })
	for _, itemId in ipairs(weapons) do
		window:addChoice(ItemType(itemId):getName(), function(choicePlayer, button)
			if button.name == text.select then
				giveWeapon(choicePlayer, itemId)
				sendStatus(choicePlayer)
			end
		end)
	end
	window:addButton(text.select)
	window:addButton(text.close)
	window:setDefaultEnterButton(1)
	window:setDefaultEscapeButton(2)
	window:sendToPlayer(player)
end

local welcomeGift = CreatureEvent("WelcomeGift")

function welcomeGift.onExtendedOpcode(player, opcode, buffer)
	if opcode ~= OPCODE_WELCOME_GIFT then
		return true
	end
	if buffer == "status" then
		sendStatus(player)
		return true
	end

	local language = buffer:match("^open:(%l%l)$")
	if not language then
		return true
	end
	local now = systemTime()
	local playerId = player:getId()
	if now - (lastRequest[playerId] or 0) < COOLDOWN then
		return true
	end
	lastRequest[playerId] = now

	if isPending(player) then
		openWindow(player, language)
	else
		sendStatus(player)
	end
	return true
end

welcomeGift:register()

local welcomeGiftLogin = CreatureEvent("WelcomeGiftLogin")

function welcomeGiftLogin.onLogin(player)
	if player:getLastLoginSaved() == 0 and player:getStorageValue(STORAGE) == -1 then
		player:setStorageValue(STORAGE, PENDING)
	end
	player:registerEvent("WelcomeGift")
	return true
end

welcomeGiftLogin:register()
