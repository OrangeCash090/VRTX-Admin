--[[
	Server/Services/Player/Effects.luau
	Author: @orangecash

	This file provides functions to attach/remove effects to a player's
	HumanoidRootPart.

	Effects.Fire(Player player, Color3? color): (bool, string?) - Adds a Fire
	effect to the player's root part.

	Effects.UnFire(Player player): (bool, string?) - Removes the Fire effect
	from the player's root part.

	Effects.Smoke(Player player, Color3? color): (bool, string?) - Adds a Smoke
	effect to the player's root part.

	Effects.UnSmoke(Player player): (bool, string?) - Removes the Smoke effect
	from the player's root part.

	Effects.Sparkles(Player player, Color3? color): (bool, string?) - Adds a
	Sparkles effect to the player's root part.

	Effects.UnSparkles(Player player): (bool, string?) - Removes the Sparkles
	effect from the player's root part.

	Effects.Light(Player player, Color3? color): (bool, string?) - Adds a
	PointLight to the player's root part.

	Effects.UnLight(Player player): (bool, string?) - Removes the PointLight
	from the player's root part.

	Effects.Command(table spec): table - Builds a VIP effect command from a
	spec containing Name, Aliases, Description, Method and Color.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Character = require(script.Parent:WaitForChild("Character"))

local Effects = {}

local FIRE = "VRTX_Fire"
local SMOKE = "VRTX_Smoke"
local SPARKLES = "VRTX_Sparkles"
local LIGHT = "VRTX_Light"

local function removeNamed(parent, name)
	for _, child in ipairs(parent:GetChildren()) do
		if child.Name == name then
			child:Destroy()
		end
	end
end

function Effects.Fire(player, color)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	local main = color or Color3.fromRGB(255, 120, 40)
	removeNamed(part, FIRE)

	local fire = Instance.new("Fire")
	fire.Name = FIRE
	fire.Color = main
	fire.SecondaryColor = main:Lerp(Color3.fromRGB(120, 20, 0), 0.5)
	fire.Parent = part

	return true
end

function Effects.UnFire(player)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	removeNamed(part, FIRE)
	return true
end

function Effects.Smoke(player, color)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	removeNamed(part, SMOKE)

	local smoke = Instance.new("Smoke")
	smoke.Name = SMOKE
	smoke.Color = color or Color3.fromRGB(200, 200, 200)
	smoke.Parent = part

	return true
end

function Effects.UnSmoke(player)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	removeNamed(part, SMOKE)
	return true
end

function Effects.Sparkles(player, color)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	local main = color or Color3.fromRGB(255, 235, 120)
	removeNamed(part, SPARKLES)

	local sparkles = Instance.new("Sparkles")
	sparkles.Name = SPARKLES
	sparkles.SparkleColor = main
	sparkles.Parent = part

	return true
end

function Effects.UnSparkles(player)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	removeNamed(part, SPARKLES)
	return true
end

function Effects.Light(player, color)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	removeNamed(part, LIGHT)

	local light = Instance.new("PointLight")
	light.Name = LIGHT
	light.Color = color or Color3.fromRGB(255, 255, 255)
	light.Range = 15
	light.Brightness = 5
	light.Parent = part

	return true
end

function Effects.UnLight(player)
	local part = Character.Root(player)
	if not part then return false, "player has no character" end

	removeNamed(part, LIGHT)
	return true
end

function Effects.Command(spec)
	local commandParams = {
		{ Name = "targets", Type = "players" },
	}

	if spec.Color then
		table.insert(commandParams, { Name = "color", Type = "color", Optional = true })
	end

	return {
		Name = spec.Name,
		Aliases = spec.Aliases or {},
		Category = CategoryTypes.Fun,
		Description = spec.Description,
		Level = RankTypes.VIP,
		Params = commandParams,
		Run = function(context, params)
			local effects = context.services.Effects
			local method = effects[spec.Method]

			for _, player in ipairs(params.targets) do
				method(player, params.color)
			end

			return true
		end,
	}
end

return Effects
