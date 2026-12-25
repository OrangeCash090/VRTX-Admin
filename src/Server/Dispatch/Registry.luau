--[[
	Server/Dispatch/Registry.luau
	Author: @orangecash

	This file discovers command ModuleScripts recursively under Server/Commands,
	registers their names and aliases, and stores their metadata which is
	used by the GUI and RPC endpoint.

	Registry.Load(): void - Clears the registry and loads every ModuleScript
	under Server/Commands, including bundles.

	Registry.Find(string? name): table? - Finds a command spec by its name or alias, 
	or returns nil.

	Registry.Protocol(int? maxLevel): table - Returns command metadata sorted by category 
	and name, optionally filtered to commands at or below maxLevel.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Command = require(Shared:WaitForChild("Core"):WaitForChild("Command"))

local Registry = {}
local commands = {}
local byAlias = {}
local protocolCache = nil
local filteredCache = {}

local function register(spec)
	local nameKey = spec.Name:lower()

	assert(byAlias[nameKey] == nil, "duplicate command name: " .. spec.Name)

	commands[spec.Name] = spec
	byAlias[nameKey] = spec

	for _, alias in ipairs(spec.Aliases) do
		local aliasKey = alias:lower()

		assert(byAlias[aliasKey] == nil, "duplicate command alias: " .. alias)
		byAlias[aliasKey] = spec
	end
end

local function loadModule(module)
	local ok, raw = pcall(require, module)

	if not ok then
		print("[VRTX Admin] failed to load command '" .. module.Name .. "': " .. tostring(raw))
	elseif type(raw) ~= "table" then
		print("[VRTX Admin] command '" .. module.Name .. "' did not return a table")
	elseif type(raw.Name) == "string" and type(raw.Run) == "function" then
		register(Command.Define(raw))
	elseif type(raw.Commands) == "table" then
		-- Bundled commands.
		for _, spec in pairs(raw.Commands) do
			if type(spec) == "table" then
				register(Command.Define(spec))
			end
		end
	else
		print("[VRTX Admin] module '" .. module.Name .. "' did not return a command or command bundle")
	end
end

local function loadContainer(container)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("ModuleScript") then
			loadModule(child)
		elseif child:IsA("Folder") then
			loadContainer(child)
		end
	end
end

function Registry.Load()
	commands = {}
	byAlias = {}
	protocolCache = nil
	filteredCache = {}

	loadContainer(script.Parent.Parent:WaitForChild("Commands"))
end

function Registry.Find(name)
	if not name then
		return nil
	end

	return byAlias[tostring(name):lower()]
end

function Registry.Protocol(maxLevel)
	if not protocolCache then
		local out = {}

		for _, spec in pairs(commands) do
			table.insert(out, {
				Name = spec.Name,
				Aliases = spec.Aliases,
				Category = spec.Category,
				Description = spec.Description,
				Params = spec.Params,
				Usage = spec.Usage,
				Level = spec.Level,
			})
		end

		table.sort(out, function(a, b)
			if a.Category ~= b.Category then
				return a.Category < b.Category
			end

			return a.Name < b.Name
		end)

		protocolCache = out
	end

	if maxLevel == nil then
		return protocolCache
	end

	local filtered = filteredCache[maxLevel]

	if filtered then
		return filtered
	end

	filtered = {}

	for _, spec in ipairs(protocolCache) do
		if spec.Level <= maxLevel then
			table.insert(filtered, spec)
		end
	end

	filteredCache[maxLevel] = filtered
	return filtered
end

return Registry
