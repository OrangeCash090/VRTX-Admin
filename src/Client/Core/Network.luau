--[[
	Client/Core/Network.luau
	Author: @orangecash

	This file deals with the client side of the network. It connects to the
	server remotes, invokes named server requests, fires one-way client events,
	and dispatches named server events to registered handlers.

	Network.Connect(float? timeout): bool - Initializes the network with a
	timeout and returns whether all remotes are available.

	Network.On(string name, function handler): void - Registers a listener for
	named server events.

	Network.Call(string name, table? payload): (bool, any?) - Invokes the
	server request and returns whether it succeeded plus its result or error.

	Network.Fire(string name, table? payload): bool - Sends a named one-way
	event to the server.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Protocol = require(Root:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))

local Network = {}
local rpc = nil
local event = nil
local clientEvent = nil
local listeners = {}

function Network.On(name, handler)
	assert(type(name) == "string" and name ~= "", "Network.On needs a name")
	assert(type(handler) == "function", "Network.On needs a handler")

	local list = listeners[name]

	if not list then
		list = {}
		listeners[name] = list
	end

	table.insert(list, handler)
end

function Network.Connect(timeout)
	timeout = timeout or 10
	rpc = Root:WaitForChild(Protocol.RPC, timeout)
	event = Root:WaitForChild(Protocol.Event, timeout)
	clientEvent = Root:WaitForChild(Protocol.ClientEvent, timeout)

	if not (rpc and event and clientEvent) then
		return false
	end

	event.OnClientEvent:Connect(function(name, payload)
		if type(name) ~= "string" then return end

		local handlers = listeners[name]
		if not handlers then return end

		for _, handler in ipairs(handlers) do
			local ok, err = xpcall(function()
				handler(if type(payload) == "table" then payload else {})
			end, tostring)

			if not ok then
				print(string.format("[VRTX Admin] event '%s' handler failed: %s", name, tostring(err)))
			end
		end
	end)

	return true
end

function Network.Call(name, payload)
	if not rpc then
		return false, "not connected"
	end

	local data = if type(payload) == "table" then payload else {}
	local ok, success, result = pcall(function()
		return rpc:InvokeServer(name, data)
	end)

	if not ok then
		return false, tostring(success)
	end

	return success == true, result
end

function Network.Fire(name, payload)
	if not clientEvent then
		return false
	end

	clientEvent:FireServer(tostring(name), if type(payload) == "table" then payload else {})
	return true
end

return Network
