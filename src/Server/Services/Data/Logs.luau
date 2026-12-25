--[[
	Server/Services/Data/Logs.luau
	Author: @orangecash

	This file stores the chat, command, and moderation logs, and formats log lines 
	for the Logs GUI.

	Logs.Write(table entry): void - Records a command log entry and also a
	moderation log entry when its category is Moderation. Entry fields include
	actor, command, category, line, params, ok, and message.

	Logs.Chat(Player player, string message): void - Records a non-command chat
	message in the chat log. Messages starting with Config.Prefix are ignored.

	Logs.Has(string kind): bool - Returns whether the given log kind exists.

	Logs.Get(string kind): table? - Returns a shallow copy of the lines for the
	given log kind, or nil for an unknown kind.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")

local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local LogTypes = require(Shared:WaitForChild("Types"):WaitForChild("LogTypes"))
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))
local Config = require(Root:WaitForChild("Config"))

local Logs = {}

local logLines = {
	[LogTypes.Chat] = {},
	[LogTypes.Command] = {},
	[LogTypes.Mod] = {},
}

local function formatLine(time, user, text)
	return string.format("[%s] %s: %s", os.date("%H:%M:%S", time), user, text)
end

local function append(kind, line)
	local list = logLines[kind]
	if not list then return end

	table.insert(list, line)

	if #list > Config.LogLimit then
		table.remove(list, 1)
	end
end

local function actorName(entry)
	return if entry.actor then entry.actor.Name else "console"
end

function Logs.Write(entry)
	entry.time = os.time()

	local actor = actorName(entry)
	local status = entry.ok and "ok" or "error"
	local line = formatLine(entry.time, actor, entry.line)

	append(LogTypes.Command, line)

	if entry.category == CategoryTypes.Moderation then
		append(LogTypes.Mod, line)
	end

	print(string.format("[VRTX] %s -> %s %s", actor, entry.command or "?", status))
end

function Logs.Chat(player, message)
	local text = tostring(message or "")

	if Parser.HasPrefix(text, Config.Prefix) then
		return
	end

	append(LogTypes.Chat, formatLine(os.time(), player.Name, text))
end

function Logs.Has(kind)
	return type(kind) == "string" and logLines[kind] ~= nil
end

function Logs.Get(kind)
	local list = logLines[kind]

	if not list then
		return nil
	end

	return table.clone(list)
end

return Logs
