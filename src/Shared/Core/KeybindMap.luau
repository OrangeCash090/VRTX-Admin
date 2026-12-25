--[[
	Shared/Core/KeybindMap.luau
	Author: @orangecash

	This file holds the shared keybind list validation, normalization, and
	copying rules used by both the client and server Keybinds modules.

	KeybindMap.KeyCodeFor(string keyName): EnumItem? - Returns the KeyCode
	enum item for a key name, or nil.

	KeybindMap.ValidKeyName(string keyName): bool - Returns whether keyName
	is a real, bindable KeyCode name.

	KeybindMap.Copy(table list): table - Returns a shallow copy of a
	binding list.

	KeybindMap.Normalize(
		any value, function? formatKey
	): (table?, string?) - Validates and normalizes a binding list, or returns
	nil plus an error message. formatKey is used to label duplicate keys.

	KeybindMap.Equal(table a, table b): bool - Returns whether two binding lists
	contain the same entries in the same order.
]]--

local Parser = require(script.Parent:WaitForChild("Parser"))

local KeybindMap = {}

KeybindMap.MaxBindings = 32
KeybindMap.MaxCommandLength = 512

function KeybindMap.KeyCodeFor(keyName)
	local ok, keyCode = pcall(function()
		return Enum.KeyCode[keyName]
	end)

	return if ok then keyCode else nil
end

function KeybindMap.ValidKeyName(keyName)
	if type(keyName) ~= "string" or keyName == "" or #keyName > 64 then
		return false
	end

	local keyCode = KeybindMap.KeyCodeFor(keyName)
	return keyCode ~= nil and keyCode ~= Enum.KeyCode.Unknown
end

function KeybindMap.Copy(list)
	local out = {}

	for index, binding in ipairs(list) do
		out[index] = {
			key = binding.key,
			command = binding.command,
		}
	end

	return out
end

function KeybindMap.Equal(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end

	if #a ~= #b then
		return false
	end

	for index = 1, #a do
		local left = a[index]
		local right = b[index]

		if type(left) ~= "table" or type(right) ~= "table" then
			return false
		end

		if left.key ~= right.key or left.command ~= right.command then
			return false
		end
	end

	return true
end

function KeybindMap.Normalize(value, formatKey)
	if type(value) ~= "table" then
		return nil, "invalid keybinds"
	end

	local out = {}
	local seen = {}
	local count = 0

	for _, entry in ipairs(value) do
		if type(entry) ~= "table" then
			return nil, "invalid keybind"
		end

		for field in pairs(entry) do
			if field ~= "key" and field ~= "command" then
				return nil, "invalid keybind field"
			end
		end

		local keyName = entry.key

		if not KeybindMap.ValidKeyName(keyName) then
			return nil, "invalid keybind key"
		end

		if seen[keyName] then
			local label = if formatKey then formatKey(keyName) else keyName
			return nil, "Key " .. label .. " is already bound."
		end

		if type(entry.command) ~= "string" then
			return nil, "command cannot be empty"
		end

		local command = Parser.Trim(entry.command)

		if command == "" then
			return nil, "command cannot be empty"
		end

		if #command > KeybindMap.MaxCommandLength then
			return nil, "command is too long"
		end

		count += 1

		if count > KeybindMap.MaxBindings then
			return nil, "too many keybinds"
		end

		seen[keyName] = true
		table.insert(out, {
			key = keyName,
			command = command,
		})
	end

	return out
end

return KeybindMap
