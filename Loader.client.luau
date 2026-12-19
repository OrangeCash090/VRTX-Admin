--[[
	Loader.client.luau
	Author: @orangecash

    The client loader for VRTX Admin.
    Put this in StarterPlayerScripts.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")

require(Root:WaitForChild("Client"):WaitForChild("Core"):WaitForChild("Main"))
