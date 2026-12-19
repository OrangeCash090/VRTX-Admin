local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "ambient",
	Aliases = {  },
	Category = Category.World,
	Description = "Changes the ambient lighting color.",
	Level = Rank.Mod,
	Params = {
		{ Name = "color", Type = "color" },
	},
	Run = function(context, params)
		context.services.World.SetAmbient(params.color)
		return true
	end,
}
