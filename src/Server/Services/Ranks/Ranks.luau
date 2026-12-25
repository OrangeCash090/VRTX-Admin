--[[
	Server/Services/Ranks/Ranks.luau
	Author: @orangecash

	This file handles rank management, persistent and temporary rank changes,
	rank-related notifications, and exposes the ranks list and command factory.

	Ranks.SetStored(
		table context, string targetText, int? level
	): (bool, string?) - Persists a rank override for an online or offline
	target through Permissions, updates the rank index, and notifies the target
	if online.

	Ranks.SetPersistent(
		table context, string targetText, int? level
	): (bool, string?) - Applies a persistent rank change to a resolved target
	that the executor is allowed to modify.

	Ranks.SetTemp(
		table context, string targetText, int? level
	): (bool, string?) - Applies a temporary rank change without
	persisting it, rejecting ranks that would not raise the target's rank.

	Ranks.Unset(
		table context, string targetText, int expectedLevel, string rankName
	): (bool, string?) - Clears the target's rank only when their current level
	matches expectedLevel.

	Ranks.Clear(
		table context, string targetText
	): (bool, string?) - Clears any stored or temporary rank override from a
	target that has a rank above the default.

	Ranks.List(): table - Returns the cached ranks table from List.Get().

	Ranks.Command(table spec): table - Builds a command definition for a rank
	command from a spec containing Name, Aliases, Description, Level, Action
	("set", "temp", "unset" or "clear"), RankLevel and RankName.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")

local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local Command = require(Shared:WaitForChild("Core"):WaitForChild("Command"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local Config = require(Root:WaitForChild("Config"))

local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))
local Targets = require(script.Parent.Parent:WaitForChild("Player"):WaitForChild("Targets"))
local Messages = require(script.Parent.Parent:WaitForChild("Messaging"):WaitForChild("Messages"))
local PlayerNotifier = require(script.Parent.Parent:WaitForChild("Messaging"):WaitForChild("PlayerNotifier"))
local Store = require(script.Parent:WaitForChild("Store"))
local List = require(script.Parent:WaitForChild("List"))

local Ranks = {}

local welcomed = {}

local function articleFor(name)
	local first = string.lower(string.sub(tostring(name or ""), 1, 1))

	if first == "a" or first == "e" or first == "i" or first == "o" or first == "u" then
		return "an"
	end

	return "a"
end

local function notifyRankChange(player, actorName, level, header)
	PlayerNotifier.Send(player, Protocol.Events.WindowShow, Messages.NotifyPayload(
		string.format(
			"Your rank was changed by %s to %s.",
			tostring(actorName or "the server"),
			RankTypes.GetName(level)
		),
		{
			header = header or "Rank Change",
		}
	))
end

local function maybeWelcome(player)
	if not player then return end

	local userId = player.UserId
	if welcomed[userId] then return end

	welcomed[userId] = true

	local level = Permissions.GetLevel(player)
	if level <= Config.DefaultLevel then return end

	local rankName = RankTypes.GetName(level)

	PlayerNotifier.Send(player, Protocol.Events.WindowShow, Messages.NotifyPayload(
		"You are " .. articleFor(rankName) .. " " .. rankName .. "!",
		{
			header = "Welcome",
		}
	))
end

local function canTouch(context, target)
	if target.level >= RankTypes.Highest then
		return false, "the " .. RankTypes.GetName(RankTypes.Highest) .. " rank cannot be modified"
	end

	if target.level >= Permissions.GetLevel(context.executor) then
		return false, "you cannot modify a player with the same or higher rank"
	end

	return true
end

local function withTarget(context, targetText, callback)
	local target, err = Targets.ResolveContext(context, targetText)

	if not target then
		return false, err
	end

	local allowed, denied = canTouch(context, target)

	if not allowed then
		return false, denied
	end

	return callback(target)
end

local function currentLevel(player)
	return if player then Permissions.GetLevel(player) else nil
end

local function notifyLevelChange(player, oldLevel, actorName, newLevel, header)
	if player and oldLevel ~= nil and newLevel ~= oldLevel then
		notifyRankChange(player, actorName, newLevel, header)
	end
end

local function clearTarget(context, target, rankName)
	local actorName = context.executor.Name
	local oldLevel = currentLevel(target.player)
	local ok, result = Permissions.ClearRank(target.userId, actorName)

	if not ok then
		return false, result or "failed to remove rank"
	end

	List.Invalidate()
	Store.Update(target.userId, nil, nil, actorName)

	local header = if result == true then "Temp Rank Change" else "Rank Change"
	notifyLevelChange(target.player, oldLevel, actorName, currentLevel(target.player), header)

	if rankName then
		context.output(string.format("Removed %s's %s rank", tostring(target.name), tostring(rankName)))
	else
		context.output(string.format("Removed %s's rank", tostring(target.name)))
	end

	return true
end

local function applyStored(context, target, level)
	local actorName = context.executor.Name
	local oldLevel = currentLevel(target.player)
	local ok, saveErr = Permissions.SetStoredLevel(target.userId, level, actorName, target.name)

	if not ok then
		return false, saveErr or "failed to save rank"
	end

	List.Invalidate()
	Store.Update(target.userId, level, target.name, actorName)
	notifyLevelChange(target.player, oldLevel, actorName, currentLevel(target.player))

	if level ~= nil then
		context.output(string.format("Set %s's rank to %s", tostring(target.name), RankTypes.GetName(level)))
	else
		context.output(string.format("Removed %s's rank", tostring(target.name)))
	end

	return true
end

function Ranks.SetStored(context, targetText, level)
	local target, err = Targets.ResolveContext(context, targetText)

	if not target then
		return false, err
	end

	return applyStored(context, target, level)
end

function Ranks.SetPersistent(context, targetText, level)
	return withTarget(context, targetText, function(target)
		return applyStored(context, target, level)
	end)
end

function Ranks.SetTemp(context, targetText, level)
	return withTarget(context, targetText, function(target)
		local actorName = context.executor.Name
		local oldLevel = currentLevel(target.player)
		local ok, saveErr = Permissions.SetTempLevel(target.userId, level, target.name)

		if not ok then
			return false, saveErr or "failed to set temporary rank"
		end

		List.Invalidate()
		notifyLevelChange(target.player, oldLevel, actorName, currentLevel(target.player), "Temp Rank Change")

		if level ~= nil then
			context.output(string.format(
				"Temporarily set %s's rank to %s",
				tostring(target.name),
				RankTypes.GetName(level)
			))
		else
			context.output(string.format("Removed %s's temporary rank", tostring(target.name)))
		end

		return true
	end)
end

function Ranks.Unset(context, targetText, expectedLevel, rankName)
	return withTarget(context, targetText, function(target)
		if target.level ~= expectedLevel then
			return false, "that player is not " .. tostring(rankName)
		end

		return clearTarget(context, target, rankName)
	end)
end

function Ranks.Clear(context, targetText)
	return withTarget(context, targetText, function(target)
		if target.level <= Config.DefaultLevel then
			return false, "that player has no rank to remove"
		end

		return clearTarget(context, target)
	end)
end

function Ranks.Command(spec)
	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = CategoryTypes.General,
		Description = spec.Description,
		Level = spec.Level,
		Params = {
			{ Name = "target", Type = "string" },
		},
		Run = function(context, params)
			local ranks = context.services.Ranks

			if spec.Action == "set" then
				return ranks.SetPersistent(context, params.target, spec.RankLevel)
			elseif spec.Action == "temp" then
				return ranks.SetTemp(context, params.target, spec.RankLevel)
			elseif spec.Action == "clear" then
				return ranks.Clear(context, params.target)
			end

			return ranks.Unset(context, params.target, spec.RankLevel, spec.RankName)
		end,
	})
end

function Ranks.List()
	return List.Get()
end

PlayerNotifier.OnReady(maybeWelcome)

Players.PlayerRemoving:Connect(function(player)
	welcomed[player.UserId] = nil
end)

return Ranks
