--[[
	Server/Services/Access/Permissions.luau
	Author: @orangecash

	This file deals with everything permission-related in VRTX Admin. It has
	helper functions for seeing if a rank can do something, deals with
	level-related math, loads ranks from the DataStore, and checks rank-related
	operations with the Config.

	Permissions.GetConfigLevel(
		string identifier, int userId
	): int - Gets a player's level from Config.Levels only, ignoring stored
	and temporary overrides.

	Permissions.IsConfigTopRank(
		string? name, int? userId
	): bool - Returns whether the name or UserId matches an entry in the Config
	as the highest rank.

	Permissions.ApplyOverrides(
		int base, int? stored, int? temp
	): int - Returns the effective level from a base level plus the stored
	and temporary overrides.

	Permissions.Load(Player player): int - Loads and caches a player's level,
	fetching their stored rank override from the DataStore when needed.

	Permissions.GetLevel(Player player): int - Returns the player's cached
	level, loading it first if necessary.

	Permissions.GetConfiguredLevel(
		string identifier, int userId
	): int - Returns the effective level for a player identifier using Config
	data and cached overrides without needing an online Player.

	Permissions.Can(Player player, int? level): bool - Returns whether the
	player can do something based on the minimum level.

	Permissions.CanTarget(Player executor, Player? target): bool - Returns
	whether the executor can target another player based on
	TargetOthersMinLevel.

	Permissions.CanUseMassTarget(Player executor): bool - Returns whether the
	executor can use the "all" and "others" targets based on
	MassTargetMinLevel.

	Permissions.CanModerate(
		Player executor, Player? target
	): bool - Returns whether the executor's rank is strictly higher than the
	target's rank. Used for moderation commands.

	Permissions.GetOverrides(): table - Returns a copy of every cached stored
	and temporary rank override based on UserId.

	Permissions.SetStoredLevel(
		int userId, int? level, string? actorName, string? userName
	): (bool, string?) - Sets a rank override (or clears it when level is
	nil), updates the cache, and applies the new effective level to an online
	player.

	Permissions.SetTempLevel(
		int userId, int? level, string? userName
	): (bool, string?) - Sets a server-only rank override for a player
	without writing to the DataStore, rejecting ranks that would not raise the
	player above their persistent or Config rank.

	Permissions.ClearRank(
		int userId, string? actorName
	): (bool, bool | string?) - Removes both stored and temporary overrides for a
	player. Also returns whether a temporary override was present.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Config = require(Root:WaitForChild("Config"))
local Keys = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("Keys"))
local DataStore = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("DataStore"))

local Permissions = {}

local topLevel = RankTypes.Highest
local topRankName = RankTypes.GetName(topLevel)

local topRankUserIds = {}
local topRankNames = {}

local records = {}

local function recordFor(userId)
	local record = records[userId]

	if not record then
		record = {}
		records[userId] = record
	end

	return record
end

local function matches(entry, name, userId)
	if type(entry) == "number" then
		return userId ~= nil and entry == userId
	end

	if type(entry) == "string" then
		local entryId = tonumber(entry)

		if entryId then
			return userId ~= nil and entryId == userId
		end

		return name ~= nil and name:lower() == entry:lower()
	end

	return false
end

function Permissions.TierEntries(tier)
	return tier.Users or tier.UserIds or {}
end

local function addTopRankEntry(entry)
	if type(entry) == "number" then
		topRankUserIds[entry] = true
	elseif type(entry) == "string" then
		local entryId = tonumber(entry)

		if entryId then
			topRankUserIds[entryId] = true
		else
			topRankNames[entry:lower()] = entry
		end
	end
end

local function rebuildTopRankCache()
	topRankUserIds = {}
	topRankNames = {}

	for _, tier in ipairs(Config.Levels) do
		if type(tier.Level) == "number" and tier.Level >= topLevel then
			for _, entry in ipairs(Permissions.TierEntries(tier)) do
				addTopRankEntry(entry)
			end
		end
	end
end

local function markTopRankId(userId)
	if type(userId) == "number" then
		topRankUserIds[userId] = true
	end
end

local function computeLevelFor(name, userId)
	local best = Config.DefaultLevel

	for _, tier in ipairs(Config.Levels) do
		if tier.Level > best then
			for _, entry in ipairs(Permissions.TierEntries(tier)) do
				if matches(entry, name, userId) then
					best = tier.Level
					break
				end
			end
		end
	end

	return best
