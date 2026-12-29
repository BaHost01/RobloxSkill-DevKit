--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Players = game:GetService("Players")
local Game = { title = "Closing Orbit", spawn = nil }
local center = v(0, 0, -112)
local alive: { [Player]: number } = {}
local ring: Part
local playing = false
local solo = false
local timer = 6
local message = "Ready up"
local accumulator = 0

local function safeZone()
	local radius, x, z = Rules.circle(timer)
	local origin = center + v(x, 0, z)
	ring.Size = v(0.25, radius * 2, radius * 2)
	ring.Position = origin
	return radius, origin
end

function Game.start()
	World.part("Lobby", v(36, 2, 36), v(0, -1, 0), C.deck)
	World.part("Arena", v(116, 2, 116), center - v(0, 1, 0), C.deck)
	ring = World.part("Safe zone", v(0.25, 88, 88), center, C.blue, true)
	ring.Shape = Enum.PartType.Cylinder
	ring.Orientation = v(0, 0, 90)
	ring.CanCollide = false
	ring.Transparency = 0.35
end

function Game.join(player: Player)
	World.show(player, "Waiting for next round", "Stay in blue. Use F, gamepad X or Pulse.", 0)
end
function Game.leave(player: Player)
	alive[player] = nil
end

local function beginRound()
	local roster = {}
	for _, p in Players:GetPlayers() do
		if World.root(p) then
			table.insert(roster, p)
		end
	end
	if #roster == 0 then
		return
	end
	solo = #roster == 1
	playing = true
	timer = Rules.duration
	safeZone()
	for i, p in roster do
		local angle = 2 * math.pi * i / #roster
		alive[p] = Rules.health
		World.move(p, center + v(math.cos(angle) * 30, 5, math.sin(angle) * 30))
	end
end

function Game.pulse(player: Player)
	local root = World.root(player)
	if not playing or not alive[player] or not root then
		return
	end
	for other in alive do
		local target = World.root(other)
		if other == player or not target then
			continue
		end
		local offset = (target.Position - root.Position) * v(1, 0, 1)
		if Rules.canPush(offset.Magnitude) then
			World.move(other, target.Position + offset.Unit * 12)
		end
	end
end

function Game.step(dt: number)
	accumulator += dt
	if accumulator < 0.2 then
		return
	end
	local elapsed = accumulator
	accumulator = 0
	timer = math.max(0, timer - elapsed)
	if not playing then
		for _, p in Players:GetPlayers() do
			World.show(p, message, string.format("Next round in %ds", math.ceil(timer)), 1 - timer / 6)
		end
		if timer <= 0 then
			beginRound()
		end
		return
	end
	local radius, origin = safeZone()
	local count = 0
	local last: Player? = nil
	for p, hp in alive do
		local root = World.root(p)
		if root and root.Position.Y > -5 then
			local distance = ((root.Position - origin) * v(1, 0, 1)).Magnitude
			hp = Rules.damage(hp, distance, radius, elapsed)
		else
			hp = 0
		end
		if hp <= 0 then
			alive[p] = nil
			World.move(p, v(0, 5, 0))
			World.show(p, "Knocked out", "Watch from the lobby until the next round.", 0)
		else
			alive[p] = hp
			count += 1
			last = p
			World.show(
				p,
				string.format("%d shield   ·   %ds", math.ceil(hp), math.ceil(timer)),
				if solo
					then "Solo drill. Follow the blue circle."
					else "Stay in blue. Pulse nearby rivals with F / X / touch.",
				hp / Rules.health
			)
		end
	end
	if Rules.finished(count, solo, timer) then
		message = if count == 1 and last then last.DisplayName .. " wins!" else "Draw"
		for p in alive do
			World.move(p, v(0, 5, 0))
		end
		table.clear(alive)
		playing = false
		timer = 6
	end
end

return Game
