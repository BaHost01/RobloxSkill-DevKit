--!strict
local Players = game:GetService("Players")
local Theme = require(game:GetService("ReplicatedStorage").DevKit.Theme)
local Guard = require(script.Parent.Guard)

local World = { colors = Theme }
local map = Instance.new("Folder")
map.Name = "DevKitMap"
map.Parent = workspace
World.map = map

function World.part(
	name: string,
	size: Vector3,
	position: Vector3,
	color: Color3,
	neon: boolean?,
	parent: Instance?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = position
	p.Color = color
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or map
	return p
end

function World.label(part: BasePart, text: string): TextLabel
	local sign = Instance.new("BillboardGui")
	sign.Name = "Marker"
	sign.Size = UDim2.fromOffset(180, 36)
	sign.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y / 2 + 3, 0)
	sign.MaxDistance = 82
	sign.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Theme.ice
	label.TextStrokeTransparency = 0.25
	label.TextSize = 15
	label.Text = text
	label.Parent = sign
	sign.Parent = part
	return label
end

function World.root(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return root
	end
	return nil
end

function World.move(player: Player, position: Vector3)
	local character = player.Character
	local root = World.root(player)
	if character and root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		character:PivotTo(CFrame.new(position))
	end
end

function World.show(player: Player, status: string, hint: string, progress: number)
	player:SetAttribute("MissionStatus", status)
	player:SetAttribute("MissionHint", hint)
	player:SetAttribute("MissionProgress", math.clamp(progress, 0, 1))
end

local take, forget = Guard.gate(0.3)
Players.PlayerRemoving:Connect(function(player)
	forget(player.UserId)
end)

function World.prompt(part: BasePart, action: string, callback: (Player) -> ()): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = part.Name
	prompt.ActionText = action
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player)
		if player.Parent ~= Players or not prompt.Enabled or not part:IsDescendantOf(map) then
			return
		end
		local root = World.root(player)
		if
			root
			and Guard.inRange((root.Position - part.Position).Magnitude, prompt.MaxActivationDistance)
			and take(player.UserId, os.clock())
		then
			callback(player)
		end
	end)
	prompt.Parent = part
	return prompt
end

function World.spawnPad()
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 0.5, 0)
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Color = Theme.mint
	spawn.Material = Enum.Material.Neon
	spawn.Parent = map
end

return World
