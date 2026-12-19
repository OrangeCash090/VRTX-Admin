--[[
	Library/Models/JailModel.luau
	Author: @orangecash

	This file is generated from Jail.vrtx by tools/vrtx_to_lua.py. It builds and
	returns a Model template for the jail command.
]]--

local __instances = {}
__instances[1] = Instance.new("Model")
__instances[2] = Instance.new("Part")
__instances[3] = Instance.new("Part")
__instances[4] = Instance.new("Part")
__instances[5] = Instance.new("Part")
__instances[6] = Instance.new("Part")
__instances[7] = Instance.new("Part")

__instances[1].Name = "Model"
__instances[2].Name = "Part"
__instances[2].CFrame = CFrame.new(0, 0, 2.5)
__instances[2].Material = Enum.Material.Glass
__instances[2].Size = Vector3.new(6, 6, 1)
__instances[2].Color = Color3.new(0.384313732, 0.87843138, 1)
__instances[2].Transparency = 0.75
__instances[3].Name = "Part"
__instances[3].CFrame = CFrame.new(2.5, 0, 0)
__instances[3].Material = Enum.Material.Glass
__instances[3].Size = Vector3.new(1, 6, 4)
__instances[3].Color = Color3.new(0.384313732, 0.87843138, 1)
__instances[3].Transparency = 0.75
__instances[4].Name = "Part"
__instances[4].CFrame = CFrame.new(-2.5, 0, 0, 0, -1, 0, 0)
__instances[4].Material = Enum.Material.Glass
__instances[4].Size = Vector3.new(1, 6, 4)
__instances[4].Color = Color3.new(0.384313732, 0.87843138, 1)
__instances[4].Transparency = 0.75
__instances[5].Name = "Part"
__instances[5].CFrame = CFrame.new(0, 0, -2.5, 0, -1, 0, 0)
__instances[5].Material = Enum.Material.Glass
__instances[5].Size = Vector3.new(6, 6, 1)
__instances[5].Color = Color3.new(0.384313732, 0.87843138, 1)
__instances[5].Transparency = 0.75
__instances[6].Name = "Part"
__instances[6].CFrame = CFrame.new(0, 3.50000048, 0)
__instances[6].Material = Enum.Material.Plastic
__instances[6].Size = Vector3.new(6, 1, 6)
__instances[6].Color = Color3.new(0, 0, 0)
__instances[7].Name = "Part"
__instances[7].CFrame = CFrame.new(0, -3.49999952, 0)
__instances[7].Material = Enum.Material.Plastic
__instances[7].Size = Vector3.new(6, 1, 6)
__instances[7].Color = Color3.new(0, 0, 0)

__instances[2].Parent = __instances[1]
__instances[3].Parent = __instances[1]
__instances[4].Parent = __instances[1]
__instances[5].Parent = __instances[1]
__instances[6].Parent = __instances[1]
__instances[7].Parent = __instances[1]

return __instances[1]
