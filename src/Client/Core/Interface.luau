--[[
	Client/Core/Interface.luau
	Author: @orangecash

	This file is responsible for managing windows and also
	dispatching payload to Events.luau.

	Interface.Start(): void - Starts the module and initializes
	listeners over the network for window/ui events.

	Interface.Notify(
		string heading, 
		string message, 
		string severity
	): bool - Shows the NotifyGUI with the given parameters.

	Interface.ShowResult(
		string ok, string message
	): bool - A wrapper around Interface.Notify that shows
	Command Errors.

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

local Network = require(script.Parent:WaitForChild("Network"))
local Events = require(script.Parent:WaitForChild("Events"))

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

function Interface.Start()
	Interface.state.connected = Network.Init(10)

	if not Interface.state.connected then
		print("[VRTX Admin] server remotes not found. UI is offline.")
		return
	end

	Network.OnEvent(function(payload)
		if payload.kind == "showwindow" then
			Interface.ShowWindow(payload.window, payload)
		elseif payload.kind == "hidewindow" then
			Interface.HideWindow(payload.window, payload)
		elseif payload.kind == "result" then
			Interface.ShowResult(payload.ok == true, payload.message)
		end

		Events.Dispatch(payload)
	end)

	task.spawn(function()
		local prefix = Network.GetPrefix()

		if type(prefix) == "string" then
			Interface.state.prefix = prefix
		end
	end)
end

function Interface.Notify(heading, message, severity)
	if message == "" then return false end
	
	heading = heading or "Notification"

	return Interface.ShowWindow("NotifyGUI", {
		kind = "showwindow",
		window = "NotifyGUI",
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

local function findWindow(name)
	for _, entry in ipairs(windows) do
		if entry.Name == name then
			return entry
		end
	end

	return nil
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
Events.Init(Interface)

return Interface
