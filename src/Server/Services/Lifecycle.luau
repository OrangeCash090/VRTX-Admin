--[[
	Server/Services/Lifecycle.luau
	Author: @orangecash

	This file centralizes per-player lifecycle hooks so services share one
	PlayerAdded/PlayerRemoving event and clean up CharacterAdded connections.

	Lifecycle.Track(table options): void - Registers per-player hooks with
	optional onCharacterAdded(player, character) and onLeave(player) callbacks.

	Lifecycle.OnLeave(function callback): void - Registers a callback invoked
	with each player as they leave.
]]--

local Players = game:GetService("Players")

local Lifecycle = {}

local entries = {}
local leaveCallbacks = {}

local function connectCharacter(entry, player)
	if not entry.onCharacterAdded then return end

	entry.connections[player] = player.CharacterAdded:Connect(function(character)
		entry.onCharacterAdded(player, character)
	end)
end

function Lifecycle.Track(options)
	local entry = {
		onCharacterAdded = options.onCharacterAdded,
		onLeave = options.onLeave,
		connections = setmetatable({}, { __mode = "k" }),
	}

	table.insert(entries, entry)

	for _, player in ipairs(Players:GetPlayers()) do
		connectCharacter(entry, player)
	end
end

function Lifecycle.OnLeave(callback)
	if type(callback) == "function" then
		table.insert(leaveCallbacks, callback)
	end
end

Players.PlayerAdded:Connect(function(player)
	for _, entry in ipairs(entries) do
		connectCharacter(entry, player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	for _, entry in ipairs(entries) do
		local connection = entry.connections[player]

		if connection then
			connection:Disconnect()
			entry.connections[player] = nil
		end

		if entry.onLeave then
			pcall(entry.onLeave, player)
		end
	end

	for _, callback in ipairs(leaveCallbacks) do
		pcall(callback, player)
	end
end)

return Lifecycle
