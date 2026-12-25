--[[
	Server/Services/Player/Targets.luau
	Author: @orangecash

	This file resolves command targets: online players, UserIds, and offline
	usernames.

	Targets.FindOnlinePlayers(string? query): table - Finds online players
	by exact or prefix match on username, preferring exact matches.

	Targets.ResolveUserId(
		string query, Player? executor, function? notify, int? userId
	): (int?, string?) - Resolves "me", an explicit UserId typed by the user
	in command text, an online player, or an offline username to a UserId,
	notifying when multiple online players match.

	Targets.ResolveTarget(
		string query, Player? executor, function? notify, int? userId
	): (int?, string?) - Resolves a command target to a UserId and display
	name, or returns nil plus an error message.

	Targets.ResolveOnlinePlayer(
		string query, Player? executor, function? notify, int? userId
	): (Player?, string?, string?) - Resolves a target that must be an online
	player, returning the player or nil, an error message, and a reason.

	Targets.ResolveContext(
		table context, string targetText
	): (table?, string?) - Resolves a command target into a record with
	userId, player, level, and name fields.

	Targets.ResolveName(
		int userId, string? fallback
	): string - Returns the username for a UserId, preferring the online player
	and falling back to the given text when the name cannot be resolved.
]]--

local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("VRTXAdmin")
local Parser = require(Root:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Parser"))
local Messages = require(script.Parent.Parent:WaitForChild("Messaging"):WaitForChild("Messages"))
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))

local Targets = {}

local resolvedNames = {}

local function validUserId(value)
	local userId = tonumber(value)

	if userId and userId > 0 and userId == math.floor(userId) then
		return userId
	end

	return nil
end

local function realUsername(userId)
	local cached = resolvedNames[userId]
	if cached then return cached end

	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)

	if ok and type(name) == "string" and name ~= "" then
		resolvedNames[userId] = name
		return name
	end

	return nil
end

function Targets.FindOnlinePlayers(query)
	local lower = tostring(query or ""):lower()

	if lower == "" then
		return {}
	end

	local exact = {}
	local prefix = {}
	local length = #lower

	for _, player in ipairs(Players:GetPlayers()) do
		local name = player.Name:lower()

		if name == lower then
			table.insert(exact, player)
		elseif string.sub(name, 1, length) == lower then
			table.insert(prefix, player)
		end
	end

	if #exact > 0 then
		return exact
	end

	return prefix
end

function Targets.ResolveOnlinePlayer(query, executor, notify, userId)
	local text = tostring(query)
	local lower = text:lower()
	local pinned = validUserId(userId)

	if pinned then
		local player = Players:GetPlayerByUserId(pinned)

		if player then
			return player
		end

		return nil, "no player matches '" .. text .. "'", "none"
	end

	if lower == "me" and executor then
		return executor
	end

	local parsedId = Parser.ParseUserId(text)

	if parsedId then
		local player = Players:GetPlayerByUserId(parsedId)

		if player then
			return player
		end

		return nil, "no player matches '" .. text .. "'", "none"
	end

	local matches = Targets.FindOnlinePlayers(text)

	if #matches > 0 then
		local chosen = matches[1]
		Messages.WarnMultipleMatches(notify, text, matches, chosen)
		return chosen
	end

	return nil, "no player matches '" .. text .. "'", "none"
end

function Targets.ResolveUserId(query, executor, notify, userId)
	local text = tostring(query)
	local lower = text:lower()

	local pinned = validUserId(userId)
	if pinned then return pinned end

	if lower == "me" and executor then
		return executor.UserId
	end

	local id = Parser.ParseUserId(text)
	if id then return id end

	local matches = Targets.FindOnlinePlayers(text)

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

function Targets.ResolveTarget(query, executor, notify, userId)
	local targetText = tostring(query)
	local id, err = Targets.ResolveUserId(targetText, executor, notify, userId)

	if not id then
		return nil, err
	end

	return id, Targets.ResolveName(id, targetText)
end

function Targets.ResolveContext(context, targetText)
	local text = tostring(targetText)
	local pinned = validUserId(context and context.targetUserId)

	if pinned then
		local online = Players:GetPlayerByUserId(pinned)
		local level = if online
			then Permissions.GetLevel(online)
			else Permissions.GetConfiguredLevel("", pinned)

		return {
			userId = pinned,
			player = online,
			level = level,
			name = Targets.ResolveName(pinned),
		}
	end

	local userId, err = Targets.ResolveUserId(text, context.executor, context.showWindow)

	if not userId then
		return nil, err
	end

	local online = Players:GetPlayerByUserId(userId)
	local targetId = Parser.ParseUserId(text)
	local identifier = if targetId then "" else text

	local level = if online
		then Permissions.GetLevel(online)
		else Permissions.GetConfiguredLevel(identifier, userId)

	return {
		userId = userId,
		player = online,
		level = level,
		name = Targets.ResolveName(userId, if targetId then nil else text),
	}
end

function Targets.ResolveName(userId, fallback)
	userId = tonumber(userId)

	local text = tostring(fallback or "")
	local isIdNotation = string.match(text, "^%%%d+$") ~= nil
	local isPlaceholder = string.match(text, "^User %d+$") ~= nil

	if userId then
		local online = Players:GetPlayerByUserId(userId)
		if online then return online.Name end

		local name = realUsername(userId)
		if name then return name end
	end

	if text ~= "" and not isIdNotation and not isPlaceholder then
		return text
	end

	if userId then
		return "User " .. tostring(userId)
	end

	if text ~= "" and not isIdNotation then return text end
	return "unknown"
end

return Targets
