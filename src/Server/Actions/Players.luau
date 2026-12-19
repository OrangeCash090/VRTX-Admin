--[[
	Server/Actions/Players.luau
	Author: @orangecash

	This file manages player character actions, per-player session state, and
	player identifier resolution. It owns the freeze, visibility and return-point
	state, respawn handling, and the hacky RespawnTime implementation.

	PlayerActions.Character(Player player): Instance? - Returns the player's
	current character Model or nil.

	PlayerActions.Humanoid(Player player): Humanoid? - Returns the player's
	current Humanoid or nil.

	PlayerActions.Root(Player player): BasePart? - Returns the player's
	HumanoidRootPart or nil.

	PlayerActions.Kick(Player player, string? reason): bool - Kicks the player
	with an optional reason.

	PlayerActions.Kill(Player player): (bool, string?) - Sets the player's
	health to zero.

	PlayerActions.Heal(Player player): (bool, string?) - Restores the player's
	health to their maximum.

	PlayerActions.Damage(Player player, number? amount): (bool, string?) -
	Applies damage to the player's humanoid.

	PlayerActions.SetHealth(
		Player player, number? health
	): (bool, string?) - Sets both MaxHealth and Health to the given
	non-negative value.

	PlayerActions.SetWalkSpeed(
		Player player, number speed
	): (bool, string?) - Sets the player's Humanoid WalkSpeed.

	PlayerActions.SetJumpPower(
		Player player, number? power
	): (bool, string?) - Sets the player's Humanoid JumpPower.

	PlayerActions.Jump(Player player): (bool, string?) - Makes the player's
	humanoid jump. This doesn't work for some reason as of v0.11.1.

	PlayerActions.RespawnMany(table players): void - Queues a batch respawn
	using the shared RespawnTime workaround and blocks until the batch finishes.

	PlayerActions.God(Player player): (bool, string?) - Makes the player somewhat
	unkillable.

	PlayerActions.UnGod(Player player): (bool, string?) - Restores the player's
	MaxHealth and Health to 100.

	PlayerActions.Freeze(Player player): (bool, string?) - Anchors every
	BasePart in the player's character.

	PlayerActions.Thaw(Player player): (bool, string?) - Restores the anchored
	states saved by Freeze.

	PlayerActions.SetTransparency(
		Player player, number? value
	): (bool, string?) - Sets transparency on the character's parts and decals.

	PlayerActions.Invisible(Player player): (bool, string?) - Hides the
	character's parts and decals, removes name and health display, and remembers
	the original transparencies.

	PlayerActions.Visible(Player player): (bool, string?) - Restores the
	transparencies and display settings saved by Invisible.

	PlayerActions.SetColor(
		Player player, Color3 color
	): (bool, string?) - Recolors the character's BodyColors and BaseParts.

	PlayerActions.SetMaterial(
		Player player, Enum.Material material
	): (bool, string?) - Sets the material of every BasePart in the character
	and clears MeshPart MeshIds.

	PlayerActions.RemoveClothing(
		Player player, string className
	): (bool, string?) - Destroys direct children of the character matching the
	given class, such as Shirt or Pants.

	PlayerActions.ResetStats(Player player): (bool, string?) - Resets IntValue
	and NumberValue entries in the player's leaderstats to zero.

	PlayerActions.RemoveAccessories(Player player): (bool, string?) - Destroys
	every Accessory child of the player's character.

	PlayerActions.ForceField(
		Player player, bool? visible
	): (bool, string?) - Adds a ForceField to the character, visible unless
	visible is false.

	PlayerActions.RemoveForceFields(Player player): (bool, string?) - Destroys
	every ForceField child of the character.

	PlayerActions.Explode(
		Player player, number? radius
	): (bool, string?) - Creates an Explosion at the player's root position with
	a radius clamped between 1 and 100.

	PlayerActions.Fling(Player player): (bool, string?) - Applies a short-lived
	random VectorForce to the player's root part.

	PlayerActions.GetCFrame(Player player): CFrame? - Returns the CFrame of the
	player's root part or nil.

	PlayerActions.MoveTo(
		Player player, CFrame cframe
	): (bool, string?) - Teleports the player's root part to the given CFrame.

	PlayerActions.MoveToFacing(
		Player player, CFrame cframe, Vector3 lookAt
	): (bool, string?) - Teleports the player to the given position and faces
	them toward lookAt.

	PlayerActions.SetReturnPoint(Player player): (bool, string?) - Saves the
	player's current root CFrame as their return point for this session.

	PlayerActions.Return(Player player): (bool, string?) - Teleports the player
	back to their saved return point and clears it.

	PlayerActions.ParseUserId(string? text): int? - Parses a %<UserId> target
	string into a number or nil.

	PlayerActions.FindOnlinePlayers(string? query): table - Finds online players
	by exact or prefix match on username or display name, preferring exact
	matches.

	PlayerActions.ResolveUserId(
		string query, Player? executor, function? notify
	): (int?, string?) - Resolves "me", %<UserId>, an online player or an offline
	username to a UserId, notifying when multiple online players match.
]]--