end

local function computeLevel(player)
	local level = computeLevelFor(player.Name, player.UserId)

	if level >= topLevel then
		markTopRankId(player.UserId)
	end

	return level
end

local function cleanOverride(value)
	value = tonumber(value)

	if value and value < topLevel and RankTypes.IsValid(value) then
		return value
	end

	return nil
end

local function effectiveLevel(base, stored, temp)
	local level = base
	stored = cleanOverride(stored)

	if stored and stored > level then
		level = stored
	end

	temp = cleanOverride(temp)

	if temp and temp > level then
		level = temp
	end

	return level
end

local function loadStoredOverride(userId)
	local record = records[userId]

	if record and record.storedLoaded then
		return record.stored
	end

	if not Config.DataStore.Enabled then
		record = recordFor(userId)
		record.storedLoaded = true
		
		return record.stored
	end

	local ok, profile = DataStore.Get(Keys.User(userId))
	if not ok then return nil end

	local stored = if type(profile) == "table" then cleanOverride(profile.rankOverride) else nil
	record = recordFor(userId)
	record.stored = stored
	record.storedLoaded = true

	return stored
end

local function validateLevel(level)
	if level == nil then
		return true, nil
	end

	level = tonumber(level)

	if not level or level ~= math.floor(level) or not RankTypes.IsValid(level) then
		return false, nil
	end

	return true, level
end

local function protectedTarget(userId, userName)
	local player = Players:GetPlayerByUserId(userId)

	if (player and computeLevel(player) >= topLevel) or Permissions.IsConfigTopRank(userName, userId) then
		return player, "the " .. topRankName .. " rank cannot be modified"
	end

	return player, nil
end

local function prepareChange(userId, level, userName)
	userId = tonumber(userId)

	if not userId then
		return nil, "invalid user id"
	end

	local valid, normalized = validateLevel(level)

	if not valid then
		return nil, "invalid rank level"
	end

	level = normalized

	if level ~= nil and level >= topLevel then
		return nil, "the " .. topRankName .. " rank is defined only in Config"
	end

	local player, protected = protectedTarget(userId, userName)

	if protected then
		return nil, protected
	end

	return { userId = userId, level = level, player = player }
end

local function persistOverride(userId, level, actorName, userName)
	local ok, result = DataStore.UpdateProfile(Keys.User(userId), function(profile)
		profile.version = 1
		profile.rankOverride = level

		if userName ~= nil then
			profile.name = tostring(userName)
		end

		profile.updatedBy = tostring(actorName or "console")
		profile.updatedAt = os.time()
		return profile
	end)

	if not ok then
		return false, result
	end

	return true
end

local function applyLevel(record, player, stored, temp)
	if not player then return end

	record.level = effectiveLevel(computeLevel(player), stored, temp)
	record.loaded = true
end

function Permissions.IsConfigTopRank(name, userId)
	if userId and topRankUserIds[userId] then
		return true
	end

	if type(name) == "string" and name ~= "" and topRankNames[name:lower()] then
		return true
	end

	return false
end

function Permissions.GetConfigLevel(identifier, userId)
	userId = tonumber(userId)

	local name = tostring(identifier or "")
	local level = computeLevelFor(name, userId)

	if Permissions.IsConfigTopRank(if name ~= "" then name else nil, userId) then
		level = math.max(level, topLevel)
	end

	return level
end

function Permissions.ApplyOverrides(base, stored, temp)
	return effectiveLevel(base, stored, temp)
end

function Permissions.Load(player)
	if not player then
		return Config.DefaultLevel
	end

	local userId = player.UserId
	local record = recordFor(userId)

	if record.loaded then
		return record.level
	end

	if record.loading then
		while record.loading do
			task.wait()
		end

		return record.level or computeLevel(player)
	end

	record.loading = true

	local base = computeLevel(player)
	local stored = loadStoredOverride(userId)
	local level = effectiveLevel(base, stored, record.temp)

	if player.Parent == Players then
		record.level = level
		record.loaded = true
	end

	record.loading = false
	return level
end

function Permissions.GetLevel(player)
	if not player then
		return Config.DefaultLevel
	end

	local record = records[player.UserId]

	if record and record.loaded then
		return record.level
	end

	return Permissions.Load(player)
