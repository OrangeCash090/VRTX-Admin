local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "brightness",
	Aliases = {  },
	Category = Category.World,
	Description = "Changes the sunlight brightness.",
	Level = Rank.Mod,
	Params = {
		{ Name = "value", Type = "number" },
	},
	Run = function(context, params)
		context.services.World.SetBrightness(params.value)
		return true
	end,
}
