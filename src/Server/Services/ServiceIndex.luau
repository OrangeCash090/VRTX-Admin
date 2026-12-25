--[[
	Server/Services/ServiceIndex.luau
	Author: @orangecash

	This file indexes services and exposes them as a single table
	to commands through context.services.
]]--

local Services = script.Parent

local Bans = require(Services:WaitForChild("Moderation"):WaitForChild("Bans"))
local Character = require(Services:WaitForChild("Player"):WaitForChild("Character"))
local Effects = require(Services:WaitForChild("Player"):WaitForChild("Effects"))
local FlyServer = require(Services:WaitForChild("Player"):WaitForChild("FlyServer"))
local Loops = require(Services:WaitForChild("Player"):WaitForChild("Loops"))
local Messages = require(Services:WaitForChild("Messaging"):WaitForChild("Messages"))
local Ranks = require(Services:WaitForChild("Ranks"):WaitForChild("Ranks"))
local Respawn = require(Services:WaitForChild("Player"):WaitForChild("Respawn"))
local ServerLock = require(Services:WaitForChild("Access"):WaitForChild("ServerLock"))
local Structures = require(Services:WaitForChild("Player"):WaitForChild("Structures"))
local Targets = require(Services:WaitForChild("Player"):WaitForChild("Targets"))
local Teleport = require(Services:WaitForChild("Player"):WaitForChild("Teleport"))
local Tools = require(Services:WaitForChild("Player"):WaitForChild("Tools"))
local World = require(Services:WaitForChild("World"):WaitForChild("World"))

return {
	Bans = Bans,
	Effects = Effects,
	FlyServer = FlyServer,
	Loops = Loops,
	Messages = Messages,
	Players = Character,
	Ranks = Ranks,
	Respawn = Respawn,
	ServerLock = ServerLock,
	Structures = Structures,
	Targets = Targets,
	Teleport = Teleport,
	Tools = Tools,
	World = World,
}
