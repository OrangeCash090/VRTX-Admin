--[[
	Server/Core/Runtime.luau
	Author: @orangecash

	This file creates or reuses runtime instances under the VRTXAdmin folder.

	Runtime.Ensure(
		string className, string name
	): Instance - Returns an existing child of the right class, or creates the
	requested instance after replacing any existing child with the wrong class.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")

local Runtime = {}

function Runtime.Ensure(className, name)
	local existing = Root:FindFirstChild(name)

	if existing then
		if existing:IsA(className) then
			return existing
		end

		existing:Destroy()
	end

	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = Root

	return instance
end

return Runtime
