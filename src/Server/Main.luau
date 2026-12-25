--[[
	Server/Main.luau
	Author: @orangecash

	This file is the server composition root. It initializes bans, loads the
	command registry, creates the network remotes, registers the dispatcher and
	routes, and wires the Network sender into Ranks and FlyServer.
]]--

local Server = script.Parent
local Dispatch = Server:WaitForChild("Dispatch")
local Services = Server:WaitForChild("Services")

local Bans = require(Services:WaitForChild("Moderation"):WaitForChild("Bans"))
local Dispatcher = require(Dispatch:WaitForChild("Dispatcher"))
local PlayerNotifier = require(Services:WaitForChild("Messaging"):WaitForChild("PlayerNotifier"))
local Registry = require(Dispatch:WaitForChild("Registry"))
local Core = Server:WaitForChild("Core")
local Network = require(Core:WaitForChild("Network"))
local Routes = require(Core:WaitForChild("Routes"))
local ServiceIndex = require(Services:WaitForChild("ServiceIndex"))

Bans.Init()

Registry.Load()
Network.Init()

Dispatcher.Init(Network)
Routes.Register(Network)

PlayerNotifier.SetSender(Network.Send)
ServiceIndex.FlyServer.SetSender(Network.Send)

print(string.format("[VRTX Admin] ready with %d command(s)", #Registry.Protocol()))
return true
