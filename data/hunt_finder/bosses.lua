-- Bosses do Hunt Finder. A "position" é o lugar da alavanca da sala do boss (onde o jogador fica antes de puxar):
-- o jogador é levado até lá e entra pela alavanca normal, que confere cooldown e requisitos.
--
-- Campos: id, name (título), monster (nome exato do monstro/boss: imagem e cooldown vêm dele), level, players
-- (máximo na sala), cooldown (horas, só informativo), local, position, premium (opcional).
return {
	{
		id = "urmahlullu",
		name = "Urmahlullu, o Imaculado",
		monster = "Urmahlullu the Immaculate",
		level = 100,
		players = 5,
		cooldown = 20,
		["local"] = "Issavi",
		position = Position(33918, 31626, 8),
	},
	{
		id = "arbaziloth",
		name = "Arbaziloth",
		monster = "Arbaziloth",
		level = 250,
		players = 5,
		cooldown = 20,
		["local"] = "Marapur",
		position = Position(34058, 32396, 14),
	},
	{
		id = "lady-tenebris",
		name = "Lady Tenebris",
		monster = "Lady Tenebris",
		level = 250,
		players = 10,
		cooldown = 20,
		["local"] = "Farmine",
		position = Position(32902, 31623, 14),
	},
	{
		id = "dread-maiden",
		name = "A Donzela do Pavor",
		monster = "The Dread Maiden",
		level = 250,
		players = 5,
		cooldown = 20,
		["local"] = "Issavi",
		position = Position(33739, 31506, 14),
	},
	{
		id = "ragiaz",
		name = "Ragiaz",
		monster = "Ragiaz",
		level = 300,
		players = 10,
		cooldown = 20,
		["local"] = "Darashia",
		position = Position(33456, 32356, 13),
	},
	{
		id = "ascending-ferumbras",
		name = "Ferumbras Ascendente",
		monster = "Ascending Ferumbras",
		level = 400,
		players = 10,
		cooldown = 20,
		["local"] = "Issavi",
		position = Position(33270, 31477, 14),
	},
}
