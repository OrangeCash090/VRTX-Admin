--[[
	Client/Core/Events.luau
	Author: @orangecash

	This file is responsible for registering event handlers
	and dispatching payloads sent by the network.

	Events.Init(Interface iface): void - Initializes the module with an
	Interface instance.

	Events.Dispatch(table payload): bool - Dispatches a payload table
	to every registered handler found in the Handlers folder.
]]--

local Events = {}

local handlers = {}
local interface = nil
local loaded = false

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
				print("[VRTX Admin] failed to load handler '" .. child.Name .. "': " .. tostring(result))
			elseif type(result) ~= "table" or type(result.Handle) ~= "function" then
				print("[VRTX Admin] handler '" .. child.Name .. "' must expose Handle(payload, interface)")
			else
				local kinds = result.Kinds or result.Kind

				if type(kinds) == "string" then
					kinds = { kinds }
				end

				if type(kinds) ~= "table" or #kinds == 0 then
					print("[VRTX Admin] handler '" .. child.Name .. "' must declare Kinds")
				else
					for _, kind in ipairs(kinds) do
						if type(kind) == "string" and kind ~= "" then
							addHandler(kind, {
								Name = child.Name,
								Handle = result.Handle,
							})
						end
					end
				end
			end
		end
	end
end

function Events.Init(iface)
	interface = iface
	if loaded then return end

	loaded = true
	loadHandlers()
end

function Events.Dispatch(payload)
	local entries = handlers[payload.kind]
	if not entries then return false end

	local handled = false

	for _, entry in ipairs(entries) do
		local ok, err = xpcall(function()
			entry.Handle(payload, interface)
		end, function(message)
			return tostring(message)
		end)

		if not ok then
			print(string.format(
				"[VRTX Admin] handler '%s' failed for kind '%s': %s",
				entry.Name,
				payload.kind,
				tostring(err)
			))
		else
			handled = true
		end
	end

	return handled
end

return Events
