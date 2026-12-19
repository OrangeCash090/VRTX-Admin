local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "handto",
	Aliases = {  },
	Category = Category.Tools,
	Description = "Hands one of your tools to a player.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "player" },
		{ Name = "tool", Type = "string" },
	},
	Run = function(context, params)
		return context.services.Tools.HandTo(context.executor, params.target, params.tool)
	end,
}
