--[[
	Server/Services/Moderation/Bans.luau
	Author: @orangecash

	This file manages server bans and persistent DataStore bans, and
	enforces them when players join.

	Bans.Add(
		int userId, string? reason, string? actorName, string? kind, string? userName
	): bool? - Adds a server ban for this session and appends
	it to the ban history. Returns nil for an invalid id.

	Bans.Remove(int userId): bool - Removes the server ban for a
	UserId and returns whether one existed.

	Bans.Refresh(): (bool, string?) - Reloads persistent bans from the
	DataStore at most once every five seconds.

	Bans.AddPersistent(
		int userId, string? reason, string? actorName, string? kind, string? userName
	): (bool, string?) - Saves a persistent global ban to the DataStore, or to
	memory when persistence is disabled.

	Bans.RemovePersistent(
		int userId
	): (bool, bool | string?) - Removes a persistent ban and also returns
	whether a ban existed.

	Bans.Entries(): table - Returns active global and server ban records sorted
	oldest to newest for the bans log window.

	Bans.ResolveCommandTarget(
		table context, string targetText
	): (table?, string?) - Resolves a ban command target and enforces the
	same-or-higher-rank guard. Returns userId, online, actorName and userName.

	Bans.Init(): bool - Loads persistent bans once and enforces bans against
	players already in the server.

	Bans.Command(table spec): table - Builds a persistent or session ban
	command definition from a spec containing Name, Aliases, Description,
	Level, Kind, and Persistent.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local Command = require(Shared:WaitForChild("Core"):WaitForChild("Command"))
local Config = require(Root:WaitForChild("Config"))
local Keys = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("Keys"))
local DataStore = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("DataStore"))
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))
local Targets = require(script.Parent.Parent:WaitForChild("Player"):WaitForChild("Targets"))

local Bans = {}

local BANS_KEY = Keys.Bans
local REFRESH_INTERVAL = 5

local banned = {}
local history = {}

local persistent = {}
local initialized = false
local lastRefresh = nil

local function deactivate(userId)
	for index = #history, 1, -1 do
		local entry = history[index]

		if entry.userId == userId and entry.active then
			entry.active = false
		end
	end
end

local function makeEntry(userId, userName, actorName, reason, kind, time)
	return {
		time = time or os.time(),
		userId = userId,
		name = tostring(userName or ("User " .. tostring(userId))),
		actor = tostring(actorName or "console"),
		reason = tostring(reason or "No reason provided"),
		kind = tostring(kind or "banned"),
		active = true,
	}
end

local function normalizeBans(value)
	local out = {}

	if type(value) ~= "table" then
		return out
	end

	for key, entry in pairs(value) do
		if type(entry) == "table" then
			local userId = tonumber(entry.userId) or tonumber(key)

			if userId then
				local record = makeEntry(
					userId,
					entry.name,
					entry.actor,
					entry.reason,
					entry.kind,
					tonumber(entry.time) or 0
				)
				record.active = entry.active ~= false
				out[tostring(userId)] = record
			end
		end
	end

	return out
end

local function cachePersistent(result)
	persistent = normalizeBans(result)
	lastRefresh = os.clock()
end

function Bans.Add(userId, reason, actorName, kind, userName)
	userId = tonumber(userId)
	if not userId then return nil end

	deactivate(userId)

	local entry = makeEntry(userId, userName, actorName, reason, kind or "serverbanned")
	banned[userId] = entry.reason

	table.insert(history, entry)

	if #history > Config.LogLimit then
		table.remove(history, 1)
	end

	return true
end

function Bans.Remove(userId)
	userId = tonumber(userId)
	local existed = userId ~= nil and banned[userId] ~= nil

	if userId ~= nil then
		banned[userId] = nil
		deactivate(userId)
	end

	return existed
end

local function fetchPersistent()
	local ok, result = DataStore.Get(BANS_KEY)

	if ok then
		cachePersistent(result)
	end

	return ok, result
end

function Bans.Refresh()
	if not Config.DataStore.Enabled then
		return true
	end

	local now = os.clock()

	if lastRefresh and now - lastRefresh < REFRESH_INTERVAL then
		return true
	end

	local ok, result = fetchPersistent()

	if not ok then
		return false, tostring(result)
	end

	return true
end

