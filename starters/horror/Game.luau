--!strict
local World = require(script.Parent.World)
local Rules = require(script.Parent.Rules)
local C = World.colors
local v = Vector3.new
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Game = { title = "Last Signal", pulse = nil, spawn = nil }
local state = Rules.new()
local relays: { Part } = {}
local hunter: Part
local home = v(0, 3, -38)
local paused = 0
local shown = -1

local function tell(player: Player)
	local hint = if state.result
		then state.result .. "  •  Resetting..."
		elseif state.count == 3 then "Reach the green exit before the power dies!"
		else "Restore blue relays. Avoid the red light."
	World.show(
		player,
		string.format("%d / 3 online   ·   %ds", state.count, math.ceil(state.time)),
		hint,
		state.count / 3
	)
end

local function broadcast()
	shown = math.ceil(state.time)
	for _, player in Players:GetPlayers() do
		tell(player)
	end
end

local function lamp(part: Part)
	local light = Instance.new("PointLight")
	light.Range = 24
	light.Brightness = 2
	light.Color = part.Color
	light.Parent = part
end

function Game.start()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1
	Lighting.Ambient = Color3.fromRGB(50, 55, 76)
	Lighting.OutdoorAmbient = Lighting.Ambient
	World.part("Station", v(92, 2, 92), v(0, -1, -24), C.ink)
	for _, sign in { -1, 1 } do
		World.part("Wall", v(92, 14, 1), v(0, 7, -24 + sign * 46), C.deck)
		World.part("Wall", v(1, 14, 92), v(46 * sign, 7, -24), C.deck)
		for z = -52, 4, 14 do
			World.part("Guide light", v(0.4, 0.2, 8), v(sign * 20, 0.1, z), C.iris, true)
		end
	end
	for i, pos in { v(-34, 2, -12), v(34, 2, -12), v(0, 2, -60) } do
		local relay = World.part("Relay" .. i, v(3, 4, 3), pos, C.blue, true)
		relays[i] = relay
		lamp(relay)
		World.label(relay, "RELAY " .. i)
		World.prompt(relay, "Restore", function(_player)
			if Rules.restore(state, i) then
				relay.Color = C.mint
				broadcast()
			end
		end)
	end
	local exit = World.part("Exit", v(10, 8, 2), v(0, 4, 16), C.mint, true)
	lamp(exit)
	World.label(exit, "EXIT")
	World.prompt(exit, "Escape", function(_player)
		if Rules.escape(state) then
			broadcast()
		end
	end)
	hunter = World.part("Warden", v(5, 5, 5), home, C.coral, true)
	hunter.Shape = Enum.PartType.Ball
	hunter.CanCollide = false
	lamp(hunter)
end

function Game.join(player: Player)
	tell(player)
end
function Game.leave(_player: Player) end

function Game.step(dt: number)
	if state.result then
		paused += dt
		if paused >= 5 then
			state = Rules.new()
			paused = 0
			hunter.Position = home
			for _, relay in relays do
				relay.Color = C.blue
			end
			for _, player in Players:GetPlayers() do
				World.move(player, v(0, 5, 0))
			end
			broadcast()
		end
		return
	end
	local target: Player? = nil
	local nearest = math.huge
	local direction = Vector3.zero
	for _, player in Players:GetPlayers() do
		local root = World.root(player)
		if not root then
			continue
		end
		local offset = (root.Position - hunter.Position) * v(1, 0, 1)
		if offset.Magnitude < nearest then
			nearest, target, direction = offset.Magnitude, player, offset
		end
	end
	if not target then
		return
	end
	if nearest <= 4 then
		World.move(target, v(0, 5, 0))
		hunter.Position = home
		Rules.advance(state, 6)
	else
		hunter.Position += direction.Unit * math.min(nearest, (7 + state.count) * dt)
	end
	Rules.advance(state, dt)
	if shown ~= math.ceil(state.time) or state.result then
		broadcast()
	end
end

return Game
