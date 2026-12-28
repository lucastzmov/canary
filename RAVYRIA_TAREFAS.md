# Ravyria: tarefas do Canary

Lista do que já foi feito e do que falta fazer no servidor. O client tem a própria lista, no arquivo de mesmo nome do repositório `kinetix-otc`.

Última atualização: 28/12/2026

## Como usar

- Todo commit que muda o servidor atualiza este arquivo no mesmo commit.
- Tarefa pronta: marque com `[x]`, mova para **Feito** e escreva a data. O commit aparece no histórico do arquivo; os antigos estão com o código.
- Problema novo: entra em **A fazer**.
- **Feito** quer dizer que está na `main`. Se ainda falta conferir no jogo, a tarefa também aparece em **Falta testar no jogo**.
- Nada novo entra nos arquivos originais do Canary: o que é nosso fica em `custom` ou com nome próprio.

## A fazer

- [ ] Teleports: antes de abrir o servidor, religar o level mínimo (`REQUIRE_LEVEL` no `hunt_teleports.lua` e no `teleports.lua` do client)
- [ ] Banner's Return: valores estimados por falta de fonte. São eles a vida e os ataques do Banner's Nemesis e dos ajudantes, o dano do Onyx Beast, o efeito de cada Scorch Level, a chance dos orbes, a ilha do Ashen Beast e a aparência dos NPCs
- [ ] Update 15.40: falta fonte para a posição dos outros monstros, para o Frenzy (Omega Battler e Giant Rat), para o suporte de armas do Omega Moonbreaker e para os ataques do Greed Elemental
- [ ] Targuna: posição e dano de fogo dos Infernoid Spiritual continuam estimados. A TibiaWiki só diz que ficam no Crimson Court
- [ ] Quest dos ratos: valores estimados por falta de fonte. São eles o dano e a chance dos ataques dos bosses, qual portal é da Ratasha e qual é da Rathena, o tempo de 10 minutos e os animais de Ratlantis, a velocidade do gato e as moedas do labirinto, e o lugar do Greed Monger
- [ ] Quest dos ratos: faltam os prêmios de montaria e roupa (chaves do ratmobile, piece of ratwear) e os itens rodent quiver e plasma ring. A conquista Never Enough não existe nos dados do client
- [ ] Banner's Return: faltam a roupa Omega Knight, a conversa opcional com a Captain Marie-Denise Banner e a conquista Last of Xenom's Men, que não existe nos dados do client. O portão dos 25 Builders só vale para entrar no boss, porque as hunts continuam abertas

## Para o futuro

Decidido que não é para agora.

- [ ] Sons da 15.40: o Tibia inteiro com som. Fica para bem mais adiante, por decisão do Lucas em 24/12/2026

## Falta testar no jogo

- [ ] Teleports: cerca de 55 destinos foram calculados pelos spawns do mapa e ninguém andou neles ainda. Conferir se o lugar de chegada é bom
- [ ] Teleports: conferir os pontos de chegada dos bosses e quais ainda pedem a quest para começar a luta
- [ ] Personagem novo nasce em Newhaven e vê a janela de vocação
- [ ] Hunts da 15.40 e conversa com o Captain Ravyr em Edron e Venore
- [ ] Pema, Elgar ou Murim: a compra chega na mochila
- [ ] Respawn no tempo configurado
- [ ] Pirat Mate solta o Energy Beam
- [ ] Executioner's Throw não acerta quem lançou a magia
- [ ] Soulpit: a onda avança com um summon vivo
- [ ] Comprar as casas de Targuna, usar as portas e colocar camas (o mapa não traz as camas prontas)
- [ ] Tarefas de stash de Targuna e a loja do Hector The Mentor
- [ ] Dano dos monstros da 15.40, principalmente Greater Greed e os Builders
- [ ] Quest dos ratos: percorrer com um personagem de verdade e dizer se os bosses estão fortes ou fracos demais
- [ ] Quest Banner's Return: percorrer com um personagem de verdade e dizer se o Onyx Beast e o Banner's Nemesis estão fortes ou fracos demais
- [ ] Sala do Brain Head: conferir no jogo se o erro sumiu

## Feito

### 28/12/2026

