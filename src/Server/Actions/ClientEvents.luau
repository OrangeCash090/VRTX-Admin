--[[
	Server/Actions/ClientEvents.luau
	Author: @orangecash

	This file handles server-client communication exposed to commands
	through context.services.ClientEvents.

	ClientEvents.Payload(
		string kind, table? data
	): table - Builds a payload table by cloning data and setting its kind
	field.

	ClientEvents.Send(
		table context, Player player, string kind, table? data
	): bool - Sends a payload to one player and returns whether it was
	delivered.

	ClientEvents.SendMany(
		table context, table targets, string kind, table? data
	): int - Sends a payload to each target player and returns how many sends
	succeeded.

	ClientEvents.Broadcast(
		table context, string kind, table? data
	): int - Sends a payload to every client and returns the current player
	count.
]]--

local Players = game:GetService("Players")

local ClientEvents = {}

function ClientEvents.Payload(kind, data)
	local payload = if type(data) == "table" then table.clone(data) else {}
	payload.kind = kind

	return payload
end

function ClientEvents.Send(context, player, kind, data)
	return context.send(player, ClientEvents.Payload(kind, data)) == true
end

function ClientEvents.SendMany(context, targets, kind, data)
	local payload = ClientEvents.Payload(kind, data)
	local count = 0

	for _, target in ipairs(targets) do
		if context.send(target, payload) then
			count += 1
		end
	end

	return count
end

function ClientEvents.Broadcast(context, kind, data)
	context.broadcast(ClientEvents.Payload(kind, data))
	return #Players:GetPlayers()
end

return ClientEvents
