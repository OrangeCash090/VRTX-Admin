--[[
	Client/Core/Network.luau
	Author: @orangecash

	This file is responsible for anything related to the network
	on the client (RemoteEvents). It's the main source of
	communication for the client.

	Network.Init(float timeout): bool - Initializes the network
	with a timeout to see if the server is online.

	Network.OnEvent(function listener): void - Inserts a listener into
	the global listeners table for it to be called when a
	ClientEvent occurs.

	Network.Fire(string kind, table payload): bool - Fires an event to
	the server based on what kind it is and what the payload is.

	Network.GetCommands(): (table?, string?) - Gets the commands table from the
	server, or an error message.

	Network.GetPrefix(): (string?, string?) - Gets the prefix from the
	server, or an error message.

	Network.GetRanks(): (table?, string?) - Gets the ranks table from the
	server, or an error message.

	Network.GetLogs(string kind, int target): (table?, string?) - Gets the 
	logs table from the server based on the kind (warn logs, ban logs, etc.)
	and the target (userId), or an error message.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Protocol = require(Root:WaitForChild("Shared"):WaitForChild("Protocol"))

local Network = {}
local rpc = nil
local event = nil
local clientEvent = nil
local listeners = {}

local function invoke(...)
	if not rpc then
		return false, "not connected"
	end

	local ok, result, extra = pcall(rpc.InvokeServer, rpc, ...)

	if not ok then
		return false, tostring(result)
	end

	return true, result, extra
end

function Network.Init(timeout)
	timeout = timeout or 10
	rpc = Root:WaitForChild(Protocol.RPC, timeout)
	event = Root:WaitForChild(Protocol.Event, timeout)
	clientEvent = Root:WaitForChild(Protocol.ClientEvent, timeout)

	if event then
		event.OnClientEvent:Connect(function(payload)
			for _, listener in ipairs(listeners) do
				listener(payload)
			end
		end)
	end

	return rpc ~= nil and event ~= nil and clientEvent ~= nil
end

function Network.OnEvent(listener)
	table.insert(listeners, listener)
end

function Network.Fire(kind, data)
	if not clientEvent then return false end

	local payload = if type(data) == "table" then table.clone(data) else {}
	payload.kind = kind

	clientEvent:FireServer(payload)
	return true
end

function Network.GetCommands()
	local ok, result = invoke("commands")

	if not ok then return nil, result end
	return result
end

function Network.GetPrefix()
	local ok, result = invoke("prefix")

	if not ok then return nil, result end
	return result
end

function Network.GetRanks()
	local ok, result, err = invoke("ranks")
	if not ok then return nil, result end

	if type(result) ~= "table" then
		return nil, tostring(err or result)
	end

	return result
end

function Network.GetLogs(kind, target)
	local ok, result, err

	if target ~= nil then
		ok, result, err = invoke("logs", tostring(kind or "command"), target)
	else
		ok, result, err = invoke("logs", tostring(kind or "command"))
	end

	if not ok then
		return nil, result
	end

	if type(result) ~= "table" then
		return nil, tostring(err or result)
	end

	return result
end

return Network
