--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Game = { title = "First Light", step = nil, pulse = nil, spawn = nil }
local counts: { [Player]: number } = {}

function Game.start()
	World.part("Deck", v(46, 2, 46), v(0, -1, 0), C.deck)
	local beacon = World.part("Beacon", v(4, 6, 4), v(0, 3, -13), C.blue, true)
	World.label(beacon, "BEACON")
	World.prompt(beacon, "Charge", function(player)
		if not counts[player] then
			return
		end
		local count = Rules.charge(counts[player])
		counts[player] = count
		World.show(
			player,
			string.format("Charge %d / 3", count),
			if count == 3 then "Signal online! Activate to start again." else "Keep charging the beacon.",
			count / 3
		)
	end)
end

function Game.join(player: Player)
	counts[player] = 0
	World.show(player, "Power the beacon", "Approach the blue tower and use the prompt.", 0)
end

function Game.leave(player: Player)
	counts[player] = nil
end

return Game
