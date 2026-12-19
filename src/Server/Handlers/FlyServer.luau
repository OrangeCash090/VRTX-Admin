--[[
	Server/Handlers/FlyServer.luau
	Author: @orangecash

	This file is the server handler for the fly client event. It has functions
	for starting/stopping flight and handling payloads.

	FlyServer.SetSender(function? callback): void - Sets the callback used to
	send fly events back to clients.

	FlyServer.GetSpeed(Player player): number - Returns the player's saved fly
	speed or FlyConfig.Speed.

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
local FlyConfig = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Misc"):WaitForChild("FlyConfig"))
local RateLimit = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("RateLimit"))
local Structures = require(script.Parent.Parent:WaitForChild("Actions"):WaitForChild("Structures"))

local FLY_TWEEN_INFO = TweenInfo.new(0.05, Enum.EasingStyle.Linear)

local INPUT_WINDOW = 1
local INPUT_LIMIT = 60

local ALLOWED_FIELDS = {
	action = true,
	kind = true,
	position = true,
	yaw = true,
	pitch = true,
}

local FlyServer = {}
FlyServer.Kinds = { "fly" }

local states = {}
local speeds = {}
local sender = nil
local allowInput = RateLimit.CreateBucket(INPUT_WINDOW, INPUT_LIMIT)

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function clearConnections(state)
	if state.died then
		state.died:Disconnect()
		state.died = nil
	end

	if state.removing then
		state.removing:Disconnect()
		state.removing = nil
	end
end

function FlyServer.SetSender(callback)
	sender = callback
end

function FlyServer.GetSpeed(player)
	return speeds[player.UserId] or FlyConfig.Speed
end

function FlyServer.SetSpeed(player, speed)
	speed = math.clamp(tonumber(speed) or FlyConfig.Speed, FlyConfig.MinSpeed, FlyConfig.MaxSpeed)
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
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil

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
	}

	root.Anchored = true
	root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)

	if humanoid then
		humanoid.AutoRotate = false

		state.died = humanoid.Died:Connect(function()
			FlyServer.Stop(player, true)
		end)
	end

	state.removing = player.CharacterRemoving:Connect(function(removed)
		if state.character == removed then
			FlyServer.Stop(player, true)
		end
	end)

	states[player] = state
	return true
end

function FlyServer.Stop(player, notify)
	local state = states[player]

	if not state then
		return false, "player is not flying"
	end

	states[player] = nil
	clearConnections(state)

	if state.tween then
		state.tween:Cancel()
		state.tween = nil
	end

	local root = state.root

	if root and root.Parent then
		root.CFrame = CFrame.new(state.position) * FlyConfig.Rotation(state.yaw, state.pitch)
		root.Anchored = state.anchored
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	end

	local humanoid = state.humanoid

	if humanoid and humanoid.Parent and state.autoRotate ~= nil then
		humanoid.AutoRotate = state.autoRotate
	end

	if notify and sender then
		sender(player, {
			kind = "fly",
			active = false,
		})
	end

	return true
end

local function cleanInput(state, payload)
	local position = payload.position
	local yaw = payload.yaw
	local pitch = payload.pitch

	if typeof(position) ~= "Vector3" then
		return nil
	end

	local x, y, z = position.X, position.Y, position.Z

	if not (isFiniteNumber(x) and isFiniteNumber(y) and isFiniteNumber(z)) then
		return nil
	end

	if not (isFiniteNumber(yaw) and isFiniteNumber(pitch)) then
		return nil
	end

	local current = state.position
	local delta = position - current
	local distance = delta.Magnitude
	local maxStep = (state.speed or FlyConfig.Speed) * 0.2

	if distance > maxStep then
		position = current + delta.Unit * maxStep
	end

	position = Structures.ClampPosition(state.player, position)

	return position, yaw, math.clamp(pitch, -FlyConfig.MaxPitch, FlyConfig.MaxPitch)
end

local function handleInput(state, payload)
	local position, yaw, pitch = cleanInput(state, payload)

	if not position then
		return
	end

	state.position = position
	state.yaw = yaw
	state.pitch = pitch

	local rotation = FlyConfig.Rotation(state.yaw, state.pitch)
	local target = CFrame.new(state.position) * rotation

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
	if type(payload) ~= "table" or payload.action ~= "input" then
		return
	end

	if not allowInput(player) then
		return
	end

	local state = states[player]

	if not state then
		return
	end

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
