-- Newhaven and Targuna: storages, positions, quest log and helpers shared by the scripts and NPCs in the custom/ravyria folders.
-- New characters start in Newhaven, sail to Targuna at level 8 and from there to Thais.

-- Storages 48201 - 48240 are reserved for these islands
-- The server loads the files of this folder in any order, so every one of them creates the table that they share
Storage.Quest.Ravyria = Storage.Quest.Ravyria or {}
Storage.Quest.Ravyria.Newhaven = {
	Questline = 48201,
	StarterItems = 48202,
	HuntingHint = 48203, -- 1 = still to be shown
	ProtectTheVillage = 48204, -- 1 = hunting, 2 = rewarded
	MuglexKills = 48205,
	LostWisdom = 48206, -- 1 = looking for the book, 2 = rewarded
	LegionHelmet = 48207, -- 1 = heard about Arfan, 2 = helmet found
	ChiefGear = 48208, -- 1 = already dropped
	CorruptorGear = 48209, -- 1 = already dropped
}
Storage.Quest.Ravyria.Targuna = {
	Questline = 48211,
	Arrival = 48212,
	AncientEnemy = 48213, -- 1 = informed, 2 = hunting the commander, 3 = told Lizzie, 4 = rewarded by Camilla
	CommanderKilled = 48214,
	CamillaReward = 48215,
	Treasure = 48216, -- 1 = may ride Matilda, 2 = in Aragonia, 3 = Morla gave the map, 4 = spot marked, 5 = treasure taken
	PirateKills = 48217,
	Eggs = 48218,
	TreasureExperience = 48219,
	BurningHeart = 48220, -- 1 = portal open, 2 = briefed, 3 = Herald defeated, 4 = turnips received, 5 = ram tamed
	HeraldKilled = 48221,
	Turnips = 48222,
	DailyReward = 48223, -- tasks: 1 = to do, 2 = done
	DepositGold = 48224,
	WithdrawGold = 48225,
	ManaPotionsChest = 48226,
	SilverAmuletChest = 48227,
	HeraldCatalyst = 48228,
	StashItem = 48229, -- tasks: 1 = to do, 2 = done
	TakeFromStash = 48230,
}

local NEWHAVEN = Storage.Quest.Ravyria.Newhaven
local TARGUNA = Storage.Quest.Ravyria.Targuna

RavyriaIslands = {
	-- towns of world/custom/ravyria-newhaven.otbm and ravyria-targuna.otbm
	-- Town 1 ("Dawnport Tutorial"), the one of the character samples, has its temple on the arrival islet of Newhaven
	towns = { start = 1, newhaven = 101, targuna = 102 },
	newhavenStart = Position(32534, 32513, 7),
	newhavenVillage = Position(32544, 32515, 7),
	targunaBeach = Position(31938, 31928, 7),
	levelToLeaveNewhaven = 8,
	-- vocation id of the client in the 0x6E message
	clientVocations = {
		[1] = VOCATION.ID.KNIGHT,
		[2] = VOCATION.ID.PALADIN,
		[3] = VOCATION.ID.SORCERER,
		[4] = VOCATION.ID.DRUID,
		[5] = VOCATION.ID.MONK,
	},
	-- "Combat basics" window of each vocation
	combatTutorials = {
		[VOCATION.BASE_ID.KNIGHT] = 3,
		[VOCATION.BASE_ID.PALADIN] = 4,
		[VOCATION.BASE_ID.SORCERER] = 5,
		[VOCATION.BASE_ID.DRUID] = 6,
		[VOCATION.BASE_ID.MONK] = 11,
	},
}

local function counter(player, storage)
	return math.max(player:getStorageValue(storage), 0)
end

function RavyriaIslands.isInTown(player, townId)
	local town = player:getTown()
	return town ~= nil and town:getId() == townId
end

-- Characters without vocation that are on the island of Newhaven
function RavyriaIslands.isNewcomer(player)
	if player:getVocation():getId() ~= VOCATION.ID.NONE then
		return false
	end
	local position = player:getPosition()
	return position.x >= 32480 and position.x <= 32649 and position.y >= 32380 and position.y <= 32539 and position.z <= 8 and position.z >= 4
