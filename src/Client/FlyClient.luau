--[[
	Client/FlyClient.luau
	Author: @orangecash

	This file is a Handler for the Fly command on the
	client, and it handles all of the controls and
	simulation that gets sent to the server to replicate.

	FlyClient.Start(): bool - Starts the handler and
	sets up all of the connections for movement, etc.

	FlyClient.Stop(): bool - Stops the handler and
	removes all of the connections for movement,
	resetting everything.

	FlyClient.Handle(table payload): void - Handles
	payload sent and adjusts behavior accordingly.
]]--

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = game:GetService("UserGameSettings")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = VRTXAdmin:WaitForChild("Shared")
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local Fly = require(Shared:WaitForChild("Core"):WaitForChild("Fly"))
local Jail = require(Shared:WaitForChild("Core"):WaitForChild("Jail"))
local Bounds = require(Shared:WaitForChild("Core"):WaitForChild("Bounds"))
local Network = require(script.Parent:WaitForChild("Core"):WaitForChild("Network"))

local CONTROL = 1
local VERTICAL_SCALE = 0.2

local LOOK_SENS_X = 0.002 * math.pi
local LOOK_SENS_Y = 0.0015 * math.pi

local MIN_ZOOM = 1
local MAX_ZOOM = 128

local SEND_INTERVAL = 1 / 30

local CONTROL_KEYS = {
	[Enum.KeyCode.W] = { field = "forward", value = CONTROL },
	[Enum.KeyCode.S] = { field = "backward", value = -CONTROL },
	[Enum.KeyCode.A] = { field = "left", value = -CONTROL },
	[Enum.KeyCode.D] = { field = "right", value = CONTROL },
	[Enum.KeyCode.E] = { field = "up", value = CONTROL * 2 },
	[Enum.KeyCode.Q] = { field = "down", value = -CONTROL * 2 },
}

local function computeDirection(rotation, forward, strafe, vertical)
	return rotation.LookVector * forward
		+ rotation.RightVector * strafe
		+ rotation.UpVector * vertical
end

local FlyClient = {}

local state = nil
local flySpeed = nil

local function restoreHiddenParts(current)
	for part, saved in pairs(current.hiddenParts) do
		part.Transparency = saved.transparency
	end

	current.hiddenParts = {}
end

local function updateHiddenParts(current, hidden)
	local character = current.root.Parent

	if hidden and character then
		for _, descendant in ipairs(character:GetDescendants()) do
			local isPart = descendant:IsA("BasePart")
			local isOverlay = not isPart and (descendant:IsA("Decal") or descendant:IsA("Texture"))

			if isPart or isOverlay then
				if current.hiddenParts[descendant] == nil then
					current.hiddenParts[descendant] = {
						transparency = descendant.Transparency,
					}
				end

				descendant.Transparency = 1
			end
		end
	elseif not hidden and next(current.hiddenParts) ~= nil then
		restoreHiddenParts(current)
	end
end

local function computeMove(current)
	local control = current.control

	return control.forward + control.backward,
		control.left + control.right,
		(control.up + control.down) * VERTICAL_SCALE
end

local function clampToJail(userId, position)
	local jail = workspace:FindFirstChild(Jail.ModelName(userId))

	if not jail or not jail:IsA("Model") then
		return position
	end

	return Bounds.Clamp(position, Bounds.FromModel(jail, Jail.Margin))
end

local function sendInput(current)
	local position = current.position

	current.lastSent = {
		position = position,
		yaw = current.yaw,
		pitch = current.pitch,
	}

	current.lastSend = os.clock()

	Network.Fire(Protocol.ClientEvents.Fly, {
		action = "input",
		position = position,
		yaw = current.yaw,
		pitch = current.pitch,
	})
end

local function clearConnections(current)
	for _, connection in ipairs(current.connections) do
		connection:Disconnect()
	end

	table.clear(current.connections)
end

