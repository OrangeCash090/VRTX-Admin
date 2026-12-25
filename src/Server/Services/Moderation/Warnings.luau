--[[
	Server/Services/Moderation/Warnings.luau
	Author: @orangecash

	This file stores per-user warnings in the DataStore profile
	with a cache and fallback when persistence is disabled.

	Warnings.Add(
		int userId, string? userName, string? actorName, string? reason
	): (bool, string?) - Adds a warning for a user, persisting the profile when
	the DataStore is enabled and capping the list at Config.LogLimit.

	Warnings.Remove(
		int userId, string reason
	): (bool, string?) - Removes the most recent warning whose reason matches.

	Warnings.Clear(int userId): (bool, string?) - Removes all warnings from a
	user.

	Warnings.Entries(int userId): table - Returns the user's warning entries
	with time, actor, reason, userId and targetName fields.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Config = require(Root:WaitForChild("Config"))
local Keys = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("Keys"))
local DataStore = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("DataStore"))

local Warnings = {}
local byUser = {}
local fetchedAt = {}
local RECORD_TTL = 5

local function normalizeEntries(list)
	local entries = {}

	if type(list) == "table" then
		for _, entry in ipairs(list) do
			if type(entry) == "table" then
				table.insert(entries, {
					time = tonumber(entry.time) or 0,
					actor = tostring(entry.actor or "console"),
					reason = tostring(entry.reason or ""),
				})
			end
		end
	end

	return entries
end

local function normalizeRecord(userId, value)
	if type(value) ~= "table" then
		return nil
	end

	return {
		name = tostring(value.name or ("User " .. tostring(userId))),
		entries = normalizeEntries(value.warnings),
	}
end

local function cacheRecord(userId, result)
	local normalized = normalizeRecord(userId, result)

	if normalized then
		byUser[userId] = normalized
	end

	fetchedAt[userId] = os.clock()
	return normalized
end

local function reasonMatches(entry, reasonLower)
	return string.lower(tostring(entry.reason or "")) == reasonLower
end

function Warnings.Add(userId, userName, actorName, reason)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	local entry = {
		time = os.time(),
		actor = tostring(actorName or "console"),
		reason = tostring(reason or ""),
	}

	local name = tostring(userName or ("User " .. tostring(userId)))
	local record = byUser[userId] or { name = name, entries = {} }

	if Config.DataStore.Enabled then
		local ok, result = DataStore.UpdateProfile(Keys.User(userId), function(profile)
			profile.version = 1
			profile.name = name

			local list = normalizeEntries(profile.warnings)
			table.insert(list, entry)

			while #list > Config.LogLimit do
				table.remove(list, 1)
			end

			profile.warnings = list
			return profile
		end)

		if not ok then
			return false, "failed to save warning: " .. tostring(result)
		end

		if not cacheRecord(userId, result) then
			table.insert(record.entries, entry)
			record.name = name
			byUser[userId] = record
		end
	else
		table.insert(record.entries, entry)
		record.name = name

		while #record.entries > Config.LogLimit do
			table.remove(record.entries, 1)
		end

		byUser[userId] = record
	end

	return true
end

function Warnings.Remove(userId, reason)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	local reasonLower = string.lower(tostring(reason or ""))

	if reasonLower == "" then
		return false, "invalid warning reason"
	end

	if Config.DataStore.Enabled then
		local found = false

		local ok, result = DataStore.UpdateProfile(Keys.User(userId), function(profile)
			found = false

			if type(profile.warnings) ~= "table" then
				return nil
			end

			local list = normalizeEntries(profile.warnings)

			for index = #list, 1, -1 do
				if reasonMatches(list[index], reasonLower) then
					table.remove(list, index)
					found = true
					break
				end
			end

			if not found then
				return nil
			end

			profile.warnings = list
			return profile
		end)

		if not ok then
			return false, "failed to remove warning: " .. tostring(result)
		end

		if not found or result == nil then
			return false, "no warning with that reason was found"
		end

		cacheRecord(userId, result)
		return true
	end

	local record = byUser[userId]

	if not record then
		return false, "no warning with that reason was found"
	end

	for index = #record.entries, 1, -1 do
		if reasonMatches(record.entries[index], reasonLower) then
			table.remove(record.entries, index)
			return true
		end
	end

	return false, "no warning with that reason was found"
end

function Warnings.Clear(userId)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	if Config.DataStore.Enabled then
		local had = false

		local ok, result = DataStore.UpdateProfile(Keys.User(userId), function(profile)
			had = false

			if type(profile.warnings) ~= "table" or #profile.warnings == 0 then
				return nil
			end

			had = true
			profile.warnings = {}

			return profile
		end)

		if not ok then
			return false, "failed to clear warnings: " .. tostring(result)
		end

		if not had or result == nil then
			return false, "that player has no warnings"
		end

		cacheRecord(userId, result)
		return true
	end

	local record = byUser[userId]

	if not record or #record.entries == 0 then
		return false, "that player has no warnings"
	end

	record.entries = {}
	return true
end

local function loadRecord(userId)
	local record = byUser[userId]

	if Config.DataStore.Enabled then
		local now = os.clock()
		local fetched = fetchedAt[userId]

		if fetched and now - fetched < RECORD_TTL then
			return record
		end

		local ok, result = DataStore.Get(Keys.User(userId))

		if ok then
			record = normalizeRecord(userId, result)
			byUser[userId] = record
		end

		fetchedAt[userId] = os.clock()
	end

	return record
end

function Warnings.Entries(userId)
	userId = tonumber(userId)
	if not userId then return {} end

	local record = loadRecord(userId)
	if not record then return {} end

	local out = {}

	for index, entry in ipairs(record.entries) do
		table.insert(out, {
			number = index,
			time = entry.time,
			actor = entry.actor,
			reason = entry.reason,
			userId = userId,
			targetName = record.name,
		})
	end

	return out
end

return Warnings