end

-- Welcome window of the client, which asks for the vocation
function RavyriaIslands.askVocation(player)
	player:sendTutorial(2)
end

-- Kill counters and quest steps never go back
function RavyriaIslands.raiseStorage(player, storage, value)
	if player:getStorageValue(storage) < value then
		player:setStorageValue(storage, value)
	end
end

local quests = {
	{
		name = "Newhaven",
		startStorageId = NEWHAVEN.Questline,
		startStorageValue = 1,
		missions = {
			[1] = {
				name = "Protect the Village",
				storageId = NEWHAVEN.ProtectTheVillage,
				missionId = 11101,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = function(player)
						return string.format("Gustavo asked you to take down twenty goblins of the Muglex Clan. Their camp is in the north-west of the island.\n\nYou already killed %d/20 Muglex goblins. Report back to Gustavo afterwards.", counter(player, NEWHAVEN.MuglexKills))
					end,
					[2] = "You killed twenty Muglex goblins and Gustavo rewarded you with a Guardian Ring.",
				},
			},
			[2] = {
				name = "Lost Wisdom",
				storageId = NEWHAVEN.LostWisdom,
				missionId = 11102,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = "Viola's Book of Wisdom was taken into the Corrupted Mines in the north-east of the island. Find the book in a chest there and bring it back to her.",
					[2] = "You brought the Book of Wisdom back to Viola.",
				},
			},
			[3] = {
				name = "The Missing Miner",
				storageId = NEWHAVEN.LegionHelmet,
				missionId = 11103,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = "Viola told you about Arfan, a legionnaire who never came back from the Corrupted Mines. The stairs in the north of the mines lead to the upper tunnels where he was last seen.",
					[2] = "You found the remains of Arfan and took his Legion Helmet.",
				},
			},
		},
	},
	{
		name = "Targuna",
		startStorageId = TARGUNA.Questline,
		startStorageValue = 1,
		missions = {
			[1] = {
				name = "An Ancient Enemy",
				storageId = TARGUNA.AncientEnemy,
				missionId = 11111,
				startValue = 1,
				endValue = 4,
				states = {
					[1] = "You heard about a growing lizard clan hidden deep inside a temple under Targuna.\nTalk to Lizzie in order to get more information on how to find these lizards and what to be careful of.\nYou can find Lizzie on the southside of Targuna.",
					[2] = function(player)
						return string.format("After talking to Lizzie you received all necessary information about the lizard group on Targuna.\nYour mission is now to eliminate the Lizard Commander and put an end to his reign.\n\nYou've eliminated %d/1 Lizard Commander.\n\nInform Lizzie after eliminating your target.", counter(player, TARGUNA.CommanderKilled))
					end,
					[3] = "You finally put an end to the reign of the Lizard Commander.\nBased on Lizzie's research, this lizard group will soon dissolve and won't be a threat again.\n\nTalk to the mayor, Camilla, about your work. You can find her in the upper levels of the depot.",
					[4] = "You've told Camilla about the Hidden Lizard Temple under Targuna and the research Lizzie was involved in to uncover the danger hidden beneath.\n\nCamilla, Lizzie and all citizens of Targuna are grateful for your efforts, ensuring the town stays safe for years to come.",
				},
			},
			[2] = {
				name = "A Long Lost Treasure",
				storageId = TARGUNA.Treasure,
				missionId = 11112,
				startValue = 1,
				endValue = 5,
				states = {
					[1] = "Sterling told you that his turtle Matilda can take you from Targuna to the pirate island Aragonia, whenever you're ready.\nTravel to Aragonia and take care of the pirates and save Morla in the process.",
					[2] = function(player)
						return string.format("You've arrived in Aragonia. Help Sterling and his friend Morla by saving the tortoise eggs scattered around the island and taking care of the local pirate problem.\n\nYou already killed %d/20 pirates and saved %d/10 tortoise eggs.\n\nReport back to Morla once your objective is completed. You can find her in a small cave on the south side of Aragonia.", counter(player, TARGUNA.PirateKills), counter(player, TARGUNA.Eggs))
					end,
					[3] = "After talking to Morla and assuring her that she and her eggs will stay safe from now on, she handed you an old map she stole from one of the sleeping pirates.\n\nTravel back to Targuna and show Sterling the mysterious treasure map and let him decipher it.",
					[4] = "Sterling deciphered the map and told you about the spot on Targuna.\nThe long lost treasure can be found for those who have their eyes open and their hearts pure.\nTake a shovel to the marked place on the island, where water and rocks meet.",
					[5] = "You found the marked spot on Targuna and dug up the entrance to a previously unknown cave. In the long forgotten treasure chest at its end you found an Adventurer Backpack.",
				},
			},
			[3] = {
				name = "Burning Heart",
				storageId = TARGUNA.BurningHeart,
				missionId = 11113,
				startValue = 1,
				endValue = 5,
				states = {
					[1] = "Emiliana asked you to help her fight the danger lingering within the portal.\nUse the teleporter in her upstairs room to travel into the Crimson Court and speak to Emiliana again to discuss your further plans.",
					[2] = "You've reached the Crimson Court and talked to Emiliana about your next actions.\nShe tasked you to make your way deeper into the crater.\nFind out where the uprising demonic force called Herald of Fire resides and destroy his growing kingdom in order to save Targuna and its residents.",
					[3] = "At last his kingdom comes to an end as you feel the power bursting from the remains of the Herald of Fire.\nTravel back to Emiliana on Targuna to discuss further actions.",
					[4] = "As a sign of gratitude for your service, Emiliana gifted you a bunch of turnips, hinting at the wild ram living behind the bakery on Targuna.\n\nVisit the ram and use the bunch of turnips to feed the hungry mammal.",
					[5] = "You used the bunch of turnips on the ram in Targuna. It enjoyed your gift so much that it will now follow you as a partner in crime.\n\nWhere will you and your new wandering partner head next?",
				},
			},
			[4] = {
				name = "Claim your Daily Reward",
				storageId = TARGUNA.DailyReward,
				missionId = 11114,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = "Task: Claim your Daily Reward\nYou can find the Daily Reward shrine at the depot in the center of Targuna.\nChoose your Daily Reward from the menu by clicking it.",
					[2] = "You successfully claimed your daily reward.",
				},
			},
			[5] = {
				name = "Deposit Gold",
				storageId = TARGUNA.DepositGold,
				missionId = 11115,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = 'Task: Deposit gold into your bank account\nAdrian is the responsible banker on Targuna. He can be found in the southern part of the island.\nTalk to Adrian and type "deposit" and the amount.',
					[2] = "You successfully deposited gold into your bank account.",
				},
			},
			[6] = {
				name = "Withdraw Gold",
				storageId = TARGUNA.WithdrawGold,
				missionId = 11116,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = 'Task: Withdraw gold from your bank account\nTalk to Adrian, the banker on Targuna, and type "withdraw" and the amount.',
					[2] = "You successfully withdrew gold from your bank account.",
				},
			},
			[7] = {
				name = "Stash an item",
				storageId = TARGUNA.StashItem,
				missionId = 11117,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = 'Task: Stash an item\nStand next to a locker in the depot in the center of Targuna.\nRight-click an item in your backpack and choose "Stow" or "Stow all items of this type".',
					[2] = "You successfully stashed an item.",
				},
			},
			[8] = {
				name = "Take an item from your stash",
				storageId = TARGUNA.TakeFromStash,
				missionId = 11118,
				startValue = 1,
				endValue = 2,
				states = {
					[1] = "Task: Take an item from your stash\nOpen a locker in the depot in the center of Targuna, go to your stash and choose the item that you want to withdraw.",
					[2] = "You successfully took an item from your stash.",
				},
			},
		},
	},
}

-- The quest catalog has no custom folder: these quests are appended to it. A reload replaces them instead of adding them again.
for _, quest in ipairs(quests) do
	local index = #Quests + 1
	for questId, existing in ipairs(Quests) do
		if existing.startStorageId == quest.startStorageId then
			index = questId
			break
		end
	end
	Quests[index] = quest
end
