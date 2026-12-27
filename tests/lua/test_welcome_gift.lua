-- Welcome gift of the new characters: luajit tests/lua/test_welcome_gift.lua (from the root of the repository)
Storage = { PlayerWeaponReward = 30061 }
IMMOVABLE_ACTION_ID = 100
MESSAGE_FAILURE, MESSAGE_EVENT_ADVANCE = 1, 2

local events, clock, window = {}, 0, nil
function systemTime()
	clock = clock + 1000
	return clock
end
function CreatureEvent(name)
	local event = { register = function() end }
	events[name] = event
	return event
end
function ItemType(id)
	return {
		getName = function()
			return "weapon " .. id
		end,
	}
end
function ModalWindow(data)
	local modal = { title = data.title, choices = {}, buttons = {} }
	function modal:addChoice(text, callback)
		self.choices[#self.choices + 1] = { text = text, callback = callback }
	end
	function modal:addButton(name)
		self.buttons[#self.buttons + 1] = { name = name }
	end
	function modal:setDefaultEnterButton() end
	function modal:setDefaultEscapeButton() end
	function modal:sendToPlayer()
		window = self
	end
	return modal
end

local function newPlayer(lastLogin, storage, capacity)
	local player = { storage = storage or -1, items = {}, sent = {} }
	function player:getId()
		return 1
	end
	function player:getLastLoginSaved()
		return lastLogin
	end
	function player:getStorageValue(key)
		assert(key == 30061)
		return self.storage
	end
	function player:setStorageValue(_, value)
		self.storage = value
	end
	function player:registerEvent(name)
		assert(name == "WelcomeGift")
	end
	function player:sendExtendedOpcode(opcode, buffer)
		assert(opcode == 232)
		self.status = buffer
	end
	function player:sendTextMessage(_, text)
		self.message = text
	end
	function player:getStoreInbox()
		return {
			getItems = function()
				return self.items
			end,
			getMaxCapacity = function()
				return capacity or 10
			end,
		}
	end
	function player:addItemStoreInbox(id, amount, movable, setOwner)
		assert(movable == false and setOwner == true)
		local item = { id = id, charges = amount }
		function item:setActionId(actionId)
			self.actionId = actionId
		end
		self.items[#self.items + 1] = item
		return item
	end
	return player
end

dofile("data/scripts/creaturescripts/player/welcome_gift.lua")
local login, request = events.WelcomeGiftLogin.onLogin, events.WelcomeGift.onExtendedOpcode
local function press(modal, player, choice, button)
	modal.choices[choice].callback(player, modal.buttons[button])
end

-- a character from before the gift gets nothing
local old = newPlayer(1700000000)
login(old)
request(old, 232, "status")
assert(old.status == "0")
window = nil
request(old, 232, "open:pt")
assert(window == nil)

-- a new one keeps the present, also after closing the window and logging in again
local player = newPlayer(0)
login(player)
request(player, 232, "status")
assert(player.status == "1")
request(player, 232, "open:pt")
assert(window.title == "Presente de boas-vindas" and #window.choices == 8)
press(window, player, 1, 2)
assert(#player.items == 0 and player.status == "1")
player.getLastLoginSaved = function()
	return 1700000000
end
login(player)
request(player, 232, "status")
assert(player.status == "1")

-- two windows open: only one weapon, stuck in the Store inbox
request(player, 232, "open:en")
local first = window
request(player, 232, "open:en")
press(first, player, 1, 1)
press(window, player, 2, 1)
assert(#player.items == 1 and player.items[1].id == 35279 and player.items[1].actionId == 100 and player.items[1].charges == 1800)
assert(player.status == "0" and player.storage == 1)
login(player)
window = nil
request(player, 232, "open:en")
assert(window == nil and player.status == "0")

-- without room the gift is not lost
local full = newPlayer(0, nil, 0)
login(full)
request(full, 232, "open:en")
press(window, full, 1, 1)
assert(#full.items == 0 and full.storage == 0 and full.status == "1")

print("welcome gift: ok")
