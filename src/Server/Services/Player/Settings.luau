--[[
	Server/Services/Player/Settings.luau
	Author: @orangecash

	This file keeps each player's keybinds and theme overrides in server memory
	for the duration of their session, and writes changes through to the user's
	DataStore profile as they are saved. Theme saves are rate limited per player,
	while rapid keybind saves are put into the latest pending save.

	Settings.GetKeybinds(Player player): (bool, table | string) - Returns a copy of
	the player's cached keybinds.

	Settings.SaveKeybinds(
		Player player, table bindings
	): (bool, table | string) - Stores normalized keybinds for the session and
	schedules a write-through save, considering rapid edits.

	Settings.GetTheme(Player player): (bool, table | string) - Returns a copy of
	the player's cached theme overrides.

	Settings.SaveTheme(
		Player player, table colors
	): (bool, table | string) - Persists normalized theme overrides
	immediately, rejecting saves within the per-player cooldown.
]]--

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")

local Config = require(Root:WaitForChild("Config"))
local KeybindMap = require(Shared:WaitForChild("Core"):WaitForChild("KeybindMap"))
local ThemeMap = require(Shared:WaitForChild("Core"):WaitForChild("ThemeMap"))
local Keys = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("Keys"))
local DataStore = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("DataStore"))
local RateLimit = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("RateLimit"))

local SAVE_COOLDOWN = 1

local allowThemeSave = RateLimit.CreateCooldown(SAVE_COOLDOWN)
local allowKeybindWrite = RateLimit.CreateCooldown(SAVE_COOLDOWN)

local Settings = {}
local sessions = {}

local function sessionFor(userId)
	local session = sessions[userId]

	if not session then
		session = {
			loaded = false,
			keybinds = {},
			theme = {},
			keybindsDirty = false,
			themeDirty = false,
			keybindFlushScheduled = false,
			themeWriting = false,
			writing = 0,
			closed = false,
		}

		sessions[userId] = session
	end

	return session
end

local function ensureLoaded(session, userId)
	if session.loaded then
		return true
	end

	if not Config.DataStore.Enabled then
		session.loaded = true
		return true
	end

	local ok, profile = DataStore.Get(Keys.User(userId))

	if not ok then
		return false, profile
	end

	local storedKeybinds = if type(profile) == "table" then profile.keybinds else nil
	local normalizedKeybinds = KeybindMap.Normalize(storedKeybinds or {})

	session.keybinds = if normalizedKeybinds then normalizedKeybinds else {}

	local storedTheme = if type(profile) == "table" then profile.theme else nil
	session.theme = ThemeMap.Clean(storedTheme)
	session.loaded = true

	return true
end

local function writeProfile(userId, keybinds, theme)
	if not Config.DataStore.Enabled then
		return true
	end

	local ok, result = DataStore.UpdateProfile(Keys.User(userId), function(profile)
		if keybinds ~= nil then
			profile.keybinds = KeybindMap.Copy(keybinds)
		end

		if theme ~= nil then
			profile.theme = table.clone(theme)
		end

		return profile
	end)

	if not ok then
		warn(string.format(
			"[VRTX Admin] failed to save settings for user %s: %s",
			tostring(userId),
			tostring(result)
		))
	end

	return ok, result
end

local function flush(session, userId)
	if not Config.DataStore.Enabled then
		session.keybindsDirty = false
		session.themeDirty = false

		return true
	end

	if not session.keybindsDirty and not session.themeDirty then
		return true
	end

	local keybindsDirty = session.keybindsDirty
	local themeDirty = session.themeDirty

	local keybinds = if keybindsDirty then KeybindMap.Copy(session.keybinds) else nil
	local theme = if themeDirty then table.clone(session.theme) else nil

	local ok = writeProfile(userId, keybinds, theme)

	if ok then
		if keybindsDirty then
			session.keybindsDirty = false
		end

		if themeDirty then
			session.themeDirty = false
		end
	end

	return ok
