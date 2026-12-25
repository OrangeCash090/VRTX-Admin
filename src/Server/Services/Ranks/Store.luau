--[[
	Server/Services/Ranks/Store.luau
	Author: @orangecash

	This file reads and writes the persistent rank index stored in the
	DataStore, which backs the Ranks window list for offline players.

	Store.Load(table overrides): table - Returns the normalized rank index,
	deriving it from session overrides when DataStore persistence is disabled.

	Store.Update(
		int userId, int? level, string? userName, string actorName
	): bool - Writes or removes a rank index entry.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Config = require(Root:WaitForChild("Config"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Keys = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("Keys"))
local DataStore = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("DataStore"))

local Store = {}

local RANKS_KEY = Keys.Ranks

local function normalizeRankIndex(value)
	local out = {}

	if type(value) ~= "table" then
		return out
	end

	for key, entry in pairs(value) do
		if type(entry) == "table" then
			local userId = tonumber(entry.userId) or tonumber(key)
			local level = tonumber(entry.level)

			if userId and RankTypes.IsValid(level) then
				out[userId] = {
					name = tostring(entry.name or ("User " .. tostring(userId))),
					level = level,
				}
			end
		end
	end

	return out
end

function Store.Load(overrides)
	local stored = {}

	if Config.DataStore.Enabled then
		local ok, result = DataStore.Get(RANKS_KEY)

		if ok then
			stored = normalizeRankIndex(result)
		end
	else
		for userId, info in pairs(overrides or {}) do
			if info.stored ~= nil and RankTypes.IsValid(info.stored) then
				stored[userId] = {
					name = info.storedName or ("User " .. tostring(userId)),
					level = info.stored,
				}
			end
		end
	end

	return stored
end

function Store.Update(userId, level, userName, actorName)
	if not Config.DataStore.Enabled then
		return true
	end

	local key = tostring(userId)

	local ok, err = DataStore.UpdateProfile(RANKS_KEY, function(index)
		if level == nil then
			index[key] = nil
		else
			local existing = type(index[key]) == "table" and index[key] or {}

			index[key] = {
				userId = userId,
				name = userName or existing.name or ("User " .. key),
				level = level,
				updatedBy = tostring(actorName or "console"),
				updatedAt = os.time(),
			}
		end

		return index
	end)

	if not ok then
		warn("[VRTX Admin] failed to update rank list: " .. tostring(err))
		return false
	end

	return true
end

return Store
