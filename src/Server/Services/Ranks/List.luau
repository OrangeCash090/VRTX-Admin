--[[
	Server/Services/Ranks/List.luau
	Author: @orangecash

	This file builds the cached rank list shown by the Ranks window,
	combining online players, stored and temporary overrides, and Config.Levels
	entries.

	List.Get(): table - Returns the cached ranks table.

	List.Invalidate(): void - Clears the cached ranks table.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Config = require(Root:WaitForChild("Config"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))
local Targets = require(script.Parent.Parent:WaitForChild("Player"):WaitForChild("Targets"))
local Store = require(script.Parent:WaitForChild("Store"))

local List = {}

local RANKS_CACHE_LIMIT = 5

local ranksCache = nil
local ranksCacheAt = 0

local function addEntry(entries, byId, userId, name, level, temporary)
	if type(level) ~= "number" or level <= Config.DefaultLevel then
		return
	end

	if userId then
		local existing = byId[userId]

		if existing then
			if level > existing.level then
				existing.level = level
			end

			existing.temporary = existing.temporary or temporary == true

			if type(name) == "string" and name ~= "" and (existing.name == nil or existing.name == "") then
				existing.name = name
			end

			return
		end

		local entry = {
			userId = userId,
			name = if type(name) == "string" and name ~= "" then name else ("User " .. tostring(userId)),
			level = level,
			temporary = temporary == true,
		}

		byId[userId] = entry
		table.insert(entries, entry)
		return
	end

	local key = string.lower(tostring(name or ""))
	if key == "" then return end

	for _, entry in ipairs(entries) do
		if string.lower(tostring(entry.name or "")) == key then
			if level > entry.level then
				entry.level = level
			end

			entry.temporary = entry.temporary or temporary == true
			return
		end
	end

	table.insert(entries, {
		name = tostring(name),
		level = level,
		temporary = temporary == true,
	})
end

local function addEffectiveEntry(entries, byId, userId, name, storedLevel, temp)
	local base = Permissions.GetConfigLevel(name, userId)
	local baseline = Permissions.ApplyOverrides(base, storedLevel, nil)
	local level = Permissions.ApplyOverrides(base, storedLevel, temp)

	addEntry(entries, byId, userId, name, level, temp ~= nil and level > baseline)
end

local function addOnlinePlayers(entries, byId, overrides, stored)
	for _, player in ipairs(Players:GetPlayers()) do
		local userId = player.UserId
		local info = overrides[userId]
		local storedEntry = stored[userId]
		local storedLevel = if storedEntry then storedEntry.level elseif info then info.stored else nil
		local temp = if info then info.temp else nil

		addEffectiveEntry(entries, byId, userId, player.Name, storedLevel, temp)
	end
end

local function addStoredEntries(entries, byId, overrides, stored)
	for userId, info in pairs(stored) do
		if not byId[userId] then
			local record = overrides[userId]
			local temp = if record then record.temp else nil
			local name = Targets.ResolveName(userId, info.name)

			addEffectiveEntry(entries, byId, userId, name, info.level, temp)
		end
	end
end

local function addTempEntries(entries, byId, overrides, stored)
	for userId, info in pairs(overrides) do
		if info.temp ~= nil and not byId[userId] then
			local storedEntry = stored[userId]
			local fallback = info.tempName or (storedEntry and storedEntry.name)
			local name = Targets.ResolveName(userId, fallback)
			local storedLevel = if storedEntry then storedEntry.level else info.stored

			addEffectiveEntry(entries, byId, userId, name, storedLevel, info.temp)
		end
	end
end

local function fallbackName(existing, info, storedEntry)
	if existing and existing.name then
		return existing.name
	end

	if info then
		local name = info.storedName or info.tempName
		if name then return name end
	end

	return storedEntry and storedEntry.name
end

local function addConfigEntries(entries, byId, overrides, stored)
	for _, tier in ipairs(Config.Levels) do
		if type(tier.Level) == "number" then
			local users = Permissions.TierEntries(tier)

			for _, entry in ipairs(users) do
				local userId = nil
				local name = nil

				if type(entry) == "number" then
					userId = entry
				elseif type(entry) == "string" then
					local numeric = tonumber(entry)

					if numeric then
						userId = numeric
					else
						name = entry
					end
				end

				if userId then
					local existing = byId[userId]
					local info = overrides[userId]
					local fallback = fallbackName(existing, info, stored[userId])
					local display = Targets.ResolveName(userId, fallback)

					addEntry(entries, byId, userId, display, tier.Level, false)
				elseif name then
					addEntry(entries, byId, nil, name, tier.Level, false)
				end
			end
		end
	end
end

function List.Get()
	local now = os.clock()

	if ranksCache and now - ranksCacheAt < RANKS_CACHE_LIMIT then
		return ranksCache
	end

	local overrides = Permissions.GetOverrides()
	local stored = Store.Load(overrides)
	local entries = {}
	local byId = {}

	addOnlinePlayers(entries, byId, overrides, stored)
	addStoredEntries(entries, byId, overrides, stored)
	addTempEntries(entries, byId, overrides, stored)
	addConfigEntries(entries, byId, overrides, stored)

	local list = {}

	for _, entry in ipairs(entries) do
		table.insert(list, {
			Name = entry.name,
			UserId = entry.userId,
			Level = entry.level,
			Rank = RankTypes.GetName(entry.level),
			Temporary = entry.temporary == true,
		})
	end

	table.sort(list, function(a, b)
		if a.Level ~= b.Level then
			return a.Level > b.Level
		end

		return string.lower(tostring(a.Name or "")) < string.lower(tostring(b.Name or ""))
	end)

	ranksCache = list
	ranksCacheAt = os.clock()

	return list
end

function List.Invalidate()
	ranksCache = nil
	ranksCacheAt = 0
end

Players.PlayerAdded:Connect(function()
	List.Invalidate()
end)

Players.PlayerRemoving:Connect(function()
	List.Invalidate()
end)

return List
