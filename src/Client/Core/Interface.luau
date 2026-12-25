--[[
	Client/Core/Interface.luau
	Author: @orangecash

	This file is responsible for managing windows and registering the
	window and command-result event listeners on the Network module.

	Interface.Start(): void - Starts the module and initializes
	listeners over the network for window/ui events.

	Interface.Notify(
		string heading, 
		string message, 
		string severity
	): bool - Shows the NotifyGUI with the given parameters.

	Interface.ShowResult(
		bool ok, string? message
	): bool - A wrapper around Interface.Notify that shows
	command errors.

	Interface.ShowWindow(
		string name, table payload
	): bool - Calls the Show() method on the given window
	with the given payload.

	Interface.HideWindow(
		string name, table payload
	): bool - Calls the Hide() method on the given window
	with the given payload.

	Interface.Draw(VTGui ui): void - Calls the Draw() method 
	on every loaded window with a VTGui context.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local WindowTypes = require(Shared:WaitForChild("Types"):WaitForChild("WindowTypes"))
local Network = require(script.Parent:WaitForChild("Network"))

local Interface = {}

Interface.state = {
	connected = false,
}

local windows = {}

local function loadWindows()
	local folder = script.Parent.Parent:WaitForChild("UI"):WaitForChild("Windows")
	local children = folder:GetChildren()

	table.sort(children, function(a, b)
		return a.Name < b.Name
	end)

	for _, child in ipairs(children) do
		if child:IsA("ModuleScript") then
			local ok, result = pcall(require, child)

			if not ok then
				print("[VRTX Admin] failed to load window '" .. child.Name .. "': " .. tostring(result))
			elseif type(result) ~= "table" or type(result.Draw) ~= "function" then
				print("[VRTX Admin] window '" .. child.Name .. "' must expose Draw(ui, interface)")
			else
				table.insert(windows, {
					Name = child.Name,
					Module = result,
				})
			end
		end
	end
end

local function findWindow(name)
	for _, entry in ipairs(windows) do
		if entry.Name == name then
			return entry
		end
	end

	return nil
end

function Interface.Start()
	Network.On(Protocol.Events.WindowShow, function(payload)
		if type(payload) == "table" then
			Interface.ShowWindow(payload.window, payload)
		end
	end)

	Network.On(Protocol.Events.WindowHide, function(payload)
		if type(payload) == "table" then
			Interface.HideWindow(payload.window, payload)
		end
	end)

	Network.On(Protocol.Events.CommandResult, function(payload)
		if type(payload) == "table" then
			Interface.ShowResult(payload.ok == true, payload.message)
		end
	end)

	Interface.state.connected = Network.Connect(10)

	if not Interface.state.connected then
		print("[VRTX Admin] server remote(s) not found. UI is offline.")
		return
	end

	Network.Call(Protocol.Requests.SessionReady)
	local ok, prefix = Network.Call(Protocol.Requests.ConfigPrefix)

	if ok and type(prefix) == "string" then
		Interface.state.prefix = prefix
	end
end

function Interface.Notify(heading, message, severity)
	if message == "" then return false end
	heading = heading or "Notification"

	return Interface.ShowWindow(WindowTypes.Notify, {
		window = WindowTypes.Notify,
		message = message,
		header = heading,
		title = "Notification",
		severity = severity or "neutral",
		anonymous = true,
	})
end

function Interface.ShowResult(ok, message)
	if ok then return false end

	if not message or message == "" then
		return false
	end

	return Interface.Notify("Command Error:", message, "error")
end

function Interface.ShowWindow(name, payload)
	local entry = findWindow(name)

	if entry and entry.Module.Show then
		entry.Module:Show(payload)
		return true
	end

	return false
end

function Interface.HideWindow(name, payload)
	local entry = findWindow(name)

	if entry and entry.Module.Hide then
		entry.Module:Hide(payload)
		return true
	end

	return false
end

function Interface.Draw(ui)
	for _, entry in ipairs(windows) do
		entry.Module:Draw(ui, Interface)
	end
end

loadWindows()

return Interface
