--!strict
local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local shared = game:GetService("ReplicatedStorage"):WaitForChild("DevKit")
local colors = require(shared:WaitForChild("Theme"))

local gui = Instance.new("ScreenGui")
gui.Name = "MissionHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.new(0.5, 0, 0, 8)
card.Size = UDim2.new(1, -32, 0, 106)
card.BackgroundColor3 = colors.ink
card.BackgroundTransparency = 0.06
card.BorderSizePixel = 0
card.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(390, 106)
limit.Parent = card
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
local function line(y: number, h: number, font: Enum.Font, size: number, color: Color3)
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(16, y)
	text.Size = UDim2.new(1, -32, 0, h)
	text.Text = ""
	text.TextScaled = true
	text.TextWrapped = true
	text.Font = font
	text.TextColor3 = color
	text.TextXAlignment = Enum.TextXAlignment.Left
	local bounds = Instance.new("UITextSizeConstraint")
	bounds.MaxTextSize = size
	bounds.MinTextSize = 10
	bounds.Parent = text
	text.Parent = card
	return text
end
local title = line(9, 16, Enum.Font.GothamBold, 12, colors.mint)
local status = line(27, 26, Enum.Font.GothamBold, 21, colors.ice)
local hint = line(53, 30, Enum.Font.Gotham, 14, colors.ice)
local track = Instance.new("Frame")
track.Position = UDim2.fromOffset(16, 88)
track.Size = UDim2.new(1, -32, 0, 5)
track.BorderSizePixel = 0
track.BackgroundColor3 = colors.deck
track.Parent = card
local bar = track:Clone()
bar.BackgroundColor3 = colors.mint
bar.Position = UDim2.fromOffset(0, 0)
bar.Size = UDim2.fromScale(0, 1)
bar.Parent = track

local function readText(name: string, fallback: string): string
	local value = player:GetAttribute(name)
	return if type(value) == "string" then value else fallback
end

local function refresh()
	title.Text = string.upper(readText("MissionTitle", "DevKit"))
	status.Text = readText("MissionStatus", "Joining...")
	hint.Text = readText("MissionHint", "")
end
local function progress()
	local fraction = player:GetAttribute("MissionProgress")
	local value = if type(fraction) == "number" then math.clamp(fraction, 0, 1) else 0
	TweenService:Create(bar, TweenInfo.new(0.15), { Size = UDim2.fromScale(value, 1) }):Play()
end
for _, name in { "MissionTitle", "MissionStatus", "MissionHint" } do
	player:GetAttributeChangedSignal(name):Connect(refresh)
end
player:GetAttributeChangedSignal("MissionProgress"):Connect(progress)
refresh()
progress()
gui.Parent = player:WaitForChild("PlayerGui")

local function bind(child: Instance)
	if child.Name ~= "Pulse" or not child:IsA("RemoteEvent") then
		return
	end
	ContextActionService:BindAction("OrbitPulse", function(_, state)
		if state == Enum.UserInputState.Begin then
			child:FireServer()
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode.F, Enum.KeyCode.ButtonX)
	ContextActionService:SetTitle("OrbitPulse", "Pulse")
end
shared.ChildAdded:Connect(bind)
for _, child in shared:GetChildren() do
	bind(child)
end
