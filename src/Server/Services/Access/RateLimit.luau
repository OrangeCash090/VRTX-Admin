--[[
	Server/Services/Access/RateLimit.luau
	Author: @orangecash

	This file provides a way to limit requests sent by a player
	through the use of buckets and time windows that track how
	many requests were made. Useful for exploit protection.

	RateLimit.CreateBucket(
		number window, number limit
	): function - Creates an isolated bucket that tracks hits per UserId over a
	time window and returns an allow(Player player): bool function.

	RateLimit.CreateCooldown(
		number seconds
	): function - Creates a per-UserId cooldown and returns a function
	allow(Player player): (bool, number) whose second result is the remaining
	cooldown in seconds when the action is refused.

	RateLimit.Allow(Player player): bool - Checks whether the player is still
	within the default Config.RateLimit bucket for the current window.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Config"))
local Lifecycle = require(script.Parent.Parent:WaitForChild("Lifecycle"))

local RateLimit = {}

function RateLimit.CreateBucket(window, limit)
	local buckets = {}

	Lifecycle.OnLeave(function(player)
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

function RateLimit.CreateCooldown(seconds)
	seconds = math.max(0, tonumber(seconds) or 0)

	local readyAt = {}

	Lifecycle.OnLeave(function(player)
		readyAt[player.UserId] = nil
	end)

	return function(player)
		if not player then return true, 0 end

		local userId = player.UserId
		local now = os.clock()
		local at = readyAt[userId]

		if at and now < at then
			return false, at - now
		end

		readyAt[userId] = now + seconds
		return true, 0
	end
end

RateLimit.Allow = RateLimit.CreateBucket(Config.RateLimit.Window, Config.RateLimit.Count)

return RateLimit
