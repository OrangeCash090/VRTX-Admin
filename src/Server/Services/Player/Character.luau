--[[
	Server/Services/Player/Character.luau
	Author: @orangecash

	This file provides helpful methods for getting information about
	and for manipulating people's characters.

	Character.Get(Player player): Instance? - Returns the player's current
	character Model or nil.

	Character.Humanoid(Player player): Humanoid? - Returns the player's
	current Humanoid or nil.

	Character.Root(Player player): BasePart? - Returns the player's
	HumanoidRootPart or nil.

	Character.Kill(Player player): (bool, string?) - Sets the player's
	health to zero.

	Character.Heal(Player player): (bool, string?) - Restores the player's
	health to their maximum.

	Character.Damage(Player player, number? amount): (bool, string?) -
	Applies damage to the player's humanoid.

	Character.SetHealth(
		Player player, number? health
	): (bool, string?) - Sets both MaxHealth and Health to the given
	non-negative value.

	Character.SetWalkSpeed(
		Player player, number speed
	): (bool, string?) - Sets the player's Humanoid WalkSpeed.

	Character.SetJumpPower(
		Player player, number? power
	): (bool, string?) - Sets the player's Humanoid JumpPower.

	Character.Jump(Player player): (bool, string?) - Makes the player's
	humanoid jump. This doesn't work for some reason as of v0.11.1.

	Character.God(Player player): (bool, string?) - Makes the player somewhat
	unkillable.

	Character.UnGod(Player player): (bool, string?) - Restores the player's
	MaxHealth and Health to 100.

	Character.Freeze(Player player): (bool, string?) - Anchors every
	BasePart in the player's character.

	Character.Thaw(Player player): (bool, string?) - Restores the anchored
	states saved by Freeze.

	Character.SetTransparency(
		Player player, number? value
	): (bool, string?) - Sets transparency on the character's parts and decals.

	Character.Invisible(Player player): (bool, string?) - Hides the
	character's parts and decals, removes name and health display, and remembers
	the original transparencies.

	Character.Visible(Player player): (bool, string?) - Restores the
	transparencies and display settings saved by Invisible.

	Character.SetMaterial(
		Player player, Enum.Material material
	): (bool, string?) - Sets the material of every BasePart in the character
	and clears MeshPart MeshIds.

	Character.RemoveClothing(
		Player player, string className
	): (bool, string?) - Destroys direct children of the character matching the
	given class, such as Shirt or Pants.

	Character.ResetStats(Player player): (bool, string?) - Resets IntValue
	and NumberValue entries in the player's leaderstats to zero.

	Character.RemoveAccessories(Player player): (bool, string?) - Destroys
	every Accessory child of the player's character.

	Character.ForceField(
		Player player, bool? visible
	): (bool, string?) - Adds a ForceField to the character, visible unless
	visible is false.

	Character.RemoveForceFields(Player player): (bool, string?) - Destroys
	every ForceField child of the character.

	Character.Explode(
		Player player, number? radius
	): (bool, string?) - Creates an Explosion at the player's root position with
	a radius clamped between 1 and 100.

	Character.Fling(Player player): (bool, string?) - Applies a short-lived
	random VectorForce to the player's root part.
]]--

local Debris = game:GetService("Debris")

local VRTXAdmin = game:GetService("ReplicatedStorage"):WaitForChild("VRTXAdmin")
local RBXUtility = require(VRTXAdmin:WaitForChild("Library"):WaitForChild("RBXUtility"))
local Lifecycle = require(script.Parent.Parent:WaitForChild("Lifecycle"))

local Character = {}

local sessions = setmetatable({}, { __mode = "k" })

local function session(player)
	local state = sessions[player]

	if not state then
		state = {}
		sessions[player] = state
	end

	return state
end

local function withHumanoid(player)
	local humanoid = Character.Humanoid(player)

	if not humanoid then return nil, "player has no character" end
	return humanoid
end