function Bans.AddPersistent(userId, reason, actorName, kind, userName)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	reason = tostring(reason or "No reason provided")

	local entry = makeEntry(userId, userName, actorName, reason, kind or "banned")

	if Config.DataStore.Enabled then
		local ok, result = DataStore.Update(BANS_KEY, function(old)
			local bans = normalizeBans(old)
			bans[tostring(userId)] = entry
			return bans
		end)

		if not ok then
			return false, "failed to save ban: " .. tostring(result)
		end

		cachePersistent(result)
	else
		persistent[tostring(userId)] = entry
	end

	return true
end

function Bans.RemovePersistent(userId)
	userId = tonumber(userId)

	if not userId then
		return false, "invalid user id"
	end

	local key = tostring(userId)

	if Config.DataStore.Enabled then
		local existed = false
		local ok, result = DataStore.Update(BANS_KEY, function(old)
			local bans = normalizeBans(old)

			if bans[key] ~= nil then
				existed = true
			end

			bans[key] = nil
			return bans
		end)

		if not ok then
			return false, "failed to remove ban: " .. tostring(result)
		end

		cachePersistent(result)
		return true, existed
	end

	local existed = persistent[key] ~= nil
	persistent[key] = nil

	return true, existed
end

function Bans.Entries()
	if Config.DataStore.Enabled then
		Bans.Refresh()
	end

	local entries = {}
	local seen = {}

	for key, entry in pairs(persistent) do
		if entry.active ~= false then
			table.insert(entries, {
				scope = "Global",
				kind = entry.kind or "banned",
				time = entry.time or 0,
				userId = entry.userId,
				name = entry.name,
				actor = entry.actor,
				reason = entry.reason,
			})
			seen[key] = true
		end
	end

	for _, entry in ipairs(history) do
		if entry.active and not seen[tostring(entry.userId)] then
			table.insert(entries, {
				scope = "Server",
				kind = entry.kind or "serverbanned",
				time = entry.time or 0,
				userId = entry.userId,
				name = entry.name,
				actor = entry.actor,
				reason = entry.reason,
			})
		end
	end

	table.sort(entries, function(a, b)
		return (a.time or 0) < (b.time or 0)
	end)

	return entries
end

function Bans.ResolveCommandTarget(context, targetText)
	local target, err = Targets.ResolveContext(context, targetText)

	if not target then
		return nil, err
	end

	if target.player ~= context.executor and Permissions.GetLevel(context.executor) <= target.level then
		return nil, "you cannot ban a player with the same or higher rank"
	end

	return target
end

function Bans.Command(spec)
	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = CategoryTypes.Moderation,
		Description = spec.Description,
		Level = spec.Level or RankTypes.Admin,
		Params = {
			{ Name = "target", Type = "string" },
			{ Name = "reason", Type = "rest", Optional = true },
		},
		Run = function(context, params)
			local bans = context.services.Bans
			local target, err = bans.ResolveCommandTarget(context, params.target)

			if not target then
				return false, err
			end

			local reason = params.reason
			if reason == "" then reason = "No reason provided" end

			local actorName = context.executor.Name

			if spec.Persistent then
				local saved, saveErr = bans.AddPersistent(target.userId, reason, actorName, spec.Kind, target.name)

				if not saved then
					return false, saveErr or "failed to save ban"
				end

				if target.player then
					target.player:Kick("Banned from this game: " .. reason)
				end
			else
				bans.Add(target.userId, reason, actorName, spec.Kind, target.name)

				if target.player then
					target.player:Kick("Banned from this server: " .. reason)
				end
			end

			return true
		end,
	})
end

local function enforce(player)
	local reason = banned[player.UserId]

	if reason then
		player:Kick("Banned from this server: " .. reason)
		return
	end

	local key = tostring(player.UserId)
	local cached = persistent[key]

	if cached and cached.active ~= false then
		player:Kick("Banned from this game: " .. tostring(cached.reason or "No reason provided"))
		return
	end

	if Config.DataStore.Enabled then
		fetchPersistent()
	end

	if player.Parent ~= Players then
		return
	end

	local entry = persistent[key]

	if entry and entry.active ~= false then
		player:Kick("Banned from this game: " .. tostring(entry.reason or "No reason provided"))
	end
end

function Bans.Init()
	if initialized then return true end
	initialized = true

	if Config.DataStore.Enabled then
		local ok, err = Bans.Refresh()

		if not ok then
			warn("[VRTX Admin] failed to load persistent bans: " .. tostring(err))
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		task.defer(enforce, player)
	end

	return true
end

Players.PlayerAdded:Connect(enforce)

return Bans
