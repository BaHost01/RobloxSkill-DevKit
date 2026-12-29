--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Game = { title = "Solar Works", pulse = nil }
type Plot = { state: Rules.State, folder: Folder, slot: number, center: Vector3, sign: TextLabel }
local plots: { [Player]: Plot } = {}
local occupied: { [number]: boolean } = {}
local elapsed = 0

local function render(player: Player, plot: Plot)
	local state = plot.state
	local price = Rules.price(state)
	local hint = if price
		then string.format("Collect at gold. Spend %d at blue to build.", price)
		else "Array complete! Collect the output."
	plot.sign.Text = string.format("%d STORED", state.bank)
	World.show(
		player,
		string.format("%d credits   ·   %d / %d towers", state.cash, state.level, Rules.limit),
		hint,
		state.level / Rules.limit
	)
end

local function build(plot: Plot)
	local n = plot.state.level
	local pos = plot.center + v((n - 3) * 6, 0, -11)
	World.part("Tower" .. n, v(2, 6, 2), pos + v(0, 3, 0), C.steel, false, plot.folder)
	World.part("Panel" .. n, v(5, 0.5, 6), pos + v(0, 6, 0), C.mint, true, plot.folder).Orientation =
		v(15, 0, 0)
end

function Game.start()
	World.part("Station", v(36, 2, 36), v(0, -1, 0), C.ink)
end

function Game.join(player: Player)
	local slot = 1
	while occupied[slot] do
		slot += 1
	end
	occupied[slot] = true
	local center = v(((slot - 1) % 5 - 2) * 36, 0, -math.ceil(slot / 5) * 36)
	local folder = Instance.new("Folder")
	folder.Name = "Plot_" .. player.UserId
	folder.Parent = World.map
	local ground = World.part("Plot", v(36, 2, 36), center - v(0, 1, 0), C.deck, false, folder)
	local collector = World.part("Collector", v(4, 3, 4), center + v(-9, 1.5, 4), C.gold, true, folder)
	local factory = World.part("Construction", v(4, 3, 4), center + v(9, 1.5, 4), C.blue, true, folder)
	World.label(ground, player.DisplayName .. "'s array")
	World.label(factory, "BUILD")
	local plot = {
		state = Rules.new(),
		slot = slot,
		center = center,
		folder = folder,
		sign = World.label(collector, ""),
	}
	plots[player] = plot
	build(plot)
	render(player, plot)
	World.prompt(collector, "Collect", function(visitor)
		if visitor == player and plots[player] == plot then
			Rules.collect(plot.state)
			render(player, plot)
		end
	end)
	World.prompt(factory, "Build", function(visitor)
		if visitor == player and plots[player] == plot and Rules.buy(plot.state) then
			build(plot)
			render(player, plot)
		end
	end)
end

function Game.spawn(player: Player)
	World.move(player, plots[player].center + v(0, 5, 10))
end

function Game.leave(player: Player)
	local plot = plots[player]
	occupied[plot.slot] = nil
	plots[player] = nil
	plot.folder:Destroy()
end

function Game.step(dt: number)
	elapsed += dt
	if elapsed < 1 then
		return
	end
	elapsed -= 1
	for player, plot in plots do
		Rules.tick(plot.state)
		render(player, plot)
	end
end

return Game
