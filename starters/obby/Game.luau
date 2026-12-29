--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Game = { title = "Skyline Relay", pulse = nil }
local runs: { [Player]: Rules.Run } = {}
local platforms: { BasePart } = {}
local offsets = { 0, 4, 8, 4, 0, -4, -8, -4 }
local function render(player: Player, run: Rules.Run, message: string)
	local best = if run.best then string.format("Best %.2fs", run.best) else "No time yet"
	World.show(
		player,
		string.format("Gate %d / %d   ·   %s", run.gate, #platforms, best),
		message,
		run.gate / #platforms
	)
end

function Game.start()
	World.part("Start", v(12, 2, 12), v(0, -1, 0), C.deck)
	for index, offset in offsets do
		local color = if index == #offsets then C.gold elseif index % 2 == 0 then C.blue else C.iris
		local center = v(offset, index - 1, -index * 12)
		local pad = World.part("Gate" .. index, v(9, 2, 9), center, C.deck)
		World.part("Band", v(9.05, 0.4, 9.05), center, color, true)
		World.label(pad, if index == #offsets then "FINISH" else tostring(index))
		table.insert(platforms, pad)
	end
	World.prompt(platforms[#platforms], "Run again", function(player)
		local run = runs[player]
		if run and run.gate == #platforms then
			runs[player] = Rules.new(run.best)
			World.move(player, v(0, 5, 0))
			render(player, runs[player], "Jump to gate 1 to start the clock.")
		end
	end)
end

function Game.join(player: Player)
	runs[player] = Rules.new(nil)
	render(player, runs[player], "Jump to gate 1 to start the clock.")
end

function Game.leave(player: Player)
	runs[player] = nil
end

function Game.spawn(player: Player)
	local run = runs[player]
	local pad = platforms[run.gate]
	World.move(player, if pad then pad.Position + v(0, 5, 0) else v(0, 5, 0))
end

function Game.step(_dt: number)
	for player, run in runs do
		local root = World.root(player)
		if not root then
			continue
		end
		if root.Position.Y < -10 then
			Game.spawn(player)
			continue
		end
		local pad = platforms[run.gate + 1]
		if not pad then
			continue
		end
		local d = root.Position - pad.Position
		if Rules.cross(run, d.X, d.Y, d.Z, os.clock(), #platforms) then
			local message = if run.finish
				then string.format("Finished in %.2fs! Use the pad to replay.", run.finish)
				else "Checkpoint saved. Jump to the next platform."
			render(player, run, message)
		end
	end
end

return Game
