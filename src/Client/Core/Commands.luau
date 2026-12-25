--[[
	Client/Core/Commands.luau
	Author: @orangecash

	This file is the client-side command submission helper. UI actions use the
	UI source by default.

	Commands.GetPrefix(Interface? interface): string - Returns the live command
	prefix from the Interface, falling back to Config.Prefix.

	Commands.ParseLine(
		string line, string? prefix
	): (string?, table) - Strips the prefix from a typed command line and
	parses it into a command name and argument list.

	Commands.FormatLine(string line, string? prefix): string - Normalizes a
	command line so it is displayed with the prefix applied.

	Commands.Execute(
		string name, table? args, string? source, int? targetId
	): (bool, string?) - Submits a structured command request to the server
	and returns whether it succeeded and an optional message.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Config = require(Root:WaitForChild("Config"))
local Shared = Root:WaitForChild("Shared")
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local Network = require(script.Parent:WaitForChild("Network"))

local Commands = {}

local function resolvePrefix(prefix)
	return if type(prefix) == "string" then prefix else Config.Prefix
end

function Commands.GetPrefix(interface)
	if interface and type(interface.state) == "table" and type(interface.state.prefix) == "string" then
		return interface.state.prefix
	end

	return Config.Prefix
end

function Commands.ParseLine(line, prefix)
	local text = Parser.StripPrefix(line, resolvePrefix(prefix))
	
	if text == "" then
		return nil, {}
	end

	return Parser.Parse(text)
end

function Commands.FormatLine(line, prefix)
	prefix = resolvePrefix(prefix)
	return Parser.AddPrefix(Parser.StripPrefix(line, prefix), prefix)
end

function Commands.Execute(name, args, source, targetId)
	local payload = {
		name = tostring(name),
		args = args or {},
		source = source or Protocol.Sources.UI,
	}

	if targetId ~= nil then
		payload.targetId = targetId
	end

	return Network.Call(Protocol.Requests.CommandsExecute, payload)
end

return Commands
