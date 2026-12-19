local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "fog",
	Aliases = {  },
	Category = Category.World,
	Description = "Sets the fog start and end distances.",
	Level = Rank.Mod,
	Params = {
		{ Name = "start", Type = "number" },
		{ Name = "end", Type = "number" },
	},
	Run = function(context, params)
		return context.services.World.SetFog(params.start, params["end"])
	end,
}
