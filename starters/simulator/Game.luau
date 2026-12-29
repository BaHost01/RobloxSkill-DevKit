--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Game = { title = "Prism Quarry", step = nil, pulse = nil, spawn = nil }
local miners: { [Player]: Rules.Miner } = {}

local function refresh(player: Player, miner: Rules.Miner, message: string)
	local status = string.format(
		"%d / %d gems   ·   %d credits   ·   Lv %d",
		miner.gems,
		Rules.capacity,
		miner.cash,
		miner.level
	)
	World.show(player, status, message, miner.gems / Rules.capacity)
end

local function station(name: string, position: Vector3, color: Color3, action: string)
	World.part("Plinth", v(8, 1, 8), position + v(0, 0.5, 0), C.steel)
	local p = World.part(name, v(3, 4, 3), position + v(0, 3, 0), color, true)
	p.Orientation = v(0, 45, 0)
	World.label(p, string.upper(name))
	World.prompt(p, action, function(player)
		local miner = miners[player]
		if miner then
			refresh(player, miner, Rules.act(miner, action))
		end
	end)
end

function Game.start()
	World.part("Quarry", v(64, 2, 54), v(0, -1, 0), C.deck)
	for x = -1, 1 do
		station("Prism", v(x * 16, 0, -16), C.iris, "Mine")
	end
	station("Market", v(-15, 0, 6), C.gold, "Sell")
	station("Workshop", v(15, 0, 6), C.blue, "Upgrade")
end

function Game.join(player: Player)
	miners[player] = Rules.new()
	refresh(player, miners[player], "Mine a violet prism. Sell gems at the gold market.")
end

function Game.leave(player: Player)
	miners[player] = nil
end

return Game
