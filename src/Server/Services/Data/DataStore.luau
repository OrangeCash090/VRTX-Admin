--[[
	Server/Services/Data/DataStore.luau
	Author: @orangecash

	This file is a DataStoreService wrapper that opens the configured store
	on first use and retries requests that were blocked.

	DataStore.Get(string key): (bool, any) - Reads a key from the DataStore.

	DataStore.Update(
		string key, function transform
	): (bool, any) - Updates a key with UpdateAsync using the supplied transform
	function.

	DataStore.UpdateProfile(
		string key, function transform
	): (bool, any) - Like Update, but passes an empty table when the stored value
	is missing or not a table.
]]--

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Config"))

local DataStore = {}

local store = nil
local initialized = false

local function ensureInit()
	if initialized then
		return
	end

	initialized = true

	if not Config.DataStore.Enabled then
		return
	end

	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DataStore.Name, Config.DataStore.Scope)
	end)

	if ok then
		store = result
	else
		warn("[VRTX Admin] failed to open DataStore '" .. tostring(Config.DataStore.Name) .. "': " .. tostring(result))
	end
end

local function errorCode(err)
	return tonumber(string.match(tostring(err or ""), "^(%d+)"))
end

local function retry(fn)
	local retries = math.max(0, tonumber(Config.DataStore.Retries) or 0)
	local delay = tonumber(Config.DataStore.RetryDelay) or 1
	local lastErr = nil

	for attempt = 0, retries do
		local ok, result = pcall(fn)

		if ok then
			return true, result
		end

		lastErr = result

		if attempt >= retries or errorCode(result) ~= 301 then
			break
		end

		task.wait(delay * (attempt + 1))
	end

	return false, lastErr
end

function DataStore.Get(key)
	ensureInit()
	if not store then return false, "datastores unavailable" end

	return retry(function()
		return store:GetAsync(key)
	end)
end

function DataStore.Update(key, transform)
	ensureInit()
	if not store then return false, "datastores unavailable" end

	return retry(function()
		return store:UpdateAsync(key, transform)
	end)
end

function DataStore.UpdateProfile(key, transform)
	return DataStore.Update(key, function(old)
		return transform(if type(old) == "table" then old else {})
	end)
end

return DataStore