local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local Root = game:GetService("ReplicatedStorage"):WaitForChild("VRTXAdmin")
local RBXUtility = require(Root:WaitForChild("Library"):WaitForChild("RBXUtility"))
local Messages = require(script.Parent:WaitForChild("Messages"))

local PlayerActions = {}

local sessions = setmetatable({}, { __mode = "k" })
local characterTrackers = {}
local respawnHooks = setmetatable({}, { __mode = "k" })
local respawnTokens = setmetatable({}, { __mode = "k" })
local respawnQueue = {}
local respawnWorkerActive = false

local function nextRespawnToken(player)
	local token = (respawnTokens[player] or 0) + 1
	respawnTokens[player] = token
	return token
end

local function clearRespawnHook(player)
	nextRespawnToken(player)

	local record = respawnHooks[player]
	respawnHooks[player] = nil

	if record and record.connection then
		record.connection:Disconnect()
		record.connection = nil
	end
end

local function installRespawnHook(player, originalCFrame)
	clearRespawnHook(player)

	local token = nextRespawnToken(player)
	local record = {}

	record.connection = player.CharacterAdded:Connect(function(newCharacter)
		if respawnHooks[player] ~= record then
			return
		end

		respawnHooks[player] = nil

		if record.connection then
			record.connection:Disconnect()
			record.connection = nil
		end

		if respawnTokens[player] ~= token or not originalCFrame then
			return
		end

		local newRoot = newCharacter:WaitForChild("HumanoidRootPart", 5)

		if newRoot and respawnTokens[player] == token then
			newRoot.CFrame = originalCFrame
		end
	end)

	respawnHooks[player] = record

	task.spawn(function()
		task.wait(5)

		if respawnHooks[player] == record then
			respawnHooks[player] = nil

			if record.connection then
				record.connection:Disconnect()
				record.connection = nil
			end

			if respawnTokens[player] == token then
				nextRespawnToken(player)
			end
		end
	end)
end

local function runRespawnWindow(players)
	local entries = {}

	for _, player in ipairs(players) do
		local humanoid = PlayerActions.Humanoid(player)
		local root = PlayerActions.Root(player)

		if humanoid then
			table.insert(entries, {
				player = player,
				humanoid = humanoid,
				originalCFrame = root and root.CFrame,
				ok = false,
			})
		end
	end

	if #entries == 0 then
		return
	end

	for _, entry in ipairs(entries) do
		installRespawnHook(entry.player, entry.originalCFrame)
	end

	-- thanks kindtracker
	local oldRespawnTime = Players.RespawnTime
	Players.RespawnTime = 0

	task.wait(0.1)

	for _, entry in ipairs(entries) do
		entry.ok = pcall(function()
			local humanoid = entry.humanoid
			local character = humanoid.Parent

			if character then
				for _, descendant in ipairs(character:GetDescendants()) do
					if descendant:IsA("ForceField") then
						descendant:Destroy()
					end
				end
			end

			humanoid.Health = 0
		end)
	end

	task.wait(0.1)

	Players.RespawnTime = oldRespawnTime

	for _, entry in ipairs(entries) do
		if not entry.ok then
			clearRespawnHook(entry.player)
		end
	end
end

local function processRespawnQueue()
	while true do
		local request = table.remove(respawnQueue, 1)

		if not request then
			respawnWorkerActive = false
			return
		end

		runRespawnWindow(request.players)
		request.done = true
	end
end

local function enqueueRespawn(players)
	local request = {
		players = players,
		done = false,
	}

	table.insert(respawnQueue, request)

	if not respawnWorkerActive then
		respawnWorkerActive = true
		task.spawn(processRespawnQueue)
	end

	while not request.done do
		task.wait()
	end
end

local function session(player)
	local state = sessions[player]

	if not state then
		state = {}
		sessions[player] = state
	end

	return state
end

local function withHumanoid(player)
	local humanoid = PlayerActions.Humanoid(player)

	if not humanoid then return nil, "player has no character" end
	return humanoid
end

local function withCharacter(player)
	local character = PlayerActions.Character(player)

	if not character then return nil, "player has no character" end
	return character
