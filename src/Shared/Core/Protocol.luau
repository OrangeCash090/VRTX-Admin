--[[
	Shared/Core/Protocol.luau
	Author: @orangecash

	This file defines the runtime remote names and every named network channel.
]]--

local Protocol = {
	RPC = "VRTXAdmin_RPC",
	Event = "VRTXAdmin_Event",
	ClientEvent = "VRTXAdmin_ClientEvent",

	Requests = {
		CommandsExecute = "commands.execute",
		CommandsList = "commands.list",
		ConfigPrefix = "config.prefix",
		KeybindsList = "keybinds.list",
		KeybindsSave = "keybinds.save",
		LogsGet = "logs.get",
		RanksList = "ranks.list",
		SessionReady = "session.ready",
		ThemeGet = "theme.get",
		ThemeSave = "theme.save",
	},

	ClientEvents = {
		Fly = "fly",
	},

	Events = {
		CommandResult = "command.result",
		Fly = "fly",
		WindowHide = "window.hide",
		WindowShow = "window.show",
	},

	Sources = {
		Chat = "chat",
		UI = "ui",
		CommandBar = "commandbar",
	},
}

local CLIENT_SOURCES = {
	[Protocol.Sources.UI] = true,
	[Protocol.Sources.CommandBar] = true,
}

function Protocol.IsClientSource(value)
	return CLIENT_SOURCES[value] == true
end

return Protocol