local function withCharacter(player)
	local character = Character.Get(player)

	if not character then return nil, "player has no character" end
	return character
end

local function destroyChildrenOfClass(character, className)
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA(className) then
			child:Destroy()
		end
	end
end

local function setCharacterTransparency(character, transparency)
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
			descendant.Transparency = transparency
		elseif descendant:IsA("Decal") then
			descendant.Transparency = transparency
		end
	end
end

function Character.Get(player)
	return player.Character
end

function Character.Humanoid(player)
	local character = Character.Get(player)
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

function Character.Root(player)
	local character = Character.Get(player)
	return if character then character:FindFirstChild("HumanoidRootPart") else nil
end

function Character.Kill(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.Health = 0
	return true
end

function Character.Heal(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.Health = humanoid.MaxHealth
	return true
end

function Character.Damage(player, amount)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid:TakeDamage(math.max(0, amount or 0))
	return true
end

function Character.SetHealth(player, health)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	local value = math.max(0, health or 0)
	humanoid.MaxHealth = value
	humanoid.Health = value
	return true
end

function Character.SetWalkSpeed(player, speed)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.WalkSpeed = speed
	return true
end

function Character.SetJumpPower(player, power)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.JumpPower = math.max(0, power or 0)
	return true
end

function Character.Jump(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.Jump = true
	return true
end

function Character.God(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.MaxHealth = 1e9
	humanoid.Health = humanoid.MaxHealth
	return true
end

function Character.UnGod(player)
	local humanoid, err = withHumanoid(player)
	if not humanoid then return false, err end

	humanoid.MaxHealth = 100
	humanoid.Health = 100
	return true
end

function Character.Freeze(player)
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

function Character.Thaw(player)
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

function Character.SetTransparency(player, value)
	local character, err = withCharacter(player)
	if not character then return false, err end

	setCharacterTransparency(character, math.clamp(value or 0, 0, 1))
	return true
end

function Character.Invisible(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local state = session(player)
	local saved = state.hidden or {}
	state.hidden = saved

	local humanoid = Character.Humanoid(player)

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

function Character.Visible(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	local state = session(player)
	local saved = state.hidden
	state.hidden = nil

	local humanoid = Character.Humanoid(player)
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
		setCharacterTransparency(character, 0)
	end

	return true
end

function Character.SetMaterial(player, material)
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

function Character.RemoveClothing(player, className)
	local character, err = withCharacter(player)
	if not character then return false, err end

	destroyChildrenOfClass(character, className)
	return true
end

function Character.ResetStats(player)
	local stats = player and player:FindFirstChild("leaderstats")
	if not stats then return false, "player has no leaderstats" end

	for _, child in ipairs(stats:GetChildren()) do
		if child:IsA("IntValue") or child:IsA("NumberValue") then
			child.Value = 0
		end
	end

	return true
end

function Character.RemoveAccessories(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	destroyChildrenOfClass(character, "Accessory")
	return true
end

function Character.ForceField(player, visible)
	local character, err = withCharacter(player)
	if not character then return false, err end

	RBXUtility.Create("ForceField")({
		Name = "VRTX_ForceField",
		Visible = visible ~= false,
		Parent = character,
	})

	return true
end

function Character.RemoveForceFields(player)
	local character, err = withCharacter(player)
	if not character then return false, err end

	destroyChildrenOfClass(character, "ForceField")
	return true
end

function Character.Explode(player, radius)
	local root = Character.Root(player)
	if not root then return false, "player has no character" end

	RBXUtility.Create("Explosion")({
		Position = root.Position,
		BlastRadius = math.clamp(radius or 10, 1, 100),
		Parent = workspace,
	})

	return true
end

function Character.Fling(player)
	local root = Character.Root(player)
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

Lifecycle.Track({
	onCharacterAdded = function(player)
		sessions[player] = nil
	end,
	onLeave = function(player)
		sessions[player] = nil
	end,
})

return Character
