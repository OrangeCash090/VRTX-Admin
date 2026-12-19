--[[
	Client/Core/Main.luau
	Author: @orangecash

	This file is responsible for spawning a VTGui context and
	connecting it to the Interface. It's basically the main
	entrypoint of the client.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local VTGui = require(Root:WaitForChild("Library"):WaitForChild("VTGui"))
local Interface = require(script.Parent:WaitForChild("Interface"))

local ui = VTGui.new({ Name = "VRTX Admin GUI" })

ui:Connect(function()
	Interface.Draw(ui)
end)

task.spawn(Interface.Start)
return ui
