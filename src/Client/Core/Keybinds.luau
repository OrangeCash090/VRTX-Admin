--[[
	Client/Core/Keybinds.luau
	Author: @orangecash

	This file stores the client's command keybinds, listens for key presses,
	captures keys for the KeybindsGUI, and submits bound commands through the
	normal client command helper.

	Keybinds.Start(VTGui gui): void - Hooks keyboard input once and uses the
	VTGui context to ignore keys typed into focused InputText boxes.

	Keybinds.Load(): (bool, table | string) - Loads the player's bindings.

	Keybinds.Save(table bindings): (bool, table | string) - Validates and saves
	a binding list.

	Keybinds.GetBindings(): table - Returns a copy of the current bindings.

	Keybinds.IsLoaded(): bool - Whether a load has completed successfully.

	Keybinds.IsLoading(): bool - Whether a load is currently in progress.

	Keybinds.OnChanged(function callback): void - Registers a listener called
	whenever the binding list changes.

	Keybinds.BeginCapture(function callback): void - Captures the next key and
	calls callback(keyName or nil).

	Keybinds.CancelCapture(): void - Cancels an active key capture.

	Keybinds.FormatKey(string keyName): string - Returns a display label for a
	KeyCode name.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local KeybindMap = require(Shared:WaitForChild("Core"):WaitForChild("KeybindMap"))
local Network = require(script.Parent:WaitForChild("Network"))
local Commands = require(script.Parent:WaitForChild("Commands"))

local Keybinds = {}

local bindings = {}
local listeners = {}
local loaded = false
local loading = false
local started = false
local capturing = nil
local guiContext = nil

local function notify()
	for _, listener in ipairs(listeners) do
		pcall(listener, Keybinds.GetBindings())
	end
end

local function findBinding(keyName)
	for _, binding in ipairs(bindings) do
		if binding.key == keyName then
			return binding
		end
	end

	return nil
end

local function runBinding(binding)
	local name, args = Commands.ParseLine(binding.command)
	if not name then return end

	Commands.Execute(name, args, Protocol.Sources.UI)
end

function Keybinds.FormatKey(keyName)
	local keyCode = KeybindMap.KeyCodeFor(keyName)

	if not keyCode then
		return tostring(keyName)
	end

	local ok, label = pcall(function()
		return UserInputService:GetStringForKeyCode(keyCode)
	end)

	if ok and type(label) == "string" and label ~= "" then
		return label
	end

	return keyCode.Name
end

function Keybinds.Start(gui)
	if started then return end
	
	started = true
	guiContext = gui

	UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		local keyCode = input.KeyCode

		if keyCode == Enum.KeyCode.Unknown then
			return
		end

		if gameProcessedEvent then return end

		if capturing then
			local callback = capturing
			capturing = nil
			callback(if keyCode == Enum.KeyCode.Escape then nil else keyCode.Name)
			
			return
		end

		if guiContext and guiContext:IsTextInputFocused() then
			return
		end

		local binding = findBinding(keyCode.Name)

		if binding then
			runBinding(binding)
		end
	end)
end

function Keybinds.Load()
	if loading then
		return false, "already loading"
	end

	loading = true
	local ok, result = Network.Call(Protocol.Requests.KeybindsList)
	loading = false

	if not ok or type(result) ~= "table" then
		return false, tostring(result or "failed to load keybinds")
	end

	local normalized = KeybindMap.Normalize(result, Keybinds.FormatKey)

	bindings = normalized or {}
	loaded = true
	notify()

	return true, Keybinds.GetBindings()
end

function Keybinds.Save(nextBindings)
	local normalized, err = KeybindMap.Normalize(nextBindings, Keybinds.FormatKey)

	if not normalized then
		return false, err
	end

	local ok, result = Network.Call(Protocol.Requests.KeybindsSave, {
		bindings = normalized,
	})

	if not ok then
		return false, tostring(result or "failed to save keybinds")
	end

	local saved = if type(result) == "table" then KeybindMap.Normalize(result, Keybinds.FormatKey) else nil

	bindings = saved or normalized
	loaded = true
	notify()

	return true, Keybinds.GetBindings()
end

function Keybinds.GetBindings()
	return KeybindMap.Copy(bindings)
end

function Keybinds.IsLoaded()
	return loaded
end

function Keybinds.IsLoading()
	return loading
end

function Keybinds.OnChanged(callback)
	if type(callback) == "function" then
		table.insert(listeners, callback)
	end
end

function Keybinds.BeginCapture(callback)
	if type(callback) ~= "function" then return end
	capturing = callback
end

function Keybinds.CancelCapture()
	capturing = nil
end

return Keybinds
