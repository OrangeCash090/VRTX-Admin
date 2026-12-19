--[[
	Server/Core/Main.luau
	Author: @orangecash

	This file is the main entry point for the server. It initializes bans, 
	loads the command registry, creates the runtime remotes, starts the 
	server event dispatcher, and wires the Transport sender into Ranks 
	and FlyServer.
]]--

local Server = script.Parent.Parent
local Dispatch = Server:WaitForChild("Dispatch")
local Remote = Server:WaitForChild("Remote")

local Bans = require(Server:WaitForChild("Actions"):WaitForChild("Bans"))
local Registry = require(Dispatch:WaitForChild("Registry"))
local Transport = require(Remote:WaitForChild("Transport"))
local Events = require(Remote:WaitForChild("Events"))
local Services = require(script.Parent:WaitForChild("Services"))

Bans.Init()

Registry.Load()
Transport.Init()
Events.Init()

Services.Ranks.SetNotifier(Transport.Send)
Services.FlyServer.SetSender(Transport.Send)

print(string.format("[VRTX Admin] ready with %d command(s)", #Registry.Protocol()))
return true
