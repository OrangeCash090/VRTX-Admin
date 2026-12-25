--[[
	Server/Services/Access/ServerLock.luau
	Author: @orangecash

	This file tracks the server lock state and the session-only whitelist, and
	kicks players who join while the server is locked unless they are
	whitelisted or have a rank above Admin.

	ServerLock.SetLocked(bool value): void - Sets whether the server is locked.

	ServerLock.IsLocked(): bool - Returns whether the server is currently
	locked.

	ServerLock.IsWhitelisted(Player player): bool - Returns whether the player
	is on the server lock whitelist.

	ServerLock.AddWhitelist(int userId): (bool, string?) - Adds a user to the
	server lock whitelist.

	ServerLock.RemoveWhitelist(
		int userId
	): (bool, bool | string?) - Removes a user from the whitelist and also
	returns whether they were on it.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Permissions = require(script.Parent:WaitForChild("Permissions"))

local ServerLock = {}
local locked = false
local whitelisted = {}

function ServerLock.SetLocked(value)
	locked = value == true
end

function ServerLock.IsLocked()
	return locked
end

function ServerLock.IsWhitelisted(player)
	if not player then return false end
	return whitelisted[tostring(player.UserId)] == true
end

function ServerLock.AddWhitelist(userId)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	local key = tostring(userId)

	if whitelisted[key] then
		return false, "that player is already whitelisted"
	end

	whitelisted[key] = true
	return true
end

function ServerLock.RemoveWhitelist(userId)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	local key = tostring(userId)
	local existed = whitelisted[key] == true

	whitelisted[key] = nil
	return true, existed
end

local function enforce(player)
	if not locked then return end
	if ServerLock.IsWhitelisted(player) then return end
	if Permissions.GetLevel(player) >= RankTypes.Admin then return end

	player:Kick("Server is locked")
end

Players.PlayerAdded:Connect(enforce)

for _, player in ipairs(Players:GetPlayers()) do
	task.defer(enforce, player)
end

return ServerLock