function FlyClient.Start()
	if state then
		return true
	end

	FlyClient.Stop()

	local player = Players.LocalPlayer
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:FindFirstChild("HumanoidRootPart")

	if not root then
		return false, "player has no character"
	end

	local camera = workspace.CurrentCamera

	if not camera then
		return false, "no camera"
	end

	local look = camera.CFrame.LookVector
	local focusOffset = Vector3.new(0, 1.5, 0)
	local head = character:FindFirstChild("Head")

	if head and head:IsA("BasePart") then
		focusOffset = head.Position - root.Position
	end

	local focus = root.Position + focusOffset
	local initialDistance = (camera.CFrame.Position - focus).Magnitude
	local zoomTarget = math.clamp(initialDistance, MIN_ZOOM, MAX_ZOOM)

	-- reminds me of PlayerAuthInput
	local current = {
		root = root,
		camera = camera,
		userId = player.UserId,
		position = root.Position,
		focusOffset = focusOffset,
		control = { forward = 0, backward = 0, left = 0, right = 0, up = 0, down = 0 },
		yaw = math.atan2(-look.X, -look.Z),
		pitch = math.asin(math.clamp(-look.Y, -1, 1)),
		zoom = zoomTarget,
		zoomTarget = zoomTarget,
		speed = flySpeed or Fly.DefaultSpeed,
		looking = false,
		shiftLock = false,
		hiddenParts = {},
		connections = {},
		previousCameraType = camera.CameraType,
		previousMouseBehavior = UserInputService.MouseBehavior,
		previousMouseIconEnabled = UserInputService.MouseIconEnabled,
	}

	camera.CameraType = Enum.CameraType.Scriptable
	state = current
	sendInput(current)

	table.insert(current.connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end

		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			current.looking = true
			return
		end

		local key = input.KeyCode
		if key == Enum.KeyCode.LeftShift or key == Enum.KeyCode.RightShift then
			current.shiftLock = not current.shiftLock
			return
		end

		local binding = CONTROL_KEYS[key]
		if not binding then return end

		current.control[binding.field] = binding.value
		sendInput(current)
	end))

	table.insert(current.connections, UserInputService.InputEnded:Connect(function(input, processed)
		if processed then return end

		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			current.looking = false
			return
		end

		local binding = CONTROL_KEYS[input.KeyCode]
		if not binding then return end

		current.control[binding.field] = 0
		sendInput(current)
	end))

	table.insert(current.connections, UserInputService.InputChanged:Connect(function(input)
		if state ~= current then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseWheel then
			current.zoomTarget = math.clamp(
				current.zoomTarget - (current.zoomTarget * 0.156 + 1.7) * input.Position.Z,
				MIN_ZOOM,
				MAX_ZOOM
			)
		end
	end))

	table.insert(current.connections, RunService.RenderStepped:Connect(function(dt)
		if state ~= current or not root.Parent then
			if state == current then
				FlyClient.Stop()
			end

			return
		end

		local firstPerson = current.zoomTarget <= MIN_ZOOM
		local lookActive = firstPerson or current.shiftLock or current.looking
		local desiredBehavior = Enum.MouseBehavior.Default

		if lookActive then
			desiredBehavior = if current.shiftLock and not firstPerson
				then Enum.MouseBehavior.LockCenter
				else Enum.MouseBehavior.LockCurrentPosition
		end

		local behaviorChanged = UserInputService.MouseBehavior ~= desiredBehavior

		if behaviorChanged then
			UserInputService.MouseBehavior = desiredBehavior
		end

		if UserInputService.MouseIconEnabled == lookActive then
			UserInputService.MouseIconEnabled = not lookActive
		end

		if lookActive and not behaviorChanged then
			local sensitivity = UserGameSettings.MouseSensitivity
			local delta = UserInputService:GetMouseDelta()

			current.yaw -= delta.X * LOOK_SENS_X * sensitivity
			current.pitch = Fly.ClampPitch(current.pitch + delta.Y * LOOK_SENS_Y * sensitivity)
		end

		current.zoom += (current.zoomTarget - current.zoom) * (1 - math.exp(-30 * dt))

		local rotation = Fly.Rotation(current.yaw, current.pitch)
		local forward, strafe, vertical = computeMove(current)
		local direction = computeDirection(rotation, forward, strafe, vertical)

		local position = clampToJail(current.userId, current.position + direction * current.speed * dt)
		current.position = position

		root.CFrame = CFrame.new(position) * rotation
		updateHiddenParts(current, firstPerson)

		local sent = current.lastSent
		local now = os.clock()

		if (
			not sent
			or sent.position ~= position
			or sent.yaw ~= current.yaw
			or sent.pitch ~= current.pitch
		) and (not sent or now - current.lastSend >= SEND_INTERVAL) then
			sendInput(current)
		end

		if firstPerson then
			camera.CFrame = CFrame.new(position + Vector3.new(0, current.focusOffset.Y, 0)) * rotation
		else
			local newFocus = position + rotation:VectorToWorldSpace(current.focusOffset)
			
			camera.CFrame = CFrame.new(
				newFocus + rotation:VectorToWorldSpace(Vector3.new(0, 0, current.zoom))
			) * rotation
		end
	end))

	return true
end

function FlyClient.Stop()
	local current = state

	if not current then
		return false, "player is not flying"
	end

	state = nil
	clearConnections(current)
	restoreHiddenParts(current)

	current.camera.CameraType = current.previousCameraType
	UserInputService.MouseBehavior = current.previousMouseBehavior
	UserInputService.MouseIconEnabled = current.previousMouseIconEnabled

	return true
end

function FlyClient.Handle(payload)
	if type(payload) ~= "table" then
		return
	end

	if type(payload.speed) == "number" then
		flySpeed = Fly.ClampSpeed(payload.speed)

		if state then
			state.speed = flySpeed
		end
	end

	if payload.active == true then
		FlyClient.Start()
	elseif payload.active == false then
		FlyClient.Stop()
	end
end

Network.On(Protocol.Events.Fly, FlyClient.Handle)

return FlyClient
