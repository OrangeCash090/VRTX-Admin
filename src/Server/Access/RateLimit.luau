--[[
	Server/Access/RateLimit.luau
	Author: @orangecash

	This file provides a way to limit requests sent by a player
	through the use of buckets and time windows that track how
	many requests were made. Useful for exploit protection.

	RateLimit.CreateBucket(
		number window, number limit
	): function - Creates an isolated bucket that tracks hits per UserId over a
	time window and returns an allow(Player player): bool function.

	RateLimit.Allow(Player player): bool - Checks whether the player is still
	within the default Config.RateLimit bucket for the current window.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Config"))

local RateLimit = {}

function RateLimit.CreateBucket(window, limit)
	local buckets = {}

	Players.PlayerRemoving:Connect(function(player)
		buckets[player.UserId] = nil
	end)

	return function(player)
		if not player then return true end

		local userId = player.UserId
		local now = os.clock()
		local bucket = buckets[userId]

		if not bucket or now - bucket.start >= window then
			bucket = { start = now, count = 0 }
			buckets[userId] = bucket
		end

		bucket.count += 1
		return bucket.count <= limit
	end
end

local allowDefault = RateLimit.CreateBucket(Config.RateLimit.Window, Config.RateLimit.Count)

function RateLimit.Allow(player)
	return allowDefault(player)
end

return RateLimit
