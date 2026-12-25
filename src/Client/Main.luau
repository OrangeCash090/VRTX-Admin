--[[
	Client/Main.luau
	Author: @orangecash

	This file is responsible for spawning a VTGui context and
	connecting it to the Interface. It's basically the main
	entrypoint of the client.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local VTGui = require(Root:WaitForChild("Library"):WaitForChild("VTGui"))
local Core = script.Parent:WaitForChild("Core")
local Interface = require(Core:WaitForChild("Interface"))
local Keybinds = require(Core:WaitForChild("Keybinds"))
local Theme = require(Core:WaitForChild("Theme"))

require(script.Parent:WaitForChild("FlyClient"))

local ui = VTGui.new({ Name = "VRTX Admin GUI" })
Theme.Start(ui)

ui:Connect(function()
	Interface.Draw(ui)
end)

task.spawn(function()
	Interface.Start()

	if Interface.state.connected then
		Keybinds.Start(ui)
		Keybinds.Load()
		Theme.Load()
	end
end)

return ui
