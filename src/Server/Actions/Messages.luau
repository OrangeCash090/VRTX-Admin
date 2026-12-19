--[[
	Server/Actions/Messages.luau
	Author: @orangecash

	This file contains helpers shared by the message-style commands: message
	payload construction and delivery, author and rank formatting, multi-match
	warnings, and the generic message command spec factory.

	Messages.Trim(string text): string - Alias for Parser.Trim. Trims leading
	and trailing whitespace.

	Messages.AuthorName(Player? player): string - Returns the player's username
	to show as the message author, or Admin for server or console callers.

	Messages.RankName(Player? player): string - Returns the player's current
	rank name or Admin for server or console callers.

	Messages.WarnMultipleMatches(
		function? notify, string query, table matches, Player? chosen
	): bool - Sends a warning notification when a target query matched multiple
	online players and explains which one was chosen.

	Messages.Send(
		table context, table targets, table payload
	): int - Sends a prepared payload to each target player and returns the
	number delivered.

	Messages.Show(
		table context, table targets, string window, string text, table? options
	): int - Builds and sends a showwindow payload for the given window. options
	supports anonymous and permanent.

	Messages.Command(table spec): table - Builds a command definition
	for a message command from a spec containing Name, Aliases, Description,
	Level, Window and Options.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local Category = require(Shared:WaitForChild("Category"))
local Parser = require(Shared:WaitForChild("Parser"))
local Rank = require(Shared:WaitForChild("Rank"))
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))

local Messages = {}

Messages.Trim = Parser.Trim

function Messages.AuthorName(player)
	if not player then
		return "Admin"
	end

	return player.Name
end

function Messages.RankName(player)
	if not player then
		return "Admin"
	end

	return Rank.GetName(Permissions.GetLevel(player))
end

function Messages.WarnMultipleMatches(notify, query, matches, chosen)
	if not notify or #matches <= 1 or not chosen then
		return false
	end

	notify({
		kind = "showwindow",
		window = "NotifyGUI",
		message = string.format(
			"Multiple players matched '%s', picked %s.",
			tostring(query),
			chosen.Name
		),
		header = "Multiple Players Matched:",
		title = "Notification",
		severity = "warning",
		anonymous = true,
	})

	return true
end

function Messages.Send(context, targets, payload)
	local count = 0

	for _, target in ipairs(targets) do
		if context.send(target, payload) then
			count += 1
		end
	end

	return count
end

function Messages.Show(context, targets, window, text, options)
	options = options or {}

	local payload = {
		kind = "showwindow",
		window = window,
		message = text,
	}

	if options.anonymous then
		payload.anonymous = true
	else
		local executor = context.executor
		payload.author = Messages.AuthorName(executor)
		payload.authorRank = Messages.RankName(executor)
		payload.authorId = if executor then executor.UserId else 0
	end

	if options.permanent then
		payload.permanent = true
	end

	return Messages.Send(context, targets, payload)
end

function Messages.Command(spec)
	return {
		Name = spec.Name,
		Aliases = spec.Aliases or {},
		Category = Category.Messages,
		Description = spec.Description,
		Level = spec.Level,
		Params = {
			{ Name = "targets", Type = "players", ImplicitAll = true },
			{ Name = "message", Type = "rest" },
		},
		Run = function(context, params)
			local messages = context.services.Messages
			local text = messages.Trim(params.message)

			if text == "" then
				return false, "usage: " .. spec.Name .. " <targets> <text>"
			end

			local count = messages.Show(context, params.targets, spec.Window, text, spec.Options)

			if count == 0 then
				return false, "no clients to send to"
			end

			return true
		end,
	}
end

return Messages
