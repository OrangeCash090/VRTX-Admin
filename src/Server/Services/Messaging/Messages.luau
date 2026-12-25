--[[
	Server/Services/Messaging/Messages.luau
	Author: @orangecash

	This file contains helpers shared by the message-style commands: message
	payload construction and delivery, author and rank formatting, multi-match
	warnings, and the generic message command spec factory.

	Messages.AuthorName(Player? player): string - Returns the player's username
	to show as the message author.

	Messages.RankName(Player? player): string - Returns the player's current
	rank name.

	Messages.NotifyPayload(
		string message, table? options
	): table - Builds a notify window payload for server notifications.
	options supports header, title, severity, and anonymous.

	Messages.WarnMultipleMatches(
		function? notify, string query, table matches, Player? chosen
	): bool - Sends a warning notification when a target query matched multiple
	online players, and explains which one was chosen.

	Messages.Send(
		table context, table targets, string eventName, table payload
	): int - Sends a named event payload to each target player, and returns the
	number delivered.

	Messages.Show(
		table context, table targets, string window, string text, table? options
	): int - Builds and sends a window.show payload for the given window.
	options supports anonymous and permanent.

	Messages.Command(table spec): table - Builds a command definition
	for a message command from a spec containing Name, Aliases, Description,
	Level, Window, and Options.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Command = require(Shared:WaitForChild("Core"):WaitForChild("Command"))
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Shared:WaitForChild("Types"):WaitForChild("WindowTypes"))
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))

local Messages = {}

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

	return RankTypes.GetName(Permissions.GetLevel(player))
end

function Messages.NotifyPayload(message, options)
	options = options or {}

	return {
		window = WindowTypes.Notify,
		message = tostring(message),
		header = options.header or "Notification",
		title = options.title or "Notification",
		severity = options.severity or "neutral",
		anonymous = options.anonymous ~= false,
	}
end

function Messages.WarnMultipleMatches(notify, query, matches, chosen)
	if not notify or #matches <= 1 or not chosen then
		return false
	end

	notify(Messages.NotifyPayload(
		string.format("Multiple players matched '%s', picked %s.", tostring(query), chosen.Name),
		{
			header = "Multiple Players Matched:",
			severity = "warning",
		}
	))

	return true
end

function Messages.Send(context, targets, eventName, payload)
	local count = 0

	for _, target in ipairs(targets) do
		if context.send(target, eventName, payload) then
			count += 1
		end
	end

	return count
end

function Messages.Show(context, targets, window, text, options)
	options = options or {}

	local payload = {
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

	return Messages.Send(context, targets, Protocol.Events.WindowShow, payload)
end

function Messages.Command(spec)
	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = CategoryTypes.Messages,
		Description = spec.Description,
		Level = spec.Level,
		Params = {
			{ Name = "targets", Type = "players", ImplicitAll = true },
			{ Name = "message", Type = "rest" },
		},
		Run = function(context, params)
			local messages = context.services.Messages
			local text = Parser.Trim(params.message)

			if text == "" then
				return false, "usage: " .. spec.Name .. " <targets> <text>"
			end

			local count = messages.Show(context, params.targets, spec.Window, text, spec.Options)

			if count == 0 then
				return false, "no clients to send to"
			end

			return true
		end,
	})
end

return Messages
