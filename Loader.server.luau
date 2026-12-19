--[[
	Loader.server.luau
	Author: @orangecash

    The server loader for VRTX Admin.
    Put this in ServerScriptService.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")

require(Root:WaitForChild("Server"):WaitForChild("Core"):WaitForChild("Main"))
