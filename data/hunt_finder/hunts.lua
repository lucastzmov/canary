-- Hunts do Hunt Finder (janela do client). Para criar uma hunt nova, copie um bloco e ajuste; depois use
-- "/reload scripts" (ou reinicie o servidor). O client não guarda nada: ele pede esta lista ao servidor.
--
-- Campos:
--   id          texto único, sem espaços (é o que o client envia ao clicar em "Ir")
--   name        título do card
--   level       nível mínimo
--   xp, loot    estimativa por hora (só informativo, escrita à mão)
--   local       texto do campo "Local"
--   group       tamanho de grupo recomendado: 1 solo, 2 dupla, 4 grupo de 4
--   vocations   quem aparece na lista (knight, paladin, sorcerer, druid, monk)
--   monsters    nomes exatos dos monstros (a imagem vem do próprio monstro)
--   position    para onde o jogador é levado
--   note        (opcional) dica mostrada no ícone "i"
--   premium     (opcional) true exige premium
return {
	{
		id = "dragon-lair",
		name = "Dragon Lair",
		level = 60,
		xp = 450000,
		loot = 180000,
		["local"] = "Venore",
		group = 1,
		vocations = { "knight", "paladin", "sorcerer", "druid", "monk" },
		monsters = { "Dragon", "Dragon Lord" },
		position = Position(32793, 32306, 12),
	},
	{
		id = "behemoth-cave",
		name = "Behemoth Cave",
		level = 90,
		xp = 780000,
		loot = 310000,
		["local"] = "Edron",
		group = 2,
		vocations = { "knight", "paladin", "monk" },
		monsters = { "Behemoth" },
		position = Position(33296, 31661, 13),
	},
	{
		id = "giant-spider-nest",
		name = "Giant Spider Nest",
		level = 120,
		xp = 640000,
		loot = 250000,
		["local"] = "Port Hope",
		group = 1,
		vocations = { "knight", "paladin", "sorcerer", "druid", "monk" },
		monsters = { "Giant Spider" },
		position = Position(32880, 32583, 11),
	},
	{
		id = "hydra-cave",
		name = "Hydra Cave",
		level = 200,
		xp = 1400000,
		loot = 520000,
		["local"] = "Oramond",
		group = 2,
		vocations = { "knight", "paladin", "sorcerer", "druid" },
		monsters = { "Hydra", "Serpent Spawn" },
		position = Position(33590, 31936, 14),
	},
	{
		id = "medusa-tower",
		name = "Medusa Tower",
		level = 250,
		xp = 1900000,
		loot = 700000,
		["local"] = "Port Hope",
		group = 4,
		vocations = { "knight", "paladin", "sorcerer", "druid" },
		monsters = { "Medusa", "Serpent Spawn" },
		position = Position(32869, 32827, 2),
	},
	{
		id = "cobra-bastion",
		name = "Cobra Bastion",
		level = 300,
		xp = 5500000,
		loot = 1100000,
		["local"] = "Darashia",
		group = 4,
		vocations = { "knight", "paladin", "sorcerer", "druid", "monk" },
		monsters = { "Cobra Assassin" },
		position = Position(33389, 32640, 3),
	},
	{
		id = "werelions",
		name = "Werelions",
		level = 350,
		xp = 2900000,
		loot = 673000,
		["local"] = "Venore",
		group = 1,
		vocations = { "knight", "paladin", "monk" },
		monsters = { "Werelion" },
		position = Position(33082, 32244, 11),
		note = "Leve proteção contra gelo.",
	},
	{
		id = "marapur-turtles",
		name = "Marapur Turtles",
		level = 400,
		xp = 2500000,
		loot = 1100000,
		["local"] = "Marapur",
		group = 1,
		vocations = { "knight", "paladin" },
		monsters = { "Two-Headed Turtle", "Foam Stalker" },
		position = Position(33742, 32737, 8),
		note = "Dano de veneno: leve antídoto.",
	},
	{
		id = "hellhound-pits",
		name = "Hellhound Pits",
		level = 450,
		xp = 4200000,
		loot = 1300000,
		["local"] = "Edron",
		group = 2,
		vocations = { "knight", "paladin", "sorcerer", "druid" },
		monsters = { "Hellhound", "Demon" },
		position = Position(33103, 31690, 12),
	},
	{
		id = "juggernaut-lair",
		name = "Juggernaut Lair",
		level = 600,
		xp = 6800000,
		loot = 2100000,
		["local"] = "Edron",
		group = 4,
		vocations = { "knight", "paladin", "sorcerer", "druid", "monk" },
		monsters = { "Juggernaut", "Hellhound" },
		position = Position(33222, 31610, 9),
	},
}