end

function PlayerActions.Character(player)
	return player.Character
end

function PlayerActions.Humanoid(player)
	local character = PlayerActions.Character(player)
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

function PlayerActions.Root(player)
	local character = PlayerActions.Character(player)
	return if character then character:FindFirstChild("HumanoidRootPart") else nil
end

function PlayerActions.Kick(player, reason)
	player:Kick(reason)
	return true
end

function PlayerActions.Kill(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.Health = 0
	return true
end

function PlayerActions.Heal(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.Health = humanoid.MaxHealth
	return true
end

function PlayerActions.Damage(player, amount)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid:TakeDamage(math.max(0, amount or 0))
	return true
end

function PlayerActions.SetHealth(player, health)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	local value = math.max(0, health or 0)
	humanoid.MaxHealth = value
	humanoid.Health = value
	return true
end

function PlayerActions.SetWalkSpeed(player, speed)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.WalkSpeed = speed
	return true
end

function PlayerActions.SetJumpPower(player, power)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.JumpPower = math.max(0, power or 0)
	return true
end

function PlayerActions.Jump(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.Jump = true
	return true
end

function PlayerActions.RespawnMany(players)
	enqueueRespawn(players)
end

function PlayerActions.God(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.MaxHealth = 1e9
	humanoid.Health = humanoid.MaxHealth
	return true
end

function PlayerActions.UnGod(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.MaxHealth = 100
	humanoid.Health = 100
	return true
end

function PlayerActions.Freeze(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local saved = {}

	for _, part in ipairs(character:GetChildren()) do
		if part:IsA("BasePart") then
			table.insert(saved, { part = part, anchored = part.Anchored })
			part.Anchored = true
		end
	end

	session(player).frozen = saved
	return true
end

function PlayerActions.Thaw(player)
	local state = session(player)
	local saved = state.frozen
	state.frozen = nil

	if not saved then return false, "player is not frozen" end

	for _, entry in ipairs(saved) do
		if entry.part.Parent then
			entry.part.Anchored = entry.anchored
		end
	end

	return true
end

function PlayerActions.SetTransparency(player, value)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local transparency = math.clamp(value or 0, 0, 1)

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
			descendant.Transparency = transparency
		elseif descendant:IsA("Decal") then
			descendant.Transparency = transparency
		end
	end

	return true
end

function PlayerActions.Invisible(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local state = session(player)
	local saved = state.hidden or {}
	state.hidden = saved

	local humanoid = PlayerActions.Humanoid(player)

	if humanoid and state.hiddenDisplay == nil then
		state.hiddenDisplay = humanoid.DisplayDistanceType
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			if saved[descendant] == nil then
				saved[descendant] = descendant.Transparency
			end

			descendant.Transparency = 1
		end
	end

	return true
end

function PlayerActions.Visible(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local state = session(player)
	local saved = state.hidden
	state.hidden = nil

	local humanoid = PlayerActions.Humanoid(player)
	local display = state.hiddenDisplay
	state.hiddenDisplay = nil

	if humanoid and display ~= nil then
		humanoid.DisplayDistanceType = display
	end

	if saved then
		for instance, transparency in pairs(saved) do
			if instance.Parent then
				instance.Transparency = transparency
			end
		end
	else
		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
				descendant.Transparency = 0
			elseif descendant:IsA("Decal") then
				descendant.Transparency = 0
			end
		end
	end

	return true
end

function PlayerActions.SetColor(player, color)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if not bodyColors then return false, "player has no body colors" end

	local parts = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}

	for _, part in ipairs(parts) do
		bodyColors[part .. "Color3"] = color
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Color = color
		end
	end

	return true
end

function PlayerActions.SetMaterial(player, material)
	local character, err = withCharacter(player)
	if not character then return false, err end

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Material = material
		end

		if descendant:IsA("MeshPart") then
			descendant.MeshId = ""
		end
	end

	return true
end

function PlayerActions.RemoveClothing(player, className)
	local character, err = withCharacter(player)
	if not character then return false, err end

	for _, child in ipairs(character:GetChildren()) do
		if child:IsA(className) then
			child:Destroy()
		end
	end

	return true
end

function PlayerActions.ResetStats(player)
	local stats = player and player:FindFirstChild("leaderstats")
	if not stats then return false, "player has no leaderstats" end

	for _, child in ipairs(stats:GetChildren()) do
		if child:IsA("IntValue") or child:IsA("NumberValue") then
			child.Value = 0
		end
	end

	return true
end

function PlayerActions.RemoveAccessories(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") then
			child:Destroy()
		end
	end

	return true
end

function PlayerActions.ForceField(player, visible)
	local character, err = withCharacter(player)
	if not character then return false, err end

	RBXUtility.Create("ForceField")({
		Name = "VRTX_ForceField",
		Visible = visible ~= false,
		Parent = character,
	})

	return true
end

function PlayerActions.RemoveForceFields(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("ForceField") then
			child:Destroy()
		end
	end

	return true
end

function PlayerActions.Explode(player, radius)
	local root = PlayerActions.Root(player)
	if not root then return false, "player has no character" end

	RBXUtility.Create("Explosion")({
		Position = root.Position,
		BlastRadius = math.clamp(radius or 10, 1, 100),
		Parent = workspace,
	})

	return true
end

function PlayerActions.Fling(player)
	local root = PlayerActions.Root(player)
	if not root then return false, "player has no character" end

	root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)

	local attachment = RBXUtility.Create("Attachment")({
		Name = "VRTX_FlingAttachment",
		Parent = root,
	})

	local x = math.random(5555, 9999) * (if math.random(0, 1) == 0 then -1 else 1)
	local z = math.random(5555, 9999) * (if math.random(0, 1) == 0 then -1 else 1)

	local force = RBXUtility.Create("VectorForce")({
		Name = "VRTX_Fling",
		Attachment0 = attachment,
		Force = Vector3.new(x * 4, 9999 * 5, z * 4),
		Parent = root,
	})

	Debris:AddItem(force, 0.1)
	Debris:AddItem(attachment, 0.1)

	return true
end

function PlayerActions.GetCFrame(player)
	local root = PlayerActions.Root(player)
	return if root then root.CFrame else nil
end

function PlayerActions.MoveTo(player, cframe)
	local root = PlayerActions.Root(player)
	if not root then return false, "player has no character" end

	root.CFrame = cframe
	return true
end

function PlayerActions.MoveToFacing(player, cframe, lookAt)
	return PlayerActions.MoveTo(player, CFrame.new(cframe.Position, lookAt))
end

function PlayerActions.SetReturnPoint(player)
	local cframe = PlayerActions.GetCFrame(player)
	if not cframe then return false, "player has no character" end

	session(player).returnPoint = cframe
	return true
end

function PlayerActions.Return(player)
	local state = session(player)
	local cframe = state.returnPoint

	if not cframe then return false, "no return point saved" end

	local ok, err = PlayerActions.MoveTo(player, cframe)

	if ok then state.returnPoint = nil end
	return ok, err
end

function PlayerActions.ParseUserId(text)
	local match = string.match(tostring(text or ""), "^%%(%d+)$")
	return if match then tonumber(match) else nil
end

function PlayerActions.FindOnlinePlayers(query)
	local lower = tostring(query or ""):lower()

	if lower == "" then
		return {}
	end

	local exact = {}
	local prefix = {}
	local length = #lower

	for _, player in ipairs(Players:GetPlayers()) do
		local name = player.Name:lower()
		local display = player.DisplayName:lower()

		if name == lower or display == lower then
			table.insert(exact, player)
		elseif string.sub(name, 1, length) == lower or string.sub(display, 1, length) == lower then
			table.insert(prefix, player)
		end
	end

	if #exact > 0 then
		return exact
	end

	return prefix
end

function PlayerActions.ResolveUserId(query, executor, notify)
	local text = tostring(query)
	local lower = text:lower()

	if lower == "me" and executor then
		return executor.UserId
	end

	local id = PlayerActions.ParseUserId(text)
	if id then return id end

	local matches = PlayerActions.FindOnlinePlayers(text)

	if #matches > 0 then
		local chosen = matches[1]
		Messages.WarnMultipleMatches(notify, text, matches, chosen)
		return chosen.UserId
	end

	local ok, resolved = pcall(function()
		return Players:GetUserIdFromNameAsync(text)
	end)

	if ok and resolved then
		return resolved
	end

	return nil, "could not resolve user '" .. text .. "'"
end

local function trackCharacter(player)
	if characterTrackers[player] then
		return
	end

	characterTrackers[player] = player.CharacterAdded:Connect(function()
		sessions[player] = nil
	end)
end

for _, player in ipairs(Players:GetPlayers()) do
	trackCharacter(player)
end

Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
	clearRespawnHook(player)
	respawnTokens[player] = nil

	local tracker = characterTrackers[player]
	characterTrackers[player] = nil

	if tracker then
		tracker:Disconnect()
	end
end)

Players.PlayerAdded:Connect(trackCharacter)

return PlayerActions
