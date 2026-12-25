--[[
	Server/Services/Player/FlyServer.luau
	Author: @orangecash

	This file is the server handler for the fly client event. It has functions
	for starting/stopping flight and handling payloads.

	FlyServer.SetSender(function? callback): void - Sets the callback used to
	send named fly events to clients as callback(player, name, payload).

	FlyServer.GetSpeed(Player player): number - Returns the player's saved fly
	speed or the default fly speed.

	FlyServer.SetSpeed(
		Player player, number speed
	): number - Clamps and stores a player's fly speed, updating an active
	flight state and returning the stored value.

	FlyServer.Start(Player player): (bool, string?) - Starts flight for a player
	and changes other character properties.

	FlyServer.Stop(
		Player player, bool? notify
	): (bool, string?) - Stops flight and resets the character back to normal.

	FlyServer.Validate(table payload): bool - Validates a fly event payload,
	accepting only input actions with allowed fields, finite numbers, and a
	Vector3 position.

	FlyServer.Handle(
		Player player, table payload
	): void - Handles a client input payload while the player is flying.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = VRTXAdmin:WaitForChild("Shared")
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local Fly = require(Shared:WaitForChild("Core"):WaitForChild("Fly"))
local RateLimit = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("RateLimit"))
local Character = require(script.Parent:WaitForChild("Character"))
local Structures = require(script.Parent:WaitForChild("Structures"))

local FLY_TWEEN_INFO = TweenInfo.new(0.05, Enum.EasingStyle.Linear)

local INPUT_WINDOW = 1
local INPUT_LIMIT = 60

local ALLOWED_FIELDS = {
	action = true,
	position = true,
	yaw = true,
	pitch = true,
}

local FlyServer = {}

local states = {}
local speeds = {}
local sender = nil
local allowInput = RateLimit.CreateBucket(INPUT_WINDOW, INPUT_LIMIT)

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function poseCFrame(position, yaw, pitch)
	return CFrame.new(position) * Fly.Rotation(yaw, pitch)
end

local function resetMotion(root)
	root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
end

local function disconnectAll(connections)
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)
end

function FlyServer.SetSender(callback)
	sender = callback
end

function FlyServer.GetSpeed(player)
	return speeds[player.UserId] or Fly.DefaultSpeed
end

function FlyServer.SetSpeed(player, speed)
	speed = Fly.ClampSpeed(speed)
	speeds[player.UserId] = speed

	local state = states[player]

	if state then
		state.speed = speed
	end

	return speed
end

function FlyServer.Start(player)
	local existing = states[player]

	if existing then
		if existing.root and existing.root.Parent == player.Character then
			return true
		end

		FlyServer.Stop(player, false)
	end

	local character = player.Character
	local root = Character.Root(player)

	if not root then
		return false, "player has no character"
	end

	Structures.SnapToBounds(player)

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local look = root.CFrame.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	local pitch = math.asin(math.clamp(-look.Y, -1, 1))

	local state = {
		player = player,
		character = character,
		root = root,
		humanoid = humanoid,
		anchored = root.Anchored,
		autoRotate = if humanoid then humanoid.AutoRotate else nil,
		position = root.Position,
		yaw = yaw,
		pitch = pitch,
		speed = FlyServer.GetSpeed(player),
		connections = {},
	}

	root.Anchored = true
	resetMotion(root)

	if humanoid then
		humanoid.AutoRotate = false

		table.insert(state.connections, humanoid.Died:Connect(function()
			FlyServer.Stop(player, true)
		end))
	end

	table.insert(state.connections, player.CharacterRemoving:Connect(function(removed)
		if state.character == removed then
			FlyServer.Stop(player, true)
		end
	end))

	states[player] = state
	return true
end

function FlyServer.Stop(player, notify)
	local state = states[player]

	if not state then
		return false, "player is not flying"
	end

	states[player] = nil
	disconnectAll(state.connections)

	if state.tween then
		state.tween:Cancel()
		state.tween = nil
	end

	local root = state.root

	if root and root.Parent then
		root.CFrame = poseCFrame(state.position, state.yaw, state.pitch)
		root.Anchored = state.anchored
		resetMotion(root)
	end

	local humanoid = state.humanoid

	if humanoid and humanoid.Parent and state.autoRotate ~= nil then
		humanoid.AutoRotate = state.autoRotate
	end

	if notify and sender then
		sender(player, Protocol.Events.Fly, {
			active = false,
		})
	end

	return true
end

local function handleInput(state, payload)
	local position = payload.position
	local current = state.position
	local delta = position - current
	local distance = delta.Magnitude
	local maxStep = (state.speed or Fly.DefaultSpeed) * 0.2

	if distance > maxStep then
		position = current + delta.Unit * maxStep
	end

	position = Structures.ClampPosition(state.player, position)
	local yaw = payload.yaw
	local pitch = Fly.ClampPitch(payload.pitch)

	state.position = position
	state.yaw = yaw
	state.pitch = pitch

	local target = poseCFrame(state.position, state.yaw, state.pitch)

	if state.tween then
		state.tween:Cancel()
	end

	state.tween = TweenService:Create(state.root, FLY_TWEEN_INFO, {
		CFrame = target,
	})

	state.tween:Play()
end

function FlyServer.Validate(payload)
	if payload.action ~= "input" then
		return false
	end

	for key in pairs(payload) do
		if not ALLOWED_FIELDS[key] then
			return false
		end
	end

	local position = payload.position

	if typeof(position) ~= "Vector3" then
		return false
	end

	if not (isFiniteNumber(payload.yaw) and isFiniteNumber(payload.pitch)) then
		return false
	end

	local x, y, z = position.X, position.Y, position.Z

	return isFiniteNumber(x) and isFiniteNumber(y) and isFiniteNumber(z)
end

function FlyServer.Handle(player, payload)
	if not allowInput(player) then
		return
	end

	local state = states[player]
	if not state then return end

	local root = state.root

	if not root or not root.Parent or player.Character ~= state.character then
		FlyServer.Stop(player, true)
		return
	end

	handleInput(state, payload)
end

Players.PlayerRemoving:Connect(function(player)
	speeds[player.UserId] = nil

	if states[player] then
		FlyServer.Stop(player, false)
	end
end)

return FlyServer
