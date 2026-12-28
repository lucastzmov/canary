-- Teleports window of the client (kinetix-otc modules/game_teleports): takes the player to a hunt or boss.
-- Request, by extended opcode: "go:<id>". Answer: "ok:<id>", or "level:<level>", "fight", "wait" and "error" when the
-- player stays. The ids are the ones of hunts.lua and bosses.lua, in modules/game_teleports of the client.
-- There is no quest requirement and no cost.
local OPCODE_TELEPORTS = 233
local COOLDOWN = 2000 -- ms
local REQUIRE_LEVEL = false -- off while the server is being tested; the same switch is in the teleports.lua of the client

-- [id] = { minimum level, destination }
local hunts = {
	[1] = { 1100, Position(33816, 32013, 10) }, -- Podzilla Quara
	[2] = { 300, Position(34070, 31482, 11) }, -- Iksupan Occupied Sanctuary
	[3] = { 600, Position(33365, 32370, 13) }, -- Grounds of Undeath
	[4] = { 800, Position(33867, 31706, 14) }, -- Jaded Roots
	[5] = { 600, Position(33634, 32627, 14) }, -- Infernatil Seal
	[6] = { 400, Position(33010, 31948, 12) }, -- Warzone 3
	[7] = { 300, Position(33691, 32355, 8) }, -- Roshamuul Mines
	[8] = { 750, Position(33575, 32359, 7) }, -- Upper Roshamuul
	[9] = { 600, Position(33591, 32341, 7) }, -- Upper Roshamuul
	[10] = { 500, Position(32141, 31457, 15) }, -- Warzone 8
	[11] = { 600, Position(33059, 31881, 12) }, -- Warzone 3
	[12] = { 500, Position(32465, 32507, 7) }, -- East Bounac
	[13] = { 400, Position(33810, 32475, 11) }, -- Deeper Ingol
	[14] = { 400, Position(33820, 32375, 5) }, -- Azzilon Walls
	[15] = { 500, Position(32630, 31777, 11) }, -- Antrum of the Fallen - WZ7
	[16] = { 400, Position(33681, 31874, 8) }, -- Oramond Mountain Hideout
	[17] = { 275, Position(34038, 31721, 9) }, -- Iksupan Last Stand
	[18] = { 500, Position(33926, 31471, 8) }, -- Issavi Sewers
	[19] = { 500, Position(33972, 31656, 8) }, -- Bashmu
	[20] = { 400, Position(33657, 32474, 7) }, -- Roshamuul Bones
	[21] = { 600, Position(33863, 31522, 9) }, -- Temple of the Sun and Sea
	[22] = { 400, Position(33380, 32707, 8) }, -- Cobra Bastion -1
	[23] = { 600, Position(33311, 32339, 13) }, -- Feru Way
	[24] = { 550, Position(33970, 31657, 8) }, -- Bashmu
	[25] = { 550, Position(33275, 31058, 13) }, -- Nimmersatt's Breeding Ground
	[26] = { 400, Position(32521, 32428, 13) }, -- Carnisylvans
	[27] = { 400, Position(33595, 31420, 8) }, -- Flimsy & Mean Lost Souls - Port Hope
	[28] = { 400, Position(33368, 31610, 14) }, -- DT Seal INQ
	[29] = { 500, Position(33023, 31933, 11) }, -- Warzone 2
	[30] = { 300, Position(31924, 32342, 8) }, -- Flimsy Lost Souls Venore
	[31] = { 250, Position(33503, 32483, 7) }, -- West Roshamuul
	[32] = { 300, Position(32465, 32485, 9) }, -- Crypt Warriors Yselda
	[33] = { 500, Position(33828, 31649, 10) }, -- Issavi Puzzle Chambers
	[34] = { 275, Position(33039, 32948, 9) }, -- Oskayaat Weretigers
	[35] = { 350, Position(33558, 32531, 15) }, -- Buried Cathedral
	[36] = { 400, Position(33596, 32394, 9) }, -- Prison -2
	[37] = { 450, Position(33852, 31440, 9) }, -- Sphinx Issavi
	[38] = { 400, Position(33581, 31422, 14) }, -- Deathlings
	[39] = { 300, Position(32718, 32241, 10) }, -- Haunted Nexus Temple
	[40] = { 230, Position(33318, 32310, 15) }, -- Warzone 6
	[41] = { 400, Position(33594, 31442, 8) }, -- Netherworld
	[42] = { 250, Position(32815, 32752, 9) }, -- Asura Mirror
	[43] = { 250, Position(33507, 32025, 10) }, -- Abandoned Sewers
	[44] = { 300, Position(33686, 32196, 7) }, -- Summer Court
	[45] = { 270, Position(33082, 32374, 8) }, -- Burster Spectres
	[46] = { 500, Position(32661, 32735, 12) }, -- Fire Library
	[47] = { 400, Position(33333, 31309, 9) }, -- Falcons
	[48] = { 200, Position(32203, 32625, 15) }, -- Spike -8
	[49] = { 400, Position(32588, 32569, 14) }, -- Ice Library
	[50] = { 230, Position(33242, 32113, 15) }, -- Warzone 5
	[51] = { 300, Position(32958, 32948, 8) }, -- Werecrocodiles
	[52] = { 275, Position(33743, 32781, 8) }, -- Marapur Turtles
	[53] = { 400, Position(32773, 32233, 15) }, -- POI DT Seal
	[54] = { 130, Position(33566, 32422, 7) }, -- Lower Roshamuul
	[55] = { 200, Position(33145, 32251, 11) }, -- Werelions -1
	[56] = { 230, Position(33533, 32183, 15) }, -- Warzone 4
	[57] = { 200, Position(33888, 32030, 14) }, -- Diremaw Task Area
	[58] = { 300, Position(33380, 32707, 8) }, -- Cobra Bastion
	[59] = { 200, Position(33391, 32148, 9) }, -- Candia Mines -2
	[60] = { 300, Position(33635, 32761, 8) }, -- Marapur Nagas
	[61] = { 200, Position(32868, 32837, 7) }, -- Medusa Tower
	[62] = { 130, Position(32458, 32393, 10) }, -- Kazordoon Mini Otherworld
	[63] = { 180, Position(33529, 31951, 13) }, -- Wild Life Raid - Oramond
	[64] = { 150, Position(32031, 31352, 11) }, -- Edron Mini Otherworld
	[65] = { 250, Position(32776, 32625, 8) }, -- Carnivoras
	[66] = { 250, Position(33615, 31984, 10) }, -- Golems Catacombs
	[67] = { 150, Position(33551, 31924, 7) }, -- Glooth Tower
	[68] = { 275, Position(33698, 32125, 7) }, -- Winter Dream Court
	[69] = { 200, Position(32721, 32602, 15) }, -- Deeper Banuta -8
	[70] = { 200, Position(32959, 32676, 6) }, -- Asura Palace
	[71] = { 300, Position(33624, 32380, 10) }, -- Prison -3
	[72] = { 200, Position(33032, 31163, 2) }, -- Zaoan Draken Walls
	[73] = { 250, Position(33683, 31867, 7) }, -- Fury Oramond
	[74] = { 200, Position(33492, 32629, 8) }, -- Nightmare Isles
	[75] = { 150, Position(33861, 31361, 9) }, -- Pirats The Wreckoning -2
	[76] = { 90, Position(33645, 32014, 12) }, -- Glooth Bandits East
	[77] = { 120, Position(33075, 32409, 14) }, -- Drefia Wyrm's Lair
	[78] = { 180, Position(32677, 32654, 8) }, -- Haunted Temple
	[79] = { 130, Position(33511, 31891, 10) }, -- Oramond Hydras
	[80] = { 150, Position(32783, 31057, 8) }, -- Yalahar Grim Reapers
	[81] = { 200, Position(33194, 32398, 11) }, -- Werehyaenas North
	[82] = { 150, Position(33810, 31339, 8) }, -- Pirats Mine
	[83] = { 150, Position(32782, 32570, 13) }, -- Deeper Banuta -6
	[84] = { 120, Position(32721, 31480, 8) }, -- Barkless
	[85] = { 90, Position(33189, 31962, 8) }, -- Edron Were Mobs
	[86] = { 100, Position(32575, 32043, 15) }, -- Drillworm Cave
	[87] = { 90, Position(33294, 32268, 12) }, -- Putrid Mummies
	[88] = { 90, Position(32922, 31153, 13) }, -- Yalahar Sunken Quarter
	[89] = { 100, Position(33911, 32144, 14) }, -- Lava Lurkers
	[90] = { 90, Position(33910, 31434, 8) }, -- Exotic Cave
	[91] = { 80, Position(33281, 31589, 9) }, -- Old Fortress - Hero Cave
	[92] = { 70, Position(33038, 31595, 11) }, -- Edron Vampires
	[93] = { 75, Position(32815, 32355, 12) }, -- POI Dragon Lords
	[94] = { 70, Position(33686, 31747, 8) }, -- Krailos Spiders Cave
	[95] = { 75, Position(32600, 31388, 15) }, -- Fenrock Dragon Lords
	[96] = { 90, Position(31938, 31046, 8) }, -- Sea Serpents North Cave
	[97] = { 80, Position(33161, 31194, 8) }, -- Stampor Cave
	[98] = { 70, Position(32946, 31592, 9) }, -- Yielothax Dimension
	[99] = { 80, Position(33260, 31947, 14) }, -- Demonwar Crypt - Lower Floors
	[100] = { 50, Position(33114, 32323, 9) }, -- Lion's Rock
	[101] = { 60, Position(32351, 31656, 9) }, -- Cults Carlin
	[102] = { 90, Position(33181, 31207, 9) }, -- Fire Dragon Dojo
	[103] = { 50, Position(33363, 32634, 12) }, -- Mother of Scarabs Lair
	[104] = { 50, Position(32387, 32768, 3) }, -- Wyrms Liberty Bay
	[105] = { 50, Position(32886, 31128, 7) }, -- Yalahar Djinns
	[106] = { 60, Position(31952, 32563, 7) }, -- Ramoa Surface
	[107] = { 60, Position(33620, 31602, 8) }, -- Krailos Ruins
	[108] = { 50, Position(33100, 32524, 10) }, -- Kha'zeel Scarab Lair
	[109] = { 50, Position(32670, 31242, 6) }, -- Yalahar Arena
	[110] = { 50, Position(32542, 32848, 9) }, -- Water Elementals - Port Hope
	[111] = { 70, Position(32705, 31097, 7) }, -- Bog Raiders
	[112] = { 80, Position(33466, 31278, 7) }, -- Hive Surface
	[113] = { 50, Position(32823, 32164, 7) }, -- Venore Dragon Lair
	[114] = { 70, Position(32661, 31076, 8) }, -- Yalahar Mutated Tigers
	[115] = { 60, Position(33343, 32687, 9) }, -- Ankrahmun Forbidden Temple
	[116] = { 40, Position(32896, 32573, 9) }, -- Tiquanda Laboratory
	[117] = { 30, Position(32847, 32570, 8) }, -- Banuta Apes -1
	[118] = { 40, Position(33254, 32281, 10) }, -- Darashia Dragon Lair
	[119] = { 35, Position(32290, 32815, 11) }, -- Black Market
	[120] = { 15, Position(32746, 31295, 7) }, -- Elves Yalahar
	[121] = { 35, Position(32550, 31630, 9) }, -- Northport Pirates Cave
	[122] = { 28, Position(32328, 32579, 10) }, -- Spike -3
	[123] = { 40, Position(33230, 31645, 8) }, -- Hero Cave Bonebeast
	[124] = { 8, Position(32604, 32805, 8) }, -- Corym's Port Hope
	[125] = { 30, Position(32712, 31929, 8) }, -- The Tainted Souls Cave
	[126] = { 30, Position(32023, 31375, 7) }, -- Barbarian Camp
	[127] = { 30, Position(32373, 32961, 10) }, -- Laguna Blood Crabs
	[128] = { 28, Position(32422, 32582, 8) }, -- Meriana Gargoyle Cave
	[129] = { 30, Position(32470, 31714, 6) }, -- Carlin Forest Fury
	[130] = { 25, Position(32645, 31620, 7) }, -- Ab'Dendriel Elf Cave
	[131] = { 20, Position(32693, 31184, 7) }, -- Mutated Human Yalahar
	[132] = { 13, Position(32626, 31410, 3) }, -- Mistrock Cyclops
	[133] = { 8, Position(33315, 32284, 10) }, -- Dark Pyramid
	[134] = { 15, Position(33206, 32519, 8) }, -- Nomad Cave
	[135] = { 8, Position(33045, 32003, 13) }, -- Stonerefiner Cave
	[136] = { 14, Position(32724, 32791, 8) }, -- Tiquanda Tarantula Caves
	[137] = { 8, Position(32849, 32874, 8) }, -- Port Hope Tarantulas Far East
	[138] = { 40, Position(32788, 31120, 9) }, -- Cemetery Quarter
	[139] = { 8, Position(33153, 32685, 8) }, -- Ankrahmun North Larvas
	[140] = { 8, Position(33114, 32485, 8) }, -- Terramite Breeding Tunnels
	[141] = { 8, Position(32664, 32739, 8) }, -- Port Hope Swamp Trolls
	[142] = { 8, Position(33144, 32405, 9) }, -- Darashia Rotworm Caves
	[143] = { 8, Position(32827, 31935, 7) }, -- Amazon Camp
	[144] = { 8, Position(33110, 32101, 8) }, -- Venore Rotworm Cave
	[145] = { 8, Position(33102, 32698, 8) }, -- Kha'labal Terramites Cave
	[146] = { 8, Position(32355, 31645, 7) }, -- Amazon Tower
	[147] = { 300, Position(33318, 32310, 15) }, -- Warzone 6
	[148] = { 600, Position(32898, 32355, 9) }, -- Bulltaur Lair -2
	[149] = { 8, Position(31936, 31863, 7) }, -- Targuna Lizard Temple
	[150] = { 10, Position(33478, 32730, 7) }, -- Targuna Aragonia Pirates
	[151] = { 12, Position(32425, 32667, 13) }, -- Targuna Crimson Court
	[152] = { 8, Position(33345, 32027, 7) }, -- Cormaya Dwarf Mines
	[153] = { 8, Position(32613, 32704, 7) }, -- Port Hope Crocodiles
	[154] = { 8, Position(33313, 31719, 7) }, -- Edron Forgotten Tomb
	[155] = { 20, Position(33158, 31719, 7) }, -- Edron Earth Elementals
	[156] = { 25, Position(32152, 31277, 6) }, -- Svargrond Mammoths & Badgers
	[157] = { 30, Position(32952, 32855, 7) }, -- Chor
	[158] = { 30, Position(33264, 32013, 7) }, -- Dryad Gardens
	[159] = { 31, Position(32156, 32948, 7) }, -- Treasure Island Zombies
	[160] = { 50, Position(33027, 32870, 7) }, -- Peninsula Tomb
	[161] = { 35, Position(32916, 31516, 7) }, -- Vengoth Haunted Treelings
	[162] = { 50, Position(32356, 31087, 7) }, -- Nibelor Crystal Spiders
	[163] = { 70, Position(32159, 32782, 7) }, -- Liberty Bay Bonelord Cave
	[164] = { 70, Position(32208, 32887, 7) }, -- Liberty Bay Quaras
	[165] = { 50, Position(32247, 32589, 12) }, -- Middle Spike
	[166] = { 50, Position(33639, 31656, 7) }, -- Krailos Steppe Ogres
	[167] = { 55, Position(31923, 31360, 7) }, -- Ice Witch Temple
	[168] = { 80, Position(32844, 32871, 7) }, -- Port Hope Giant Spiders
	[169] = { 70, Position(34013, 31790, 8) }, -- Iksupan
	[170] = { 90, Position(32231, 31410, 7) }, -- Okolnir Frost Dragons
	[171] = { 130, Position(33251, 31698, 7) }, -- Cyclopolis Behemoths
	[172] = { 130, Position(32973, 32549, 7) }, -- Forbidden Lands Behemoths
	[173] = { 70, Position(33333, 31690, 7) }, -- Grimvale Werebadgers -1
	[174] = { 90, Position(33333, 31690, 7) }, -- Grimvale -4
	[175] = { 100, Position(33218, 31100, 7) }, -- Brimstone Bug Caves (WOTE)
	[176] = { 100, Position(32055, 32736, 12) }, -- Calassa
	[177] = { 90, Position(33510, 32228, 7) }, -- Feyrist Dark Faun Cave
	[178] = { 80, Position(33510, 32228, 7) }, -- Feyrist Surface
	[179] = { 90, Position(33510, 32228, 7) }, -- Feyrist Mini Roshamuul
	[180] = { 80, Position(33270, 31165, 7) }, -- Muggy Plains
	[181] = { 100, Position(33109, 31201, 7) }, -- Lizard City (Razachai)
	[182] = { 80, Position(32805, 31656, 8) }, -- Old Masonry
	[183] = { 100, Position(32509, 32356, 8) }, -- Misguided Camp
	[184] = { 90, Position(33122, 31919, 9) }, -- Edron Orc Cults
	[185] = { 90, Position(32721, 32244, 8) }, -- Desecrated Glade
	[186] = { 200, Position(31929, 32447, 8) }, -- Minotaur Cult Cave
	[187] = { 200, Position(33051, 32447, 13) }, -- Drefia Grim Reapers
	[188] = { 120, Position(33466, 31332, 13) }, -- Deeplings Library
	[189] = { 200, Position(33550, 31869, 7) }, -- Seacrest Serpents
	[190] = { 90, Position(33209, 31036, 6) }, -- Souleater Mountains
	[191] = { 90, Position(33701, 31929, 7) }, -- Oramond Minotaurs
	[192] = { 90, Position(33526, 31940, 7) }, -- Oramond West
	[193] = { 250, Position(33466, 31778, 8) }, -- Oramond Catacombs
	[194] = { 80, Position(33581, 31283, 7) }, -- Inner Hive
	[195] = { 200, Position(33481, 31201, 5) }, -- Hive Stage 3
	[196] = { 100, Position(32785, 32818, 13) }, -- Replica Dungeon
	[197] = { 1000, Position(32465, 32655, 12) }, -- Energy Library
	[198] = { 250, Position(33445, 32187, 8) }, -- Dessert Dungeons
	[199] = { 300, Position(33167, 32638, 7) }, -- Otherworld
	[201] = { 200, Position(32525, 32513, 9) }, -- Book World: Chapter II
	[202] = { 200, Position(32551, 32596, 10) }, -- Book World: Chapter III
	[203] = { 230, Position(32585, 32559, 11) }, -- Book World: Chapter IV
	[204] = { 400, Position(33008, 31922, 10) }, -- Warzone 1
	[205] = { 500, Position(33106, 32383, 7) }, -- Deep Desert
	[206] = { 500, Position(33808, 31694, 8) }, -- Ruins of Nuur (Girtablilus)
	[207] = { 500, Position(33936, 31549, 7) }, -- Issavi Goannas
	[208] = { 500, Position(33868, 31600, 7) }, -- Issavi Ogres
	[209] = { 600, Position(33853, 31831, 8) }, -- Barren Drift
	[210] = { 600, Position(32090, 31450, 11) }, -- Warzone 9 (Dwelling of the Forgotten)
	[211] = { 800, Position(32812, 32755, 9) }, -- Asura Vaults (True Asuras)
	[212] = { 800, Position(33893, 32713, 8) }, -- Asura Citadel
	[213] = { 600, Position(33836, 32348, 11) }, -- Azzilon Catacombs
	[214] = { 800, Position(33878, 32105, 7) }, -- Bloodfire Gorge (Raubritters)
	[215] = { 800, Position(33890, 32114, 4) }, -- Isle of Ada (Raubritters)
	[216] = { 600, Position(32912, 31430, 8) }, -- Norcferatu Dungeons
	[217] = { 500, Position(32914, 31451, 7) }, -- Norcferatu Fortress
	[218] = { 1000, Position(32874, 31629, 11) }, -- Forsaken Crypt
	[219] = { 800, Position(32936, 31546, 13) }, -- Unhallowed Crypt
	[220] = { 1000, Position(34039, 32619, 3) }, -- Radiant Ascendancy
	[221] = { 1200, Position(33948, 32663, 4) }, -- Radiant Skyhold
	[222] = { 600, Position(33420, 32685, 13) }, -- Ferumbras DT Seal (Grounds of Damnation)
	[223] = { 600, Position(33425, 32447, 13) }, -- Ferumbras Juggernaut Seal (Grounds of Destruction)
	[224] = { 500, Position(33230, 31441, 11) }, -- Ferumbras Plague Seal (Grounds of Plague)
	[225] = { 500, Position(33463, 32799, 8) }, -- Ferumbras Pumin Seal (Grounds of Despair)
	[226] = { 30, Position(33363, 32634, 12) }, -- Mother of Scarabs Lair -3
	[227] = { 100, Position(33260, 31947, 14) }, -- Demonwar Crypt (Askarak)
	[228] = { 80, Position(33260, 31947, 14) }, -- Demonwar Crypt (Shaburak)
	[229] = { 250, Position(32815, 32752, 9) }, -- Asura Mirror -1
	[230] = { 450, Position(33820, 32375, 5) }, -- Azzilon Castle
	[231] = { 130, Position(32721, 31480, 8) }, -- Barkless
	[232] = { 400, Position(33558, 32531, 15) }, -- Buried Cathedral -1
	[233] = { 70, Position(32349, 31677, 9) }, -- Carlin Cults
	[234] = { 400, Position(33380, 32707, 8) }, -- Cobra Bastion
	[235] = { 50, Position(33254, 32281, 10) }, -- Darashia Dragon Lords
	[236] = { 400, Position(33581, 31422, 14) }, -- Deathlings
	[237] = { 200, Position(33032, 31163, 2) }, -- Draken Walls
	[238] = { 250, Position(33032, 31163, 2) }, -- WOTE 8 Drakens
	[239] = { 50, Position(33038, 31595, 11) }, -- Edron Vampire Crypt -3
	[240] = { 400, Position(33309, 31302, 9) }, -- Falcon Bastion
	[241] = { 500, Position(33309, 31302, 9) }, -- Falcon's Eagle
	[242] = { 600, Position(33634, 32627, 14) }, -- Ferumbras Mazoran Seal
	[243] = { 1000, Position(32661, 32735, 12) }, -- Fire Library
	[244] = { 1000, Position(32588, 32569, 14) }, -- Ice Library
	[245] = { 400, Position(33595, 31420, 8) }, -- Flimsy Port Hope -1
	[246] = { 500, Position(33595, 31420, 8) }, -- Flimsy Port Hope -1/-2
	[247] = { 500, Position(31924, 32342, 8) }, -- Flimsy Venore -1/-2
	[248] = { 800, Position(31924, 32342, 8) }, -- Flimsy Venore -1/-2/-3
	[249] = { 250, Position(32677, 32654, 8) }, -- Gazer Spectres
	[250] = { 600, Position(33834, 32548, 7) }, -- Ingol Surface
	[251] = { 600, Position(33749, 32623, 8) }, -- Ingol -1
	[252] = { 600, Position(33736, 32574, 9) }, -- Ingol -2
	[253] = { 800, Position(33706, 32535, 10) }, -- Ingol -3
	[254] = { 400, Position(33852, 31440, 9) }, -- Issavi Sphinx & Crypt Wardens
	[255] = { 500, Position(33828, 31649, 10) }, -- Issavi Puzzle
	[256] = { 600, Position(33863, 31522, 9) }, -- Issavi Surface
	[257] = { 230, Position(33566, 32422, 7) }, -- Lower Roshamuul
	[258] = { 300, Position(33635, 32761, 8) }, -- Marapur Nagas
	[259] = { 300, Position(33492, 32629, 8) }, -- Nightmare Isles
	[260] = { 70, Position(33618, 31605, 9) }, -- Krailos Nightmare Scions
	[261] = { 700, Position(33275, 31058, 13) }, -- Nimmersatt's Breeding Ground
	[262] = { 500, Position(33275, 31058, 13) }, -- Nimmersatt's Boss Floor (-6)
	[263] = { 500, Position(33254, 31098, 14) }, -- Nimmersatt's Bottom Floor (-7)
	[264] = { 150, Position(33529, 31951, 13) }, -- Oramond Wildlife (Raid Inactive)
	[265] = { 180, Position(33615, 31984, 10) }, -- Oramond Golem Raid
	[266] = { 250, Position(33039, 32948, 9) }, -- Weretigers -1
	[267] = { 800, Position(33816, 32013, 10) }, -- Podzilla Quaras
	[268] = { 400, Position(33596, 32394, 9) }, -- Prison -1
	[269] = { 500, Position(33624, 32380, 10) }, -- Prison -3
	[270] = { 400, Position(33698, 32125, 7) }, -- Winter Court (Full Lap)
	[271] = { 500, Position(33591, 32341, 7) }, -- Upper Roshamuul (South)
	[272] = { 400, Position(33591, 32341, 7) }, -- Upper Roshamuul
	[273] = { 60, Position(32542, 32848, 9) }, -- Water Elementals West Port Hope
	[274] = { 200, Position(33194, 32398, 11) }, -- Werehyaenas South
	[275] = { 90, Position(33194, 32398, 11) }, -- Werehyaenas -1
	[276] = { 200, Position(33145, 32251, 11) }, -- Werelions -2
	[277] = { 130, Position(32784, 31048, 8) }, -- Yalahar Grim Reapers (Advanced)

	-- Bosses (bosses.lua in the client): in front of the lever or of the portal; level 0: no minimum
	[1001] = { 0, Position(33075, 31879, 12) }, -- Abyssador
	[1002] = { 0, Position(34032, 31714, 10) }, -- Ahau
	[1003] = { 250, Position(33819, 31774, 10) }, -- Amenef the Burning
	[1004] = { 0, Position(32246, 31249, 14) }, -- Anomaly
	[1005] = { 250, Position(34059, 32400, 14) }, -- Arbaziloth
	[1006] = { 0, Position(33268, 31481, 14) }, -- Ascending Ferumbras
	[1007] = { 250, Position(33073, 32398, 15) }, -- Bakragore
	[1008] = { 700, Position(34064, 32756, 8) }, -- Banner's Nemesis
	[1009] = { 0, Position(33442, 32052, 9) }, -- Black Vixen
	[1010] = { 0, Position(33167, 31978, 8) }, -- Bloodback
	[1011] = { 250, Position(31971, 32325, 10) }, -- Brain Head
	[1012] = { 0, Position(33519, 31465, 15) }, -- Brokul
	[1013] = { 250, Position(33073, 32367, 15) }, -- Chagorz
	[1014] = { 250, Position(33460, 31413, 13) }, -- Count Vlarkorth
	[1015] = { 0, Position(33055, 31911, 9) }, -- Darkfang
	[1016] = { 0, Position(33104, 31909, 10) }, -- Deathstrike
	[1017] = { 250, Position(33392, 31182, 10) }, -- Dragonking Zyrtarch
	[1018] = { 250, Position(32209, 32025, 13) }, -- Dream Scar
	[1019] = { 0, Position(32462, 32508, 6) }, -- Drume
	[1020] = { 250, Position(33460, 31493, 13) }, -- Duke Krule
	[1021] = { 250, Position(33521, 31444, 13) }, -- Earl Osam
	[1022] = { 0, Position(32335, 31288, 14) }, -- Eradicator
	[1023] = { 0, Position(33096, 31964, 15) }, -- Essence of Malice
	[1024] = { 250, Position(33643, 32562, 13) }, -- Faceless Bane
	[1025] = { 0, Position(32183, 31248, 14) }, -- Foreshock
	[1026] = { 0, Position(32276, 31368, 4) }, -- Gelidrazah the Frozen
	[1027] = { 250, Position(32752, 32773, 10) }, -- Ghulosh
	[1028] = { 0, Position(33099, 31978, 11) }, -- Gnomevil
	[1029] = { 250, Position(32752, 32749, 10) }, -- Gorzindel
	[1030] = { 250, Position(33859, 31854, 6) }, -- Goshnar's Cruelty
	[1031] = { 250, Position(33781, 31665, 14) }, -- Goshnar's Greed
	[1032] = { 250, Position(33778, 31601, 14) }, -- Goshnar's Hatred
	[1033] = { 250, Position(33684, 31599, 14) }, -- Goshnar's Malice
	[1034] = { 250, Position(33681, 31634, 14) }, -- Goshnar's Megalomania
	[1035] = { 250, Position(33779, 31634, 14) }, -- Goshnar's Spite
	[1036] = { 0, Position(33361, 31344, 9) }, -- Grand Master Oberon
	[1037] = { 12, Position(32436, 32658, 15) }, -- Herald of Fire
	[1038] = { 250, Position(32973, 32333, 15) }, -- Ichgahal
	[1039] = { 250, Position(33493, 31400, 8) }, -- Irgix The Flimsy
	[1040] = { 0, Position(33160, 31321, 5) }, -- Kalyassa
	[1041] = { 250, Position(33115, 32252, 12) }, -- Katex Blood Tongue
	[1042] = { 250, Position(33487, 31548, 13) }, -- King Zelos
	[1043] = { 0, Position(33619, 32306, 9) }, -- Kroazur
	[1044] = { 250, Position(32903, 31627, 14) }, -- Lady Tenebris
	[1045] = { 250, Position(32760, 32872, 14) }, -- Lloyd
	[1046] = { 250, Position(32726, 32749, 10) }, -- Lokathmor
	[1047] = { 250, Position(33427, 31493, 13) }, -- Lord Azaram
	[1048] = { 500, Position(33670, 32930, 15) }, -- Magma Bubble
	[1049] = { 0, Position(34329, 32392, 4) }, -- Maior Domus
	[1050] = { 0, Position(33594, 32648, 14) }, -- Mazoran
	[1051] = { 250, Position(32726, 32773, 10) }, -- Mazzinor
	[1052] = { 250, Position(32579, 32504, 12) }, -- Megasylvan Yselda
	[1053] = { 0, Position(32303, 31092, 14) }, -- Melting Frozen Horror
	[1054] = { 0, Position(34325, 32360, 10) }, -- Mimar Haffar
	[1055] = { 0, Position(34053, 31431, 11) }, -- Mitmah Vanguard
	[1056] = { 250, Position(32973, 32365, 15) }, -- Murcion
	[1057] = { 250, Position(33886, 31478, 6) }, -- Neferi the Spy
	[1058] = { 0, Position(32208, 31288, 14) }, -- Outburst
	[1059] = { 0, Position(34329, 32422, 4) }, -- Phosphorus
	[1060] = { 0, Position(33230, 31504, 13) }, -- Plagirath
	[1061] = { 0, Position(33461, 32356, 13) }, -- Ragiaz
	[1062] = { 150, Position(32487, 32237, 12) }, -- Ratasha
	[1063] = { 150, Position(32505, 32237, 12) }, -- Rathena
	[1064] = { 150, Position(32493, 32252, 12) }, -- Rathilda
	[1065] = { 250, Position(33898, 31388, 15) }, -- Ratmiral Blackwhiskers
	[1066] = { 0, Position(33125, 31951, 15) }, -- Ravenous Hunger
	[1067] = { 0, Position(33462, 32159, 7) }, -- Raxias
	[1068] = { 0, Position(33391, 32455, 14) }, -- Razzagorn
	[1069] = { 0, Position(32310, 31252, 14) }, -- Rupture
	[1070] = { 0, Position(33393, 32662, 6) }, -- Scarlett Etzel
	[1071] = { 0, Position(33403, 32097, 9) }, -- Shadowpelt
	[1072] = { 0, Position(33128, 31972, 9) }, -- Sharpclaw
	[1073] = { 0, Position(33435, 32789, 13) }, -- Shulgrax
	[1074] = { 250, Position(33428, 31412, 13) }, -- Sir Baeloc and Sir Nictros
	[1075] = { 250, Position(33883, 31468, 9) }, -- Sister Hetai
	[1076] = { 250, Position(33130, 32252, 12) }, -- Srezz Yellow Eyes
	[1077] = { 0, Position(33419, 32853, 11) }, -- Tarbaz
	[1078] = { 0, Position(33234, 32277, 12) }, -- Tazhadur
	[1079] = { 250, Position(33797, 31391, 6) }, -- Tentugly's Head
	[1080] = { 0, Position(33178, 31846, 15) }, -- The Armored Voidborn
	[1081] = { 0, Position(33460, 32268, 15) }, -- The Baron from Below
	[1082] = { 0, Position(32854, 32738, 10) }, -- The Blazing Rose
	[1083] = { 250, Position(32535, 31122, 15) }, -- The Brainstealer
	[1084] = { 0, Position(33324, 32110, 15) }, -- The Count of the Core
	[1085] = { 0, Position(32858, 32767, 10) }, -- The Diamond Blossom
	[1086] = { 250, Position(33744, 31506, 14) }, -- The Dread Maiden
	[1087] = { 0, Position(33275, 32317, 15) }, -- The Duke of the Depths
	[1088] = { 250, Position(32658, 32881, 14) }, -- The Enraged Thorn Knight
	[1089] = { 0, Position(33176, 31895, 15) }, -- The False God
	[1090] = { 250, Position(33739, 31471, 14) }, -- The Fear Feaster
	[1091] = { 0, Position(33581, 30997, 14) }, -- The First Dragon
	[1092] = { 150, Position(32600, 32275, 12) }, -- The Greedking
	[1093] = { 250, Position(32021, 32848, 14) }, -- The Last Lore Keeper
	[1094] = { 0, Position(32818, 32781, 11) }, -- The Lily of Night
	[1095] = { 0, Position(33198, 31476, 11) }, -- The Lord of the Lice
	[1096] = { 250, Position(33807, 32584, 12) }, -- The Monster
	[1097] = { 250, Position(32209, 32071, 15) }, -- The Nightmare Beast
	[1098] = { 250, Position(33776, 31503, 14) }, -- The Pale Worm
	[1099] = { 0, Position(33791, 31102, 9) }, -- The Percht Queen
	[1100] = { 500, Position(33553, 32752, 14) }, -- The Primal Menace
	[1101] = { 250, Position(32678, 32741, 11) }, -- The Scourge of Oblivion
	[1102] = { 0, Position(33406, 32466, 13) }, -- The Shatterer
	[1103] = { 0, Position(33114, 31888, 15) }, -- The Souldespoiler
	[1104] = { 0, Position(33071, 31871, 15) }, -- The Source of Corruption
	[1105] = { 250, Position(33011, 31664, 14) }, -- The Time Guardian
	[1106] = { 250, Position(33741, 31537, 14) }, -- The Unwelcome
	[1107] = { 250, Position(33804, 32702, 8) }, -- Timira the Many-Headed
	[1108] = { 250, Position(33563, 31477, 8) }, -- Unaz the Mean
	[1109] = { 100, Position(33923, 31626, 8) }, -- Urmahlullu the Immaculate
	[1110] = { 250, Position(33123, 32264, 12) }, -- Utua Stone Sting
	[1111] = { 250, Position(33073, 32333, 15) }, -- Vemiath
	[1112] = { 250, Position(33509, 31451, 9) }, -- Vok the Freakish
	[1113] = { 0, Position(32272, 31379, 14) }, -- World Devourer
	[1114] = { 250, Position(33123, 32240, 12) }, -- Yirkas Blue Scales
	[1115] = { 0, Position(33681, 32745, 11) }, -- Zamulosh
	[1116] = { 0, Position(33003, 31594, 11) }, -- Zorvorax
}