end

function Permissions.GetConfiguredLevel(identifier, userId)
	local base = Permissions.GetConfigLevel(identifier, userId)
	userId = tonumber(userId)

	if not userId then
		return base
	end

	local record = records[userId]
	local stored = loadStoredOverride(userId)

	return effectiveLevel(base, stored, record and record.temp or nil)
end

function Permissions.Can(player, level)
	return Permissions.GetLevel(player) >= (level or 0)
end

function Permissions.CanTarget(executor, target)
	if target == nil or target == executor then return true end
	return Permissions.GetLevel(executor) >= Config.TargetOthersMinLevel
end

function Permissions.CanUseMassTarget(executor)
	if not executor then return true end
	return Permissions.GetLevel(executor) >= Config.MassTargetMinLevel
end

function Permissions.CanModerate(executor, target)
	if not executor or not target or target == executor then return true end
	return Permissions.GetLevel(executor) > Permissions.GetLevel(target)
end

function Permissions.GetOverrides()
	local out = {}

	for userId, record in pairs(records) do
		if record.stored ~= nil or record.temp ~= nil then
			out[userId] = {
				stored = record.stored,
				storedName = record.storedName,
				temp = record.temp,
				tempName = record.tempName,
			}
		end
	end

	return out
end

function Permissions.SetStoredLevel(userId, level, actorName, userName)
	local change, err = prepareChange(userId, level, userName)

	if not change then
		return false, err
	end

	userId = change.userId
	level = change.level

	if Config.DataStore.Enabled then
		local ok, result = persistOverride(userId, level, actorName, userName)

		if not ok then
			return false, "failed to save rank: " .. tostring(result)
		end
	end

	local record = recordFor(userId)
	record.stored = level
	record.storedLoaded = true

	if userName ~= nil then
		record.storedName = tostring(userName)
	elseif level == nil then
		record.storedName = nil
	end

	record.temp = nil
	record.tempName = nil
	applyLevel(record, change.player, level, nil)

	return true
end

function Permissions.SetTempLevel(userId, level, userName)
	local change, err = prepareChange(userId, level, userName)

	if not change then
		return false, err
	end

	userId = change.userId
	level = change.level

	local stored = loadStoredOverride(userId)

	if level ~= nil then
		local base = if change.player
			then computeLevel(change.player)
			else computeLevelFor(userName or "", userId)

		local baseline = effectiveLevel(base, stored, nil)
		local record = records[userId]
		local current = effectiveLevel(baseline, nil, record and record.temp or nil)

		if level <= baseline then
			if level == baseline then
				return false, "that player is already " .. RankTypes.GetName(level)
			end

			return false, "temporary ranks cannot lower a player's rank"
		end

		if level == current then
			return false, "that player is already " .. RankTypes.GetName(level)
		end
	end

	local record = recordFor(userId)
	record.temp = level

	if level == nil then
		record.tempName = nil
	elseif userName ~= nil then
		record.tempName = tostring(userName)
	end

	if change.player then
		applyLevel(record, change.player, stored, level)
	end

	return true
end

function Permissions.ClearRank(userId, actorName)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	local player, protected = protectedTarget(userId, nil)

	if protected then
		return false, protected
	end

	local record = recordFor(userId)
	local hadTemp = record.temp ~= nil

	if Config.DataStore.Enabled then
		local ok, result = persistOverride(userId, nil, actorName, nil)

		if not ok then
			return false, "failed to remove rank: " .. tostring(result)
		end
	end

	record.stored = nil
	record.storedLoaded = true
	record.storedName = nil
	record.temp = nil
	record.tempName = nil

	applyLevel(record, player, nil, nil)
	return true, hadTemp
end

rebuildTopRankCache()

task.spawn(function()
	for _, name in pairs(topRankNames) do
		local ok, resolved = pcall(function()
			return Players:GetUserIdFromNameAsync(name)
		end)

		if ok and resolved then
			markTopRankId(resolved)
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	task.spawn(Permissions.Load, player)
end)

for _, player in ipairs(Players:GetPlayers()) do
	task.defer(Permissions.Load, player)
end

Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId
	local record = records[userId]

	if record then
		record.level = nil
		record.loaded = nil
	end
end)

return Permissions
