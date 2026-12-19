--[[
	Server/Dispatch/Dispatcher.luau
	Author: @orangecash

	This file manages command execution. It strips the prefix, parses
	arguments, checks the rate limit and command registry, verifies permissions
	and target rules, converts parameters, runs the command under xpcall and
	writes the audit log.

	Dispatcher.Execute(
		Player? executor, string line, function? notify, function? broadcast, function? send
	): (bool, string?) - Executes a single chat command for the executor
	and returns whether it succeeded plus an optional message.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")

local Parser = require(Shared:WaitForChild("Parser"))
local Server = script.Parent.Parent
local Access = Server:WaitForChild("Access")
local Core = Server:WaitForChild("Core")
local Data = Server:WaitForChild("Data")

local Params = require(script.Parent:WaitForChild("Params"))
local Config = require(Root:WaitForChild("Config"))
local Logs = require(Data:WaitForChild("Logs"))
local Permissions = require(Access:WaitForChild("Permissions"))
local RateLimit = require(Access:WaitForChild("RateLimit"))
local Registry = require(script.Parent:WaitForChild("Registry"))
local Services = require(Core:WaitForChild("Services"))

local Dispatcher = {}

local function stripPrefix(line)
	local text = tostring(line or "")
	local prefix = Config.Prefix

	if prefix ~= "" and string.sub(text, 1, #prefix) == prefix then
		text = string.sub(text, #prefix + 1)
	end

	return Parser.Trim(text)
end

local function logLine(line)
	local text = Parser.Trim(line)
	local prefix = Config.Prefix

	if prefix ~= "" and string.sub(text, 1, #prefix) ~= prefix then
		text = prefix .. text
	end

	return text
end

local function writeLog(executor, spec, line, raw, ok, message)
	Logs.Write({
		actor = executor,
		command = spec.Name,
		category = spec.Category,
		line = logLine(line),
		params = raw,
		ok = ok,
		message = message,
	})
end

local function makeOutputNotifier(notify)
	return function(message)
		if not notify or message == "" then
			return false
		end

		notify({
			kind = "showwindow",
			window = "NotifyGUI",
			message = message,
			header = "Command Output:",
			title = "Notification",
			severity = "neutral",
			anonymous = true,
		})

		return true
	end
end

local function canTargetAll(spec, params, executor)
	for _, param in ipairs(spec.Params) do
		local value = params[param.Name]

		if param.Type == "player" and value ~= nil then
			if not Permissions.CanTarget(executor, value) then
				return false
			end
		elseif param.Type == "players" and value ~= nil then
			for _, target in ipairs(value) do
				if not Permissions.CanTarget(executor, target) then
					return false
				end
			end
		end
	end

	return true
end

function Dispatcher.Execute(executor, line, notify, broadcast, send)
	local name, raw = Parser.Parse(stripPrefix(line))

	if not name or name == "" then 
		return false, "no command" 
	end

	if not RateLimit.Allow(executor) then
		return false, "rate limited"
	end

	local spec = Registry.Find(name)

	if not spec then 
		return false, "unknown command: " .. name
	end

	if not Permissions.Can(executor, spec.Level) then 
		return false, "insufficient permission" 
	end

	local params, err = Params.Convert(spec, raw, executor, notify)

	if not params then 
		return false, err or "invalid parameters" 
	end

	if not canTargetAll(spec, params, executor) then 
		return false, "your rank can only use commands on yourself" 
	end

	local context = {
		executor = executor,
		notify = notify,
		notifyOutput = makeOutputNotifier(notify),
		broadcast = broadcast,
		send = send,
		services = Services,
	}

	local ok, success, message = xpcall(function()
		return spec.Run(context, params)
	end, function(message)
		return tostring(message)
	end)

	if not ok then
		writeLog(executor, spec, line, raw, false, success)
		return false, success
	end

	if success == false then
		writeLog(executor, spec, line, raw, false, message)
		return false, message or "command failed"
	end

	writeLog(executor, spec, line, raw, true)
	return true, message
end

return Dispatcher
