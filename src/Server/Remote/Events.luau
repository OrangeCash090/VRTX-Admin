--[[
	Server/Remote/Events.luau
	Author: @orangecash

	This file is the server side of the client-to-server event dispatcher. It
	discovers handler modules under Server/Handlers, validates and rate-limits
	incoming payloads, and calls handlers with payloads.

	Events.Init(): void - Loads server handlers once and registers
	Events.Dispatch as a client event listener.

	Events.Dispatch(
		Player player, table payload
	): bool - Dispatches a client payload to every handler registered for its
	kind after validation and rate limiting, returning whether any handler ran
	successfully.
]]--

local Transport = require(script.Parent:WaitForChild("Transport"))
local RateLimit = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("RateLimit"))

local Events = {}

local EVENT_WINDOW = 1
local EVENT_LIMIT = 60
local MAX_KIND_LENGTH = 64

local handlers = {}
local loaded = false
local allowBucket = RateLimit.CreateBucket(EVENT_WINDOW, EVENT_LIMIT)

local function allowEvent(player)
	return player ~= nil and allowBucket(player)
end

local function addHandler(kind, entry)
	local list = handlers[kind]

	if not list then
		list = {}
		handlers[kind] = list
	end

	table.insert(list, entry)
end

local function loadHandlers()
	local folder = script.Parent.Parent:FindFirstChild("Handlers")
	if not folder then return end

	local children = folder:GetChildren()

	table.sort(children, function(a, b)
		return a.Name < b.Name
	end)

	for _, child in ipairs(children) do
		if child:IsA("ModuleScript") then
			local ok, result = pcall(require, child)

			if not ok then
				print("[VRTX Admin] failed to load server handler '" .. child.Name .. "': " .. tostring(result))
			elseif type(result) ~= "table" or type(result.Handle) ~= "function" then
				print("[VRTX Admin] server handler '" .. child.Name .. "' must expose Handle(player, payload)")
			else
				local kinds = result.Kinds or result.Kind

				if type(kinds) == "string" then
					kinds = { kinds }
				end

				if type(kinds) ~= "table" or #kinds == 0 then
					print("[VRTX Admin] server handler '" .. child.Name .. "' must declare Kinds")
				else
					for _, kind in ipairs(kinds) do
						if type(kind) == "string" and kind ~= "" then
							addHandler(kind, {
								Name = child.Name,
								Handle = result.Handle,
								Validate = if type(result.Validate) == "function" then result.Validate else nil,
							})
						end
					end
				end
			end
		end
	end
end

function Events.Init()
	if loaded then return end

	loaded = true
	loadHandlers()
	Transport.OnClientEvent(Events.Dispatch)
end

local function passesValidation(entry, player, payload)
	if not entry.Validate then return true end

	local ok, result = xpcall(function()
		return entry.Validate(payload, player) == true
	end, function(message)
		return tostring(message)
	end)

	if not ok then
		print(string.format(
			"[VRTX Admin] server handler '%s' validator failed for kind '%s': %s",
			entry.Name,
			payload.kind,
			tostring(result)
		))
		return false
	end

	return result == true
end

function Events.Dispatch(player, payload)
	if type(payload) ~= "table" or type(payload.kind) ~= "string" then
		return false
	end

	local kind = payload.kind

	if kind == "" or #kind > MAX_KIND_LENGTH then
		return false
	end

	if not allowEvent(player) then
		return false
	end

	local entries = handlers[kind]
	if not entries then return false end

	local handled = false

	for _, entry in ipairs(entries) do
		if passesValidation(entry, player, payload) then
			local ok, err = xpcall(function()
				entry.Handle(player, payload)
			end, function(message)
				return tostring(message)
			end)

			if not ok then
				print(string.format(
					"[VRTX Admin] server handler '%s' failed for kind '%s': %s",
					entry.Name,
					kind,
					tostring(err)
				))
			else
				handled = true
			end
		end
	end

	return handled
end

return Events
