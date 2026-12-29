--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local World = require(script.Parent.World)
local Guard = require(script.Parent.Guard)

type Mode = {
	title: string,
	start: () -> (),
	join: (Player) -> (),
	leave: (Player) -> (),
	read spawn: ((Player) -> ())?,
	read step: ((number) -> ())?,
	read pulse: ((Player) -> ())?,
}
local mode: Mode = require(script.Parent.Game)
local active: { [Player]: RBXScriptConnection } = {}
local takePulse, forgetPulse = Guard.gate(1.5)

-- All mode callbacks are synchronous. Only the character wait below yields.
World.spawnPad()
mode.start()
local function join(player: Player)
	if active[player] or player.Parent ~= Players then
		return
	end
	player:SetAttribute("MissionTitle", mode.title)
	mode.join(player)
	local function ready(character: Model)
		local spawnPlayer = mode.spawn
		if
			spawnPlayer
			and character:WaitForChild("HumanoidRootPart", 10)
			and active[player]
			and character == player.Character
		then
			spawnPlayer(player)
		end
	end
	active[player] = player.CharacterAdded:Connect(ready)
	if player.Character then
		task.spawn(ready, player.Character)
	end
end
Players.PlayerRemoving:Connect(function(player)
	if active[player] then
		active[player]:Disconnect()
		active[player] = nil
		forgetPulse(player.UserId)
		mode.leave(player)
	end
end)
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

local pulse = mode.pulse
if pulse then
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Pulse"
	remote.OnServerEvent:Connect(function(player, ...)
		if
			select("#", ...) == 0
			and active[player]
			and World.root(player)
			and takePulse(player.UserId, os.clock())
		then
			pulse(player)
		end
	end)
	remote.Parent = ReplicatedStorage.DevKit
end

local step = mode.step
if step then
	while true do
		step(math.min(task.wait(0.1), 0.5))
	end
end
