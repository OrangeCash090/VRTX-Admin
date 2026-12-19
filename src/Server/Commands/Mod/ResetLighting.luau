local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "resetlighting",
	Aliases = { "fixlighting" },
	Category = Category.World,
	Description = "Restores the lighting values captured at server start.",
	Level = Rank.Mod,
	Params = {},
	Run = function(context, params)
		context.services.World.ResetLighting()
		return true
	end,
}
