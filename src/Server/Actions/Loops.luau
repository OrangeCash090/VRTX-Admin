--[[
	Server/Actions/Loops.luau
	Author: @orangecash

	This file runs repeating callbacks keyed by kind and player. Loops stop
	when they are told or if the player leaves.

	Loops.Key(string kind, Player player): string - Builds a key based on
	the kind and the player's userId.

	Loops.Start(
		string key, number interval, function callback
	): void - Stops any existing loop under the key and starts a new one that
	calls callback every interval seconds.

	Loops.Stop(string key): bool - Stops the loop registered under key and
	returns whether one was running.
]]--

local Players = game:GetService("Players")

local Loops = {}
local running = {}

function Loops.Key(kind, player)
	return kind .. "_" .. tostring(player.UserId)
end

function Loops.Start(key, interval, callback)
	Loops.Stop(key)

	local record = {}
	running[key] = record

	task.spawn(function()
		while running[key] == record do
			callback()
			task.wait(interval)
		end

		if running[key] == record then
			running[key] = nil
		end
	end)
end

function Loops.Stop(key)
	local existed = running[key] ~= nil
	running[key] = nil
	
	return existed
end

Players.PlayerRemoving:Connect(function(player)
	local id = "_" .. tostring(player.UserId)

	for key in pairs(running) do
		if string.sub(key, -#id) == id then
			running[key] = nil
		end
	end
end)

return Loops
