--[[
	Server/Services/Messaging/PlayerNotifier.luau
	Author: @orangecash

	This file sends named events to players once their client is marked ready,
	queueing events for players whose client has not connected yet.

	PlayerNotifier.SetSender(function? callback): void - Registers the callback
	used to send events as callback(player, eventName, payload), and flushes
	queued events for ready players.

	PlayerNotifier.OnReady(function callback): void - Registers a callback
	called as callback(player) when a player's client becomes ready.

	PlayerNotifier.MarkReady(Player player): void - Marks a player's client as
	ready, runs ready callbacks, and flushes queued events.

	PlayerNotifier.Send(
		Player? player, string eventName, table? payload
	): bool - Sends an event to a ready player, or queues it until the client
	is ready.
]]--

local Players = game:GetService("Players")

local PlayerNotifier = {}

local sender = nil
local ready = {}
local pending = {}
local readyCallbacks = {}

local function queueOrSend(player, eventName, payload)
	if not player then return false end

	local userId = player.UserId

	if sender and ready[userId] then
		return sender(player, eventName, payload) == true
	end

	local queue = pending[userId]

	if not queue then
		queue = {}
		pending[userId] = queue
	end

	table.insert(queue, { eventName = eventName, payload = payload })
	return false
end

local function flush(player)
	if not sender or not player then
		return
	end

	local userId = player.UserId
	local queue = pending[userId]

	if not queue then return end
	pending[userId] = nil

	for _, entry in ipairs(queue) do
		pcall(sender, player, entry.eventName, entry.payload)
	end
end

function PlayerNotifier.SetSender(callback)
	sender = if type(callback) == "function" then callback else nil
	if not sender then return end

	for _, player in ipairs(Players:GetPlayers()) do
		if ready[player.UserId] then
			flush(player)
		end
	end
end

function PlayerNotifier.OnReady(callback)
	if type(callback) == "function" then
		table.insert(readyCallbacks, callback)
	end
end

function PlayerNotifier.MarkReady(player)
	if not player then return end

	local userId = player.UserId
	if ready[userId] then return end

	ready[userId] = true

	for _, callback in ipairs(readyCallbacks) do
		pcall(callback, player)
	end

	flush(player)
end

function PlayerNotifier.Send(player, eventName, payload)
	return queueOrSend(player, eventName, payload)
end

Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId

	ready[userId] = nil
	pending[userId] = nil
end)

return PlayerNotifier