end

local function scheduleKeybindFlush(session, player)
	if session.keybindFlushScheduled or session.closed then
		return
	end

	if not Config.DataStore.Enabled then
		session.keybindsDirty = false
		return
	end

	local userId = player.UserId
	session.keybindFlushScheduled = true

	task.spawn(function()
		while true do
			if sessions[userId] ~= session or session.closed then
				break
			end

			if not session.keybindsDirty then
				break
			end

			local allowed, remaining = allowKeybindWrite(player)

			if not allowed then
				task.wait(remaining)
				continue
			end

			local snapshot = KeybindMap.Copy(session.keybinds)

			session.keybindsDirty = false
			session.writing += 1

			local ok = writeProfile(userId, snapshot, nil)

			if not ok then
				session.keybindsDirty = true
			end

			session.writing -= 1
			if not ok then break end
		end

		session.keybindFlushScheduled = false
	end)
end

function Settings.GetKeybinds(player)
	if not player then
		return false, "invalid player"
	end

	local session = sessionFor(player.UserId)
	local ok, err = ensureLoaded(session, player.UserId)

	if not ok then
		return false, "failed to load keybinds: " .. tostring(err)
	end

	return true, KeybindMap.Copy(session.keybinds)
end

function Settings.SaveKeybinds(player, bindings)
	if not player then
		return false, "invalid player"
	end

	local normalized, normalizeErr = KeybindMap.Normalize(bindings)

	if not normalized then
		return false, normalizeErr
	end

	local session = sessionFor(player.UserId)
	local ok, err = ensureLoaded(session, player.UserId)

	if not ok then
		return false, "failed to load keybinds: " .. tostring(err)
	end

	if not session.keybindsDirty and KeybindMap.Equal(session.keybinds, normalized) then
		return true, KeybindMap.Copy(session.keybinds)
	end

	session.keybinds = normalized
	session.keybindsDirty = true

	scheduleKeybindFlush(session, player)

	return true, KeybindMap.Copy(session.keybinds)
end

function Settings.GetTheme(player)
	if not player then
		return false, "invalid player"
	end

	local session = sessionFor(player.UserId)
	local ok, err = ensureLoaded(session, player.UserId)

	if not ok then
		return false, "failed to load theme: " .. tostring(err)
	end

	return true, table.clone(session.theme)
end

function Settings.SaveTheme(player, colors)
	if not player then
		return false, "invalid player"
	end

	local normalized, normalizeErr = ThemeMap.Normalize(colors)

	if not normalized then
		return false, normalizeErr
	end

	local session = sessionFor(player.UserId)
	local ok, err = ensureLoaded(session, player.UserId)

	if not ok then
		return false, "failed to load theme: " .. tostring(err)
	end

	if not session.themeDirty and ThemeMap.Equal(session.theme, normalized) then
		return true, table.clone(session.theme)
	end

	if not Config.DataStore.Enabled then
		session.theme = normalized
		session.themeDirty = false

		return true, table.clone(session.theme)
	end

	if session.themeWriting then
		return false, "theme save already in progress"
	end

	local allowed, remaining = allowThemeSave(player)

	if not allowed then
		return false, string.format("please wait %.2f seconds before saving again", remaining)
	end

	session.theme = normalized
	session.themeDirty = true
	session.themeWriting = true
	session.writing += 1

	local saved = writeProfile(player.UserId, nil, normalized)

	if saved then
		session.themeDirty = false
	end

	session.writing -= 1
	session.themeWriting = false

	if not saved then
		return false, "failed to save theme"
	end

	return true, table.clone(session.theme)
end

Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId
	local session = sessions[userId]

	if not session then return end
	session.closed = true

	while session.writing > 0 do
		task.wait()
	end

	if session.loaded then
		flush(session, userId)
	end

	sessions[userId] = nil
end)

return Settings
