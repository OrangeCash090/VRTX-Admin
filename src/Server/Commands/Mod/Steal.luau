local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "steal",
	Aliases = { "stealtools" },
	Category = Category.Tools,
	Description = "Moves all tools from one player to another.",
	Level = Rank.Mod,
	Params = {
		{ Name = "from", Type = "player" },
		{ Name = "to", Type = "player" },
	},
	Run = function(context, params)
		return context.services.Tools.Steal(params.from, params.to)
	end,
}
