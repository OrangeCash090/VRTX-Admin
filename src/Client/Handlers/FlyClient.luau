--[[
	Client/Handlers/FlyClient.luau
	Author: @orangecash

	This file is a Handler for the Fly command on the
	client, and it handles all of the controls and
	simulation that gets sent to the server to replicate.

	FlyClient.Start(): bool - Starts the handler and
	sets up all of the connections for movement, etc.

	FlyClient.Stop(): bool - Stops the handler and
	removes all of the connections for movement,
	resets everything.

	FlyClient.Handle(table payload): void - Handles
	payload sent and adjusts behavior accordingly.
]]--

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = game:GetService("UserGameSettings")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local FlyConfig = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Misc"):WaitForChild("FlyConfig"))
local Network = require(script.Parent.Parent:WaitForChild("Core"):WaitForChild("Network"))

local LOOK_SENS_X = 0.002 * math.pi
local LOOK_SENS_Y = 0.0015 * math.pi

local MIN_ZOOM = 1
local MAX_ZOOM = 128

local SEND_INTERVAL = 1 / 30

local FlyClient = {}
FlyClient.Kinds = { "fly" }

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
		(control.up + control.down) * FlyConfig.VerticalScale
end

local function clampToJail(userId, position)
	local jail = workspace:FindFirstChild("VRTX_Jail_" .. tostring(userId))

	if not jail or not jail:IsA("Model") then
		return position
	end

	local cframe, size = jail:GetBoundingBox()
	local center = cframe.Position
	local offset = position - center
	local halfX = math.max(0, size.X / 2 - 1)
	local halfY = math.max(0, size.Y / 2 - 1)
	local halfZ = math.max(0, size.Z / 2 - 1)

	return center + Vector3.new(
		math.clamp(offset.X, -halfX, halfX),
		math.clamp(offset.Y, -halfY, halfY),
		math.clamp(offset.Z, -halfZ, halfZ)
	)
end

local function sendInput(current)
	local position = current.position

	current.lastSent = {
		position = position,
		yaw = current.yaw,
		pitch = current.pitch,
	}

	current.lastSend = os.clock()

	Network.Fire("fly", {
		action = "input",
		position = position,
		yaw = current.yaw,
		pitch = current.pitch,
	})
end

local function clearConnections(current)
	if current.keyDown then
		current.keyDown:Disconnect()
		current.keyDown = nil
	end

	if current.keyUp then
		current.keyUp:Disconnect()
		current.keyUp = nil
	end

	if current.inputChanged then
		current.inputChanged:Disconnect()
		current.inputChanged = nil
	end

	if current.renderStep then
		current.renderStep:Disconnect()
		current.renderStep = nil
	end
end

function FlyClient.Start()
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
		speed = flySpeed or FlyConfig.Speed,
		looking = false,
		shiftLock = false,
		hiddenParts = {},
		previousCameraType = camera.CameraType,
		previousMouseBehavior = UserInputService.MouseBehavior,
		previousMouseIconEnabled = UserInputService.MouseIconEnabled,
	}

	camera.CameraType = Enum.CameraType.Scriptable
	state = current
	sendInput(current)

	current.keyDown = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end

		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			current.looking = true
			return
		end

		local control = current.control
		local key = input.KeyCode
		local changed = true

		if key == Enum.KeyCode.LeftShift or key == Enum.KeyCode.RightShift then
			current.shiftLock = not current.shiftLock
			changed = false
		elseif key == Enum.KeyCode.W then
			control.forward = FlyConfig.Control
		elseif key == Enum.KeyCode.S then
			control.backward = -FlyConfig.Control
		elseif key == Enum.KeyCode.A then
			control.left = -FlyConfig.Control
		elseif key == Enum.KeyCode.D then
			control.right = FlyConfig.Control
		elseif key == Enum.KeyCode.E then
			control.up = FlyConfig.Control * 2
		elseif key == Enum.KeyCode.Q then
			control.down = -FlyConfig.Control * 2
		else
			changed = false
		end

		if changed then
			sendInput(current)
		end
	end)

	current.keyUp = UserInputService.InputEnded:Connect(function(input, processed)
		if processed then return end

		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			current.looking = false
			return
		end

		local control = current.control
		local key = input.KeyCode
		local changed = true

		if key == Enum.KeyCode.W then
			control.forward = 0
		elseif key == Enum.KeyCode.S then
			control.backward = 0
		elseif key == Enum.KeyCode.A then
			control.left = 0
		elseif key == Enum.KeyCode.D then
			control.right = 0
		elseif key == Enum.KeyCode.E then
			control.up = 0
		elseif key == Enum.KeyCode.Q then
			control.down = 0
		else
			changed = false
		end

		if changed then
			sendInput(current)
		end
	end)

	current.inputChanged = UserInputService.InputChanged:Connect(function(input)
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
	end)

	current.renderStep = RunService.RenderStepped:Connect(function(dt)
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
			current.pitch = math.clamp(
				current.pitch + delta.Y * LOOK_SENS_Y * sensitivity,
				-FlyConfig.MaxPitch,
				FlyConfig.MaxPitch
			)
		end

		current.zoom += (current.zoomTarget - current.zoom) * (1 - math.exp(-30 * dt))

		local rotation = FlyConfig.Rotation(current.yaw, current.pitch)
		local forward, strafe, vertical = computeMove(current)
		local direction = FlyConfig.Direction(rotation, forward, strafe, vertical)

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
	end)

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
		flySpeed = math.clamp(payload.speed, FlyConfig.MinSpeed, FlyConfig.MaxSpeed)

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

return FlyClient
