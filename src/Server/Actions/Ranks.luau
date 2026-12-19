--[[
	Server/Actions/Ranks.luau
	Author: @orangecash

	This file handles rank management, persistent and temporary rank changes, 
	rank-related notifications, and list creation for the Ranks window and RPC 
	endpoint.

	Ranks.SetNotifier(function? callback): void - Registers the callback used to
	send notifications to clients and flushes welcome and queued notifications
	for ready players.

	Ranks.MarkClientReady(Player player): void - Marks a player's client as
	ready to receive notifications, sends a welcome notification if they have a
	rank, and flushes queued messages.

	Ranks.SetStored(
		table context, string targetText, int? level
	): (bool, string?) - Persists a rank override for an online or offline
	target through Permissions, updates the rank index, and notifies the target
	if online.

	Ranks.SetPersistent(
		table context, string targetText, int? level
	): (bool, string?) - Applies a persistent rank change to a resolved target
	that the executor is allowed to modify.

	Ranks.SetTemp(
		table context, string targetText, int? level
	): (bool, string?) - Applies a temporary rank change without
	persisting it, rejecting ranks that would not raise the target's rank.

	Ranks.Unset(
		table context, string targetText, int expectedLevel, string rankName
	): (bool, string?) - Clears the target's rank only when their current level
	matches expectedLevel.

	Ranks.Clear(
		table context, string targetText
	): (bool, string?) - Clears any stored or temporary rank override from a
	target that has a rank above the default.

	Ranks.List(): table - Returns the cached ranks table combining online
	players, stored overrides, temporary ranks, and Config.Levels entries.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))
local Server = script.Parent.Parent
local Data = Server:WaitForChild("Data")
local Config = require(Root:WaitForChild("Config"))
local DataStore = require(Data:WaitForChild("DataStore"))
local Permissions = require(Server:WaitForChild("Access"):WaitForChild("Permissions"))
local PlayerActions = require(script.Parent:WaitForChild("Players"))

local Ranks = {}

local RANKS_KEY = "ranks"
local RANKS_CACHE_LIMIT = 5

local ranksCache = nil
local ranksCacheAt = 0

local notifier = nil
local clientReady = {}
local welcomed = {}
local pendingNotifications = {}

local function invalidateRanksCache()
	ranksCache = nil
	ranksCacheAt = 0
end

local function articleFor(name)
	local first = string.lower(string.sub(tostring(name or ""), 1, 1))

	if first == "a" or first == "e" or first == "i" or first == "o" or first == "u" then
		return "an"
	end

	return "a"
end

local function queueOrSend(player, payload)
	if not player then
		return false
	end

	local userId = player.UserId

	if notifier and clientReady[userId] then
		return notifier(player, payload) == true
	end

	local queue = pendingNotifications[userId]

	if not queue then
		queue = {}
		pendingNotifications[userId] = queue
	end

	table.insert(queue, payload)
	return false
end

local function flushNotifications(player)
	if not notifier or not player then
		return
	end

	local userId = player.UserId
	local queue = pendingNotifications[userId]

	if not queue then
		return
	end

	pendingNotifications[userId] = nil

	for _, payload in ipairs(queue) do
		pcall(notifier, player, payload)
	end
end

local function notifyRankChange(player, actorName, level, header)
	queueOrSend(player, {
		kind = "showwindow",
		window = "NotifyGUI",
		message = string.format(
			"Your rank was changed by %s to %s.",
			tostring(actorName or "the server"),
			Rank.GetName(level)
		),
		header = header or "Rank Change",
		title = "Notification",
		severity = "neutral",
		anonymous = true,
	})
end

local function maybeWelcome(player)
	if not player then
		return
	end

	local userId = player.UserId

	if welcomed[userId] then
		return
	end

	welcomed[userId] = true

	local level = Permissions.GetLevel(player)

	if level <= Config.DefaultLevel then
		return
	end

	local rankName = Rank.GetName(level)

	queueOrSend(player, {
		kind = "showwindow",
		window = "NotifyGUI",
		message = "You are " .. articleFor(rankName) .. " " .. rankName .. "!",
		header = "Welcome",
		title = "Notification",
		severity = "neutral",
		anonymous = true,
	})
end

function Ranks.SetNotifier(callback)
	notifier = if type(callback) == "function" then callback else nil

	if not notifier then
		return
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if clientReady[player.UserId] then
			maybeWelcome(player)
			flushNotifications(player)
		end
	end
