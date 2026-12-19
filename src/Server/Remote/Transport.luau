--[[
	Server/Remote/Transport.luau
	Author: @orangecash

	This file creates the RemoteEvents used, handles RPC requests from clients,
	hooks chat and executes commands, and provides the server-to-client send and 
	broadcast functions.

	Transport.OnClientEvent(function listener): void - Registers a listener
	called with (player, payload) for every client event.

	Transport.Init(): (RemoteFunction, RemoteEvent, RemoteEvent) - Ensures
	the RPC and event remotes exist, wires server handlers, hooks chat for
	current and future players, and returns the three remotes.

	Transport.Broadcast(table payload): void - Sends a payload to every client
	through the event remote.

	Transport.Send(
		Player player, table payload
	): bool - Sends a payload to one player and returns true.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")

local Protocol = require(Shared:WaitForChild("Protocol"))
local Parser = require(Shared:WaitForChild("Parser"))
local Rank = require(Shared:WaitForChild("Rank"))

local Server = script.Parent.Parent
local Access = Server:WaitForChild("Access")
local Core = Server:WaitForChild("Core")
local Data = Server:WaitForChild("Data")
local Dispatch = Server:WaitForChild("Dispatch")

local Config = require(Root:WaitForChild("Config"))
local Dispatcher = require(Dispatch:WaitForChild("Dispatcher"))
local Actions = Server:WaitForChild("Actions")
local Bans = require(Actions:WaitForChild("Bans"))
local Ranks = require(Actions:WaitForChild("Ranks"))
local Logs = require(Data:WaitForChild("Logs"))
local Permissions = require(Access:WaitForChild("Permissions"))
local RateLimit = require(Access:WaitForChild("RateLimit"))
local Registry = require(Dispatch:WaitForChild("Registry"))
local Runtime = require(Core:WaitForChild("Runtime"))
local Warnings = require(Data:WaitForChild("Warnings"))

local Transport = {}
local rpc = nil
local event = nil
local clientEvent = nil
local clientListeners = {}

local function makeReply(player)
	return function(payload)
		event:FireClient(player, payload)
	end
end

local function handleRequest(player, action, ...)
	if player then
		Ranks.MarkClientReady(player)
	end

	if player and not RateLimit.Allow(player) then
		return false, "rate limited"
	end

	if action == "commands" then
		local level = if player then Permissions.GetLevel(player) else Config.DefaultLevel
		return Registry.Protocol(level)
	end

	if action == "prefix" then
		return Config.Prefix
	end

	if action == "ranks" then
		return Ranks.List()
	end

	if action == "logs" then
		local kind, target = ...

		if kind == "warns" then
			if not Permissions.Can(player, Rank.Mod) then
				return false, "insufficient permission"
			end

			local userId = tonumber(target)

			if not userId then
				return false, "invalid user"
			end

			return Warnings.Entries(userId)
		end

		if not Permissions.Can(player, Rank.Admin) then
			return false, "insufficient permission"
		end

		if kind == "bans" then
			return Bans.Entries()
		end

		if not Logs.Has(kind) then
			return false, "unknown log type"
		end

		return Logs.Get(kind)
	end

	return false, "unknown request"
end

local function hookChat(player)
	player.Chatted:Connect(function(message)
		Logs.Chat(player, message)

		local prefix = Config.Prefix

		if prefix == "" or string.sub(message, 1, #prefix) ~= prefix then
			return
		end

		for _, command in ipairs(Parser.SplitCommands(message, prefix)) do
			local ok, result = Dispatcher.Execute(
				player,
				command,
				makeReply(player),
				Transport.Broadcast,
				Transport.Send
			)

			event:FireClient(player, {
				kind = "result",
				ok = ok,
				message = result,
			})
		end
	end)
end

function Transport.OnClientEvent(listener)
	table.insert(clientListeners, listener)
end

function Transport.Init()
	rpc = Runtime.Ensure("RemoteFunction", Protocol.RPC)
	event = Runtime.Ensure("RemoteEvent", Protocol.Event)
	clientEvent = Runtime.Ensure("RemoteEvent", Protocol.ClientEvent)

	rpc.OnServerInvoke = handleRequest

	clientEvent.OnServerEvent:Connect(function(player, payload)
		for _, listener in ipairs(clientListeners) do
			listener(player, payload)
		end
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		hookChat(player)
	end

	Players.PlayerAdded:Connect(hookChat)

	return rpc, event, clientEvent
end

function Transport.Broadcast(payload)
	event:FireAllClients(payload)
end

function Transport.Send(player, payload)
	event:FireClient(player, payload)
	return true
end

return Transport
