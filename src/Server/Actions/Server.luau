--[[
	Server/Actions/Server.luau
	Author: @orangecash

	This file tracks the server lock state and kicks players below Mod who join
	while the server is locked.

	Server.SetLocked(bool value): void - Sets whether the server is locked to
	new players below Mod.

	Server.IsLocked(): bool - Returns whether the server is currently locked.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))

local Server = {}
local locked = false

function Server.SetLocked(value)
	locked = value == true
end

function Server.IsLocked()
	return locked
end

local function enforce(player)
	if locked and not Permissions.Can(player, Rank.Mod) then
		player:Kick("Server is locked")
	end
end

Players.PlayerAdded:Connect(enforce)

for _, player in ipairs(Players:GetPlayers()) do
	task.defer(enforce, player)
end

return Server
