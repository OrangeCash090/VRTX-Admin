--[[
	Server/Core/Network.luau
	Author: @orangecash

	This file deals with the server side of the network. It creates the runtime
	remotes and routes named client requests, client events, and server events.

	Network.Init(): (RemoteFunction, RemoteEvent, RemoteEvent) - Ensures the
	runtime remotes exist and wires the incoming request/event dispatchers.

	Network.OnCall(string name, function handler): void - Registers a
	client-to-server request handler. handler(player, payload) returns
	(ok, result).

	Network.OnFire(string name, function handler): void - Registers a
	one-way client-to-server event handler. handler(player, payload).

	Network.Send(Player player, string name, table? payload): bool - Sends a
	named event to one player and returns whether it was sent.

	Network.Broadcast(string name, table? payload): bool - Sends a named event
	to every client.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Protocol = require(Root:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))
local RateLimit = require(script.Parent.Parent:WaitForChild("Services"):WaitForChild("Access"):WaitForChild("RateLimit"))
local Runtime = require(script.Parent:WaitForChild("Runtime"))

local CALL_WINDOW = 1
local CALL_LIMIT = 30

local FIRE_WINDOW = 1
local FIRE_LIMIT = 60

local Network = {}
local rpc = nil
local event = nil
local clientEvent = nil

local callHandlers = {}
local fireHandlers = {}

local allowCall = RateLimit.CreateBucket(CALL_WINDOW, CALL_LIMIT)
local allowFire = RateLimit.CreateBucket(FIRE_WINDOW, FIRE_LIMIT)

function Network.OnCall(name, handler)
	assert(type(name) == "string" and name ~= "", "Network.OnCall needs a name")
	assert(type(handler) == "function", "Network.OnCall needs a handler")
	assert(callHandlers[name] == nil, "duplicate call handler: " .. name)

	callHandlers[name] = handler
end

function Network.OnFire(name, handler)
	assert(type(name) == "string" and name ~= "", "Network.OnFire needs a name")
	assert(type(handler) == "function", "Network.OnFire needs a handler")
	assert(fireHandlers[name] == nil, "duplicate fire handler: " .. name)

	fireHandlers[name] = handler
end

function Network.Send(player, name, payload)
	if not event or not player then return false end

	event:FireClient(player, name, if type(payload) == "table" then payload else {})
	return true
end

function Network.Broadcast(name, payload)
	if not event then return false end

	event:FireAllClients(name, if type(payload) == "table" then payload else {})
	return true
end

local function handleCall(player, name, payload)
	if type(name) ~= "string" or name == "" then
		return false, "invalid request"
	end

	if not allowCall(player) then
		return false, "rate limited"
	end

	local handler = callHandlers[name]
	if not handler then
		return false, "unknown request"
	end

	local ok, success, result = xpcall(function()
		return handler(player, if type(payload) == "table" then payload else {})
	end, tostring)

	if not ok then
		print(string.format("[VRTX Admin] call '%s' failed: %s", name, tostring(success)))
		return false, "request failed"
	end

	return success == true, result
end

local function handleFire(player, name, payload)
	if type(name) ~= "string" or name == "" then return end
	if not allowFire(player) then return end

	local handler = fireHandlers[name]
	if not handler then return end

	local ok, err = xpcall(function()
		handler(player, if type(payload) == "table" then payload else {})
	end, tostring)

	if not ok then
		print(string.format("[VRTX Admin] event '%s' failed: %s", name, tostring(err)))
	end
end

function Network.Init()
	rpc = Runtime.Ensure("RemoteFunction", Protocol.RPC)
	event = Runtime.Ensure("RemoteEvent", Protocol.Event)
	clientEvent = Runtime.Ensure("RemoteEvent", Protocol.ClientEvent)

	rpc.OnServerInvoke = handleCall
	clientEvent.OnServerEvent:Connect(handleFire)

	return rpc, event, clientEvent
end

return Network