end

function Ranks.MarkClientReady(player)
	if not player then
		return
	end

	local userId = player.UserId

	if clientReady[userId] then
		return
	end

	clientReady[userId] = true
	maybeWelcome(player)
	flushNotifications(player)
end

local function updateRankIndex(userId, level, userName, actorName)
	invalidateRanksCache()

	if not Config.DataStore.Enabled then
		return true
	end

	local key = tostring(userId)

	local ok, err = DataStore.Update(RANKS_KEY, function(old)
		local index = type(old) == "table" and old or {}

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

local function resolveTarget(context, targetText)
	local userId, err = PlayerActions.ResolveUserId(targetText, context.executor, context.notify)

	if not userId then
		return nil, err
	end

	local online = Players:GetPlayerByUserId(userId)

	if online then
		return {
			userId = userId,
			player = online,
			level = Permissions.GetLevel(online),
			name = online.Name,
		}
	end

	local targetId = PlayerActions.ParseUserId(targetText)
	local identifier = if targetId then "" else tostring(targetText)

	return {
		userId = userId,
		player = nil,
		level = Permissions.GetConfiguredLevel(identifier, userId),
		name = if targetId then nil else tostring(targetText),
	}
end

local function canTouch(context, target)
	if target.level >= Rank.Highest then
		return false, "the " .. Rank.GetName(Rank.Highest) .. " rank cannot be modified"
	end

	if target.level >= Permissions.GetLevel(context.executor) then
		return false, "you cannot modify a player with the same or higher rank"
	end

	return true
end

local function withTarget(context, targetText, callback)
	local target, err = resolveTarget(context, targetText)

	if not target then
		return false, err
	end

	local allowed, denied = canTouch(context, target)

	if not allowed then
		return false, denied
	end

	return callback(target)
end

local function currentLevel(player)
	return if player then Permissions.GetLevel(player) else nil
end

local function notifyLevelChange(player, oldLevel, actorName, newLevel, header)
	if player and oldLevel ~= nil and newLevel ~= oldLevel then
		notifyRankChange(player, actorName, newLevel, header)
	end
end

local function clearTarget(context, target)
	local actorName = context.executor.Name
	local oldLevel = currentLevel(target.player)
	local ok, result = Permissions.ClearRank(target.userId, actorName)

	if not ok then
		return false, result or "failed to remove rank"
	end

	updateRankIndex(target.userId, nil, nil, actorName)

	local header = if result == true then "Temp Rank Change" else "Rank Change"
	notifyLevelChange(target.player, oldLevel, actorName, currentLevel(target.player), header)
	return true
end

function Ranks.SetStored(context, targetText, level)
	local actorName = context.executor.Name
	local userId, err = PlayerActions.ResolveUserId(targetText, context.executor, context.notify)

	if not userId then
		return false, err
	end

	local online = Players:GetPlayerByUserId(userId)
	local targetId = PlayerActions.ParseUserId(targetText)
	local userName = if online then online.Name elseif not targetId then tostring(targetText) else nil
	local oldLevel = currentLevel(online)

	local ok, saveErr = Permissions.SetStoredLevel(userId, level, actorName, userName)

	if not ok then
		return false, saveErr or "failed to save rank"
	end

	updateRankIndex(userId, level, userName, actorName)
	notifyLevelChange(online, oldLevel, actorName, currentLevel(online))
	return true
end

function Ranks.SetPersistent(context, targetText, level)
	return withTarget(context, targetText, function(target)
		local actorName = context.executor.Name
		local oldLevel = currentLevel(target.player)
		local ok, saveErr = Permissions.SetStoredLevel(target.userId, level, actorName, target.name)

		if not ok then
			return false, saveErr or "failed to save rank"
		end

		updateRankIndex(target.userId, level, target.name, actorName)
		notifyLevelChange(target.player, oldLevel, actorName, currentLevel(target.player))
		return true
	end)
end

function Ranks.SetTemp(context, targetText, level)
	return withTarget(context, targetText, function(target)
		local actorName = context.executor.Name
		local oldLevel = currentLevel(target.player)
		local ok, saveErr = Permissions.SetTempLevel(target.userId, level, target.name)

		if not ok then
			return false, saveErr or "failed to set temporary rank"
		end

		invalidateRanksCache()
		notifyLevelChange(target.player, oldLevel, actorName, currentLevel(target.player), "Temp Rank Change")
		return true
	end)
end

function Ranks.Unset(context, targetText, expectedLevel, rankName)
	return withTarget(context, targetText, function(target)
		if target.level ~= expectedLevel then
			return false, "that player is not " .. tostring(rankName)
		end

		return clearTarget(context, target)
	end)
end

function Ranks.Clear(context, targetText)
	return withTarget(context, targetText, function(target)
		if target.level <= Config.DefaultLevel then
			return false, "that player has no rank to remove"
		end

		return clearTarget(context, target)
	end)
end

local function normalizeRankIndex(value)
	local out = {}

	if type(value) ~= "table" then
		return out
	end

	for key, entry in pairs(value) do
		if type(entry) == "table" then
			local userId = tonumber(entry.userId) or tonumber(key)
			local level = tonumber(entry.level)

			if userId and Rank.IsValid(level) then
				out[userId] = {
					name = tostring(entry.name or ("User " .. tostring(userId))),
					level = level,
				}
			end
		end
	end

	return out
end

function Ranks.List()
	local now = os.clock()

	if ranksCache and now - ranksCacheAt < RANKS_CACHE_LIMIT then
		return ranksCache
	end

	local overrides = Permissions.GetOverrides()
	local stored = {}

	if Config.DataStore.Enabled then
		local ok, result = DataStore.Get(RANKS_KEY)

		if ok then
			stored = normalizeRankIndex(result)
		end
	else
		for userId, info in pairs(overrides) do
			if info.stored ~= nil and Rank.IsValid(info.stored) then
				stored[userId] = {
					name = info.storedName or ("User " .. tostring(userId)),
					level = info.stored,
				}
			end
		end
	end

	local entries = {}
	local byId = {}

	local function addEntry(userId, name, level, temporary)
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

		if key == "" then
			return
		end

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

	for _, player in ipairs(Players:GetPlayers()) do
		local userId = player.UserId
		local info = overrides[userId]
		local storedEntry = stored[userId]
		local storedLevel = if storedEntry then storedEntry.level elseif info then info.stored else nil
		local temp = if info then info.temp else nil
		local base = Permissions.GetConfigLevel(player.Name, userId)
		local baseline = Permissions.ApplyOverrides(base, storedLevel, nil)
		local level = Permissions.ApplyOverrides(base, storedLevel, temp)

		addEntry(userId, player.Name, level, temp ~= nil and level > baseline)
	end

	for userId, info in pairs(stored) do
		if not byId[userId] then
			local record = overrides[userId]
			local temp = if record then record.temp else nil
			local base = Permissions.GetConfigLevel(info.name, userId)
			local baseline = Permissions.ApplyOverrides(base, info.level, nil)
			local level = Permissions.ApplyOverrides(base, info.level, temp)

			addEntry(userId, info.name, level, temp ~= nil and level > baseline)
		end
	end

	for userId, info in pairs(overrides) do
		if info.temp ~= nil and not byId[userId] then
			local storedEntry = stored[userId]
			local name = info.tempName or (storedEntry and storedEntry.name) or ("User " .. tostring(userId))
			local storedLevel = if storedEntry then storedEntry.level else info.stored
			local base = Permissions.GetConfigLevel(name, userId)
			local baseline = Permissions.ApplyOverrides(base, storedLevel, nil)
			local level = Permissions.ApplyOverrides(base, storedLevel, info.temp)

			addEntry(userId, name, level, level > baseline)
		end
	end

	for _, tier in ipairs(Config.Levels) do
		if type(tier.Level) == "number" then
			local users = tier.Users or tier.UserIds or {}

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
					local display = if existing
						then existing.name
						elseif info and (info.storedName or info.tempName)
						then info.storedName or info.tempName
						elseif stored[userId] and stored[userId].name
						then stored[userId].name
						else "User " .. tostring(userId)

					addEntry(userId, display, tier.Level, false)
				elseif name then
					addEntry(nil, name, tier.Level, false)
				end
			end
		end
	end

	local list = {}

	for _, entry in ipairs(entries) do
		table.insert(list, {
			Name = entry.name,
			UserId = entry.userId,
			Level = entry.level,
			Rank = Rank.GetName(entry.level),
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

Players.PlayerAdded:Connect(invalidateRanksCache)

Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId

	invalidateRanksCache()
	clientReady[userId] = nil
	welcomed[userId] = nil
	pendingNotifications[userId] = nil
end)

return Ranks
