local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "removefog",
	Aliases = { "nofog", "fogoff", "unfog" },
	Category = Category.World,
	Description = "Removes the fog.",
	Level = Rank.Mod,
	Params = {},
	Run = function(context, params)
		context.services.World.RemoveFog()
		return true
	end,
}