local lastTeleport = {}

local function answer(player, text)
	player:sendExtendedOpcode(OPCODE_TELEPORTS, text)
end

local function teleport(player, id)
	local hunt = hunts[id]
	if not hunt then
		return answer(player, "error")
	end

	local level, destination = hunt[1], hunt[2]
	if REQUIRE_LEVEL and player:getLevel() < level then
		return answer(player, "level:" .. level)
	end
	if player:isPzLocked() or player:getCondition(CONDITION_INFIGHT, CONDITIONID_DEFAULT) then
		return answer(player, "fight")
	end

	local now = systemTime()
	local playerId = player:getId()
	if now - (lastTeleport[playerId] or 0) < COOLDOWN then
		return answer(player, "wait")
	end

	local origin = player:getPosition()
	if not Tile(destination) or not player:teleportTo(destination) then
		return answer(player, "error")
	end
	lastTeleport[playerId] = now
	origin:sendMagicEffect(CONST_ME_POFF)
	destination:sendMagicEffect(CONST_ME_TELEPORT)
	answer(player, "ok:" .. id)
end

local huntTeleports = CreatureEvent("HuntTeleports")

function huntTeleports.onExtendedOpcode(player, opcode, buffer)
	if opcode == OPCODE_TELEPORTS then
		teleport(player, tonumber(buffer:match("^go:(%d+)$")))
	end
	return true
end

huntTeleports:register()

local huntTeleportsLogin = CreatureEvent("HuntTeleportsLogin")

function huntTeleportsLogin.onLogin(player)
	player:registerEvent("HuntTeleports")
	return true
end

huntTeleportsLogin:register()

local huntTeleportsLogout = CreatureEvent("HuntTeleportsLogout")

function huntTeleportsLogout.onLogout(player)
	lastTeleport[player:getId()] = nil
	return true
end

huntTeleportsLogout:register()