- [x] Teleports: o servidor leva o jogador para 276 hunts e para a alavanca ou o portal de 116 bosses quando ele pede pela janela do client. O level mínimo está desligado durante os testes (`REQUIRE_LEVEL`), não funciona em combate, não cobra nada e não exige quest (`custom/ravyria/hunt_teleports.lua`)

### 27/12/2026

- [x] VIP: as armas de exercício continuam sozinhas com a próxima da mochila, e o Henricus dá as 7 bênçãos em vez de 5. O bônus de 10% de experiência é o `vipBonusExp` do `config.lua`
- [x] Personagem novo nasce no level 8 em Thais, já com a vocação escolhida na criação (site e client). Newhaven e Targuna continuam no mapa

### 24/12/2026

- [x] Servidor da VPS atualizado e recompilado, com a correção da sala do Brain Head (`850b6b08`) e as quests da 15.40
- [x] Quests da 15.40: os arquivos com os dados das quests podem ser carregados em qualquer ordem. Na VPS elas não carregavam por causa disso
- [x] Update 15.40: quest Banner's Return do início ao fim, com as pistas em Bounac, os orbes do templo, o Red Gullet (Scorch Level, Blood Cinders, anéis, loja da Ash Sentry) e o boss Banner's Nemesis com escolha de dificuldade
- [x] Update 15.40: quest dos ratos (I Smell a Rat) do início ao fim, com o Walton em Thais, Ratlantis, o labirinto e os bosses Ratasha, Rathilda, Rathena, Rattila e The Greedking
- [x] Update 15.40: ataques e resistências dos monstros conforme a TibiaWiki, e os sete Builders nos telhados da Darkfire Gorge
- [x] Newhaven e Targuna: dano, resistências e loot do Muglex Clan Chief e resistências do Infernoid Spiritual conforme a TibiaWiki
- [x] Targuna: tarefas de guardar e tirar um item do stash, e o NPC Hector The Mentor no acampamento a leste de Thais
- [x] Targuna: as duas casas (Targuna Cottage 1 e 2) podem ser compradas. O servidor passou a carregar as casas dos mapas custom
- [x] Cada mapa do Ravyria tem o próprio arquivo de zonas, para corrigir o erro da sala do Brain Head (`850b6b08`)
- [x] Newhaven e Targuna: novo começo do jogo, com mapas, NPCs, monstros, quests e barcos (`03f48cb5`)
- [x] Hunts da 15.40 e todas as nossas hunts em arquivos próprios dentro de `custom` (`4c30d39d`)
- [x] Hunts da 13.40 à 15.30, com mapa, monstros e entradas (`4d4a5aa`)
- [x] Monstros nas hunts da 13.20 à 13.40 que estavam vazias (`533aa20`)
- [x] Novidades do repositório original trazidas para a nossa `main` (`af06b53`)

### 23/12/2026

- [x] Lootmonger, Battlemart e Imbuement Assistant em Thais (`628148c`)
- [x] Limite na fila de envio de cada conexão, para proteger a memória do servidor (`2d14cbd`)
- [x] Soulpit: a onda avança quando só restam summons de jogador (`3e36c7b`)
- [x] Magias em cadeia não escolhem mais quem lançou como alvo (`ac1c734`)
- [x] Monstros voltam a usar Energy Beam e Great Energy Beam (`d69bdfd`)
- [x] O tempo de respawn conta a partir da remoção do monstro (`8942227`)
- [x] Enpa-Deia Pema, Elgar e Murim entregam as compras (`3cda49b`)
- [x] Datas no horário local e sem casas decimais (`456b85d`)
- [x] Wayland Smythers só aceita armas sem tier (`bcd151f`) e fica no mapa custom (`94c8001`)
- [x] Mapa principal usa o arquivo oficial de NPCs (`849d552`)
- [x] Charms com munição de área e pacote de erro de login (`218a717`)
- [x] Equipamentos, montarias e outfit da 15.20 (`9a68aa9`)
- [x] Partes que faltavam da 15.25 (`ae46a08`)
- [x] O servidor avisa o client quais posturas estão ativas (`766b259`)
- [x] Vocações: mana buffer, posturas promovidas, magias de escudo e perks da Wheel (`5740e93`)
- [x] Hunt Finder retirado do servidor (`74b5966`)

### 22/12/2026

- [x] Servidor de teste libera no login todos os outfits com addons (`aca15d1`), montarias (`f8a983e`) e familiares (`a2e4acc`)
