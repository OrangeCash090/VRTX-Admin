--[[
	Server/Core/Services.luau
	Author: @orangecash

	This file exports the shared Actions and Handlers modules as a single
	service table exposed to every command as context.services.
]]--

local ServerFolder = script.Parent.Parent
local Actions = ServerFolder:WaitForChild("Actions")

local Bans = require(Actions:WaitForChild("Bans"))
local ClientEvents = require(Actions:WaitForChild("ClientEvents"))
local Effects = require(Actions:WaitForChild("Effects"))
local Loops = require(Actions:WaitForChild("Loops"))
local Messages = require(Actions:WaitForChild("Messages"))
local Players = require(Actions:WaitForChild("Players"))
local Ranks = require(Actions:WaitForChild("Ranks"))
local Server = require(Actions:WaitForChild("Server"))
local Structures = require(Actions:WaitForChild("Structures"))
local Tools = require(Actions:WaitForChild("Tools"))
local World = require(Actions:WaitForChild("World"))
local Handlers = ServerFolder:WaitForChild("Handlers")
local FlyServer = require(Handlers:WaitForChild("FlyServer"))

return {
	Bans = Bans,
	ClientEvents = ClientEvents,
	Effects = Effects,
	FlyServer = FlyServer,
	Loops = Loops,
	Messages = Messages,
	Players = Players,
	Ranks = Ranks,
	Server = Server,
	Structures = Structures,
	Tools = Tools,
	World = World,
}
