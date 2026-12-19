--[[
	Server/Actions/Structures.luau
	Author: @orangecash

	This file manages models attached to players such as jails. 
	It handles replacement, optional KeepInside confinement,
	rebuilding on respawn, and cleanup when the player leaves.

	Structures.Attach(
		Player player, string key, function build, table? options
	): (bool, string?) - Builds and attaches a structure under the given key for
	a player, replacing any existing structure with the same key. options
	supports KeepInside, Margin and RebuildOnRespawn.

	Structures.ClampPosition(
		Player player, Vector3 position
	): Vector3 - Clamps a position inside every active KeepInside structure
	attached to the player.

	Structures.SnapToBounds(Player player): bool - Immediately pulls the
	player's root part back inside any active KeepInside structure.

	Structures.Detach(
		Player player, string key
	): (bool, string?) - Detaches and destroys the structure stored under key
	for a player.
]]--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Structures = {}

local attached = {}
local trackers = {}

local function destroyInstance(record)
	local instance = record.instance

	if instance then
		instance:Destroy()
	end

	record.instance = nil
	record.bounds = nil
end

local function boundsOf(instance, margin)
	local cframe, size = instance:GetBoundingBox()

	return {
		center = cframe.Position,
		size = size,
		margin = margin,
	}
end

local function buildInstance(record, character)
	if not record.active then
		return false, "structure is detached"
	end

	local context = {
		player = record.player,
		character = character,
		root = if character then character:FindFirstChild("HumanoidRootPart") else nil,
	}

	local instance = record.build(context)
	local current = record.player.Character

	if not record.active
		or record.player.Parent ~= Players
		or (current ~= nil and current ~= character)
	then
		if typeof(instance) == "Instance" then
			instance:Destroy()
		end

		return false, "structure is detached"
	end

	if typeof(instance) ~= "Instance" then
		return false, "structure builder must return an Instance"
	end

	if instance.Parent == nil then
		instance.Parent = workspace
	end

	local bounds = nil

	if record.options.KeepInside then
		if not instance:IsA("Model") then
			instance:Destroy()
			return false, "KeepInside requires a Model"
		end

		bounds = boundsOf(instance, record.options.Margin or 1)
	end

	if not record.active then
		instance:Destroy()
		return false, "structure is detached"
	end

	destroyInstance(record)

	record.instance = instance
	record.bounds = bounds

	return true
end

function Structures.Attach(player, key, build, options)
	local character = player.Character
	if not character then return false, "player has no character" end

	local record = {
		player = player,
		build = build,
		options = options or {},
		active = true,
	}

	local ok, err = buildInstance(record, character)
	if not ok then return false, err end

	local byKey = attached[player]

	if not byKey then
		byKey = {}
		attached[player] = byKey
	end

	local previous = byKey[key]

	if previous then
		previous.active = false
		destroyInstance(previous)
	end

	byKey[key] = record
	return true
end

local function clampToBounds(bounds, position)
	local halfX = math.max(0, bounds.size.X / 2 - bounds.margin)
	local halfY = math.max(0, bounds.size.Y / 2 - bounds.margin)
	local halfZ = math.max(0, bounds.size.Z / 2 - bounds.margin)
	local offset = position - bounds.center

	return bounds.center + Vector3.new(
		math.clamp(offset.X, -halfX, halfX),
		math.clamp(offset.Y, -halfY, halfY),
		math.clamp(offset.Z, -halfZ, halfZ)
	)
end

local function confine(record)
	local bounds = record.bounds
	local instance = record.instance

	if not bounds or not instance or not instance.Parent then
		return
	end

	local character = record.player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil

	if not root then
		return
	end

	local clamped = clampToBounds(bounds, root.Position)

	if clamped ~= root.Position then
		root.CFrame = CFrame.new(clamped)
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	end
end

function Structures.ClampPosition(player, position)
	local byKey = attached[player]
	if not byKey or typeof(position) ~= "Vector3" then return position end

	for _, record in pairs(byKey) do
		if record.active and record.bounds then
			position = clampToBounds(record.bounds, position)
		end
	end

	return position
end

function Structures.SnapToBounds(player)
	local byKey = attached[player]
	if not byKey then return false end

	for _, record in pairs(byKey) do
		if record.active and record.bounds then
			confine(record)
		end
	end

	return true
end

function Structures.Detach(player, key)
	local byKey = attached[player]
	local record = byKey and byKey[key]

	if not record then
		return false, "no structure named '" .. tostring(key) .. "'"
	end

	record.active = false
	byKey[key] = nil

	if next(byKey) == nil then
		attached[player] = nil
	end

	destroyInstance(record)
	return true
end

RunService.Heartbeat:Connect(function()
	for _, byKey in pairs(attached) do
		for _, record in pairs(byKey) do
			if record.bounds then
				confine(record)
			end
		end
	end
end)

local function trackCharacter(player)
	if trackers[player] then
		return
	end

	trackers[player] = player.CharacterAdded:Connect(function(character)
		local byKey = attached[player]

		if not byKey then
			return
		end

		for _, record in pairs(byKey) do
			if record.options.RebuildOnRespawn ~= false then
				buildInstance(record, character)
			end
		end
	end)
end

for _, player in ipairs(Players:GetPlayers()) do
	trackCharacter(player)
end

Players.PlayerAdded:Connect(trackCharacter)

Players.PlayerRemoving:Connect(function(player)
	local byKey = attached[player]

	if byKey then
		for _, record in pairs(byKey) do
			record.active = false
			destroyInstance(record)
		end

		attached[player] = nil
	end

	local tracker = trackers[player]
	trackers[player] = nil

	if tracker then
		tracker:Disconnect()
	end
end)

return Structures
