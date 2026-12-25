--[[
	Server/Core/Routes.luau
	Author: @orangecash

	This file registers the client-facing routes that are not commands: read
	queries (session readiness, prefix, command metadata, ranks, logs) and
	the fly input event.

	Routes.Register(table network): void - Registers every route on the server
	network.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local Config = require(Root:WaitForChild("Config"))

local Server = script.Parent.Parent
local Dispatch = Server:WaitForChild("Dispatch")
local Services = Server:WaitForChild("Services")

local LogTypes = require(Shared:WaitForChild("Types"):WaitForChild("LogTypes"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local Bans = require(Services:WaitForChild("Moderation"):WaitForChild("Bans"))
local FlyServer = require(Services:WaitForChild("Player"):WaitForChild("FlyServer"))
local Logs = require(Services:WaitForChild("Data"):WaitForChild("Logs"))
local Permissions = require(Services:WaitForChild("Access"):WaitForChild("Permissions"))
local PlayerNotifier = require(Services:WaitForChild("Messaging"):WaitForChild("PlayerNotifier"))
local Ranks = require(Services:WaitForChild("Ranks"):WaitForChild("Ranks"))
local Settings = require(Services:WaitForChild("Player"):WaitForChild("Settings"))
local Warnings = require(Services:WaitForChild("Moderation"):WaitForChild("Warnings"))
local Registry = require(Dispatch:WaitForChild("Registry"))

local Routes = {}

function Routes.Register(network)
	network.OnCall(Protocol.Requests.SessionReady, function(player)
		if player then
			PlayerNotifier.MarkReady(player)
		end

		return true
	end)

	network.OnCall(Protocol.Requests.ConfigPrefix, function()
		return true, Config.Prefix
	end)

	network.OnCall(Protocol.Requests.CommandsList, function(player)
		local level = if player then Permissions.GetLevel(player) else Config.DefaultLevel
		return true, Registry.Protocol(level)
	end)

	network.OnCall(Protocol.Requests.RanksList, function()
		return true, Ranks.List()
	end)

	network.OnCall(Protocol.Requests.KeybindsList, function(player)
		return Settings.GetKeybinds(player)
	end)

	network.OnCall(Protocol.Requests.KeybindsSave, function(player, payload)
		return Settings.SaveKeybinds(player, payload.bindings)
	end)

	network.OnCall(Protocol.Requests.ThemeGet, function(player)
		return Settings.GetTheme(player)
	end)

	network.OnCall(Protocol.Requests.ThemeSave, function(player, payload)
		return Settings.SaveTheme(player, payload.colors)
	end)

	network.OnCall(Protocol.Requests.LogsGet, function(player, payload)
		local kind = if type(payload.kind) == "string" and payload.kind ~= "" then payload.kind else LogTypes.Command
		local target = payload.target

		if kind == LogTypes.Warns then
			if not Permissions.Can(player, RankTypes.Mod) then
				return false, "insufficient permission"
			end

			local userId = tonumber(target)

			if not userId then
				return false, "invalid user"
			end

			return true, Warnings.Entries(userId)
		end

		if kind == LogTypes.Bans then
			if not Permissions.Can(player, RankTypes.Admin) then
				return false, "insufficient permission"
			end

			return true, Bans.Entries()
		end

		if not Permissions.Can(player, RankTypes.Mod) then
			return false, "insufficient permission"
		end

		if not Logs.Has(kind) then
			return false, "unknown log type"
		end

		return true, Logs.Get(kind)
	end)

	network.OnFire(Protocol.ClientEvents.Fly, function(player, payload)
		if not FlyServer.Validate(payload) then return end

		FlyServer.Handle(player, payload)
	end)
end

return Routes
