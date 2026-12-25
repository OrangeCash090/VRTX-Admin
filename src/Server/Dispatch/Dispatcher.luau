--[[
	Server/Dispatch/Dispatcher.luau
	Author: @orangecash

	This file is the command entry point and execution engine. It accepts
	commands from chat, UI and the command bar, checks rate limits and
	permissions, converts parameters, runs the command under xpcall, writes the
	audit log, sends command output notifications, and emits the result event.

	Dispatcher.Init(table network): void - Registers the client command request
	and hooks chat for current and future players.

	Dispatcher.Execute(
		Player executor, table request, string source
	): (bool, string?) - Executes a command request and returns whether it
	succeeded plus an optional message.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local Config = require(Root:WaitForChild("Config"))
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))

local Server = script.Parent.Parent
local DispatchFolder = script.Parent
local ServicesFolder = Server:WaitForChild("Services")
local Params = require(DispatchFolder:WaitForChild("Params"))
local Registry = require(DispatchFolder:WaitForChild("Registry"))
local Logs = require(ServicesFolder:WaitForChild("Data"):WaitForChild("Logs"))
local Permissions = require(ServicesFolder:WaitForChild("Access"):WaitForChild("Permissions"))
local RateLimit = require(ServicesFolder:WaitForChild("Access"):WaitForChild("RateLimit"))
local Messages = require(ServicesFolder:WaitForChild("Messaging"):WaitForChild("Messages"))
local ServiceIndex = require(ServicesFolder:WaitForChild("ServiceIndex"))

local Dispatcher = {}
local started = false
local network = nil

local MAX_NAME_LENGTH = 64
local MAX_ARGS = 64
local MAX_ARG_LENGTH = 1024

local ALLOWED_FIELDS = {
	name = true,
	args = true,
	source = true,
	targetId = true,
}

local function validArgs(args)
	if args == nil then return true end
	if type(args) ~= "table" then return false end

	local count = 0
	local highest = 0

	for key, value in pairs(args) do
		if type(key) ~= "number" or key < 1 or key ~= math.floor(key) then
			return false
		end

		if type(value) ~= "string" or #value > MAX_ARG_LENGTH then
			return false
		end

		count += 1
		if key > highest then highest = key end
	end

	return count == highest and count <= MAX_ARGS
end

local function validRequest(payload)
	if type(payload) ~= "table" then return false end
	if type(payload.name) ~= "string" then return false end
	if payload.name == "" or #payload.name > MAX_NAME_LENGTH then return false end
	if payload.source ~= nil and not Protocol.IsClientSource(payload.source) then return false end
	if not validArgs(payload.args) then return false end

	if payload.targetId ~= nil then
		local id = payload.targetId

		if type(id) ~= "number" or id <= 0 or id ~= math.floor(id) then
			return false
		end
	end

	for key in pairs(payload) do
		if not ALLOWED_FIELDS[key] then return false end
	end

	return true
end

local function quoteArgument(text)
	local escaped = tostring(text):gsub("\\", "\\\\")
	escaped = escaped:gsub('"', '\\"')

	return '"' .. escaped .. '"'
end

local function buildLine(name, args)
	local parts = { name }

	for _, arg in ipairs(args) do
		table.insert(parts, quoteArgument(arg))
	end

	return table.concat(parts, " ")
end

local function writeLog(executor, spec, line, raw, ok, message, source)
	Logs.Write({
		actor = executor,
		command = spec.Name,
		category = spec.Category,
		line = Parser.AddPrefix(line, Config.Prefix),
		params = raw,
		ok = ok,
		message = message,
		source = source,
	})
end

local function makeOutput(player)
	return function(message)
		if not message or message == "" then return false end

		network.Send(player, Protocol.Events.WindowShow, Messages.NotifyPayload(message, {
			header = "Command Output:",
		}))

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

local function normalizeRequest(request)
	if type(request) ~= "table" then return "", {}, "" end

	local name = tostring(request.name or "")
	local args = {}

	if type(request.args) == "table" then
		for index, value in ipairs(request.args) do
			args[index] = tostring(value)
		end
	end

	local line = if type(request.line) == "string" then request.line else buildLine(name, args)
	return name, args, line
end

local function execute(player, request, source)
	local name, args, line = normalizeRequest(request)

	if name == "" then
		return false, "no command"
	end

	if not RateLimit.Allow(player) then
		return false, "rate limited"
	end

	local spec = Registry.Find(name)

	if not spec then
		return false, "unknown command: " .. name
	end

	if not Permissions.Can(player, spec.Level) then
		return false, "insufficient permission"
	end

	local showWindow = function(payload)
		return network.Send(player, Protocol.Events.WindowShow, payload) == true
	end

	local params, err = Params.Convert(spec, args, player, showWindow)

	if not params then
		return false, err or "invalid parameters"
	end

	if not canTargetAll(spec, params, player) then
		return false, "your rank can only use commands on yourself"
	end

	local context = {
		executor = player,
		services = ServiceIndex,
		source = source,
		targetUserId = if type(request) == "table" then request.targetId else nil,
		output = makeOutput(player),
		showWindow = showWindow,
		send = function(target, eventName, payload)
			return network.Send(target, eventName, payload) == true
		end,
		broadcast = function(eventName, payload)
			return network.Broadcast(eventName, payload) == true
		end,
	}

	local ok, success, message = xpcall(function()
		return spec.Run(context, params)
	end, tostring)

	if not ok then
		writeLog(player, spec, line, args, false, success, source)
		return false, success
	end

	if success == false then
		writeLog(player, spec, line, args, false, message, source)
		return false, message or "command failed"
	end

	writeLog(player, spec, line, args, true, nil, source)
	return true, message
end

local function handleChatMessage(player, message)
	Logs.Chat(player, message)

	local prefix = Config.Prefix
	if prefix == "" or string.sub(message, 1, #prefix) ~= prefix then
		return
	end

	for _, command in ipairs(Parser.SplitCommands(message, prefix)) do
		local text = Parser.StripPrefix(command, prefix)
		local name, args = Parser.Parse(text)

		Dispatcher.Execute(player, {
			name = name or "",
			args = args,
			line = text,
		}, Protocol.Sources.Chat)
	end
end

local function hookPlayer(player)
	player.Chatted:Connect(function(message)
		local ok, err = xpcall(function()
			handleChatMessage(player, message)
		end, tostring)

		if not ok then
			print("[VRTX Admin] chat command failed: " .. tostring(err))
		end
	end)
end

function Dispatcher.Init(net)
	network = net

	net.OnCall(Protocol.Requests.CommandsExecute, function(player, payload)
		if not player then
			return false, "invalid player"
		end

		if not validRequest(payload) then
			return false, "invalid command request"
		end

		return Dispatcher.Execute(player, {
			name = payload.name,
			args = payload.args or {},
			targetId = payload.targetId,
		}, payload.source or Protocol.Sources.UI)
	end)

	if started then return end
	started = true

	for _, player in ipairs(Players:GetPlayers()) do
		hookPlayer(player)
	end

	Players.PlayerAdded:Connect(hookPlayer)
end

function Dispatcher.Execute(player, request, source)
	local ok, message = execute(player, request, source)

	network.Send(player, Protocol.Events.CommandResult, {
		ok = ok,
		message = message,
	})

	return ok, message
end

return Dispatcher
