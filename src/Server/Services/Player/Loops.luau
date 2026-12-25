--[[
	Server/Services/Player/Loops.luau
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

	Loops.Command(table spec): table - Builds a command definition for a
	looping character action from a spec containing Name, Aliases, Category,
	Description, Level, Action ("start" or "stop"), Key, Interval and Method.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Command = require(Shared:WaitForChild("Core"):WaitForChild("Command"))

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
	end)
end

function Loops.Stop(key)
	local existed = running[key] ~= nil
	running[key] = nil

	return existed
end

function Loops.Command(spec)
	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = spec.Category,
		Description = spec.Description,
		Level = spec.Level,
		Params = spec.Params or {
			{ Name = "targets", Type = "players" },
		},
		Run = function(context, params)
			local loops = context.services.Loops
			local actions = context.services.Players
			local method = if spec.Method then actions[spec.Method] else nil

			for _, player in ipairs(params.targets) do
				local key = loops.Key(spec.Key, player)

				if spec.Action == "start" then
					loops.Start(key, spec.Interval, function()
						method(player)
					end)
				else
					loops.Stop(key)
				end
			end

			return true
		end,
	})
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
