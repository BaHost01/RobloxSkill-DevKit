--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Game = { title = "Ember Trail", step = nil, pulse = nil, spawn = nil }
local heroes: { [Player]: Rules.Hero } = {}

local function render(player: Player, h: Rules.Hero, message: string)
	local status = string.format("Lv %d   ·   %d HP   ·   %d bounties", h.level, h.hp, h.wins)
	World.show(player, status, message, h.hp / Rules.maxHp)
end

local function encounter(name: string, x: number, z: number, color: Color3, action: string)
	local p = World.part(name, v(4, 5, 4), v(x, 2.5, z), color)
	World.part("Sigil", v(2, 2, 2), v(x, 6.5, z), color, true).Orientation = v(0, 45, 45)
	World.label(p, string.upper(name))
	World.prompt(p, action, function(player)
		local h = heroes[player]
		if h then
			render(player, h, Rules.act(h, action))
		end
	end)
end

function Game.start()
	World.part("Valley", v(64, 2, 76), v(0, -1, -16), C.deck)
	World.part("Trail", v(7, 0.2, 32), v(0, 0, -18), C.steel)
	encounter("Guild", -12, -4, C.gold, "Bounty")
	encounter("Spring", 12, -4, C.mint, "Heal")
	encounter("Guardian", 0, -36, C.coral, "Strike")
end

function Game.join(player: Player)
	heroes[player] = Rules.new()
	render(player, heroes[player], "Accept a bounty at the gold guild.")
end

function Game.leave(player: Player)
	heroes[player] = nil
end

return Game
