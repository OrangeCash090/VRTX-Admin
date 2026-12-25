--[[
	Server/Services/Player/Tools.luau
	Author: @orangecash

	This file provides helpers for finding and moving tools between players'
	backpacks and characters.

	Tools.RemoveAll(Player player): bool - Destroys every Tool in the player's
	Backpack and character.

	Tools.RemoveNamed(
		Player player, string name
	): (bool, string?) - Destroys the first tool matching a name or
	prefix.

	Tools.HandTo(
		Player executor, Player target, string name
	): (bool, string?) - Moves a matching tool from the executor's inventory
	into the target's Backpack.

	Tools.Steal(
		Player from, Player to
	): (bool, string?) - Moves every tool from one player's inventory into
	another player's Backpack.

	Tools.Copy(
		Player from, Player to
	): (bool, string?) - Clones every tool from one player's inventory into
	another player's Backpack.
]]--

local Tools = {}

local function backpack(player)
	return player:FindFirstChildOfClass("Backpack")
end

local function containers(player)
	local out = {}
	local pack = backpack(player)

	if pack then
		table.insert(out, pack)
	end

	local character = player.Character

	if character then
		table.insert(out, character)
	end

	return out
end

local function toolsOf(player)
	local out = {}

	for _, container in ipairs(containers(player)) do
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") then
				table.insert(out, child)
			end
		end
	end

	return out
end

local function findNamed(player, name)
	local wanted = tostring(name):lower()
	local exact = nil
	local prefixed = {}

	for _, tool in ipairs(toolsOf(player)) do
		local lower = tool.Name:lower()

		if lower == wanted then
			exact = tool
			break
		elseif string.sub(lower, 1, #wanted) == wanted then
			table.insert(prefixed, tool)
		end
	end

	if exact then
		return exact
	end

	if #prefixed == 1 then
		return prefixed[1]
	end

	if #prefixed > 1 then
		return nil, "multiple tools match '" .. tostring(name) .. "'"
	end

	return nil
end

function Tools.RemoveAll(player)
	for _, tool in ipairs(toolsOf(player)) do
		tool:Destroy()
	end

	return true
end

function Tools.RemoveNamed(player, name)
	local tool, err = findNamed(player, name)

	if not tool then
		return false, err or ("no tool named '" .. tostring(name) .. "'")
	end

	tool:Destroy()
	return true
end

function Tools.HandTo(executor, target, name)
	local tool, err = findNamed(executor, name)

	if not tool then
		return false, err or ("you have no tool named '" .. tostring(name) .. "'")
	end

	local pack = backpack(target)

	if not pack then
		return false, target.Name .. " has no backpack"
	end

	tool.Parent = pack
	return true
end

function Tools.Steal(from, to)
	if from == to then
		return false, "source and destination are the same player"
	end

	local pack = backpack(to)

	if not pack then
		return false, to.Name .. " has no backpack"
	end

	for _, tool in ipairs(toolsOf(from)) do
		tool.Parent = pack
	end

	return true
end

function Tools.Copy(from, to)
	if from == to then
		return false, "source and destination are the same player"
	end

	local pack = backpack(to)

	if not pack then
		return false, to.Name .. " has no backpack"
	end

	for _, tool in ipairs(toolsOf(from)) do
		local clone = tool:Clone()
		clone.Parent = pack
	end

	return true
end

return Tools
