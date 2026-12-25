local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "steal",
	Aliases = { "stealtools" },
	Category = CategoryTypes.Tools,
	Description = "Moves all tools from one player to another.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "from", Type = "player" },
		{ Name = "to", Type = "player" },
	},
	Run = function(context, params)
		return context.services.Tools.Steal(params.from, params.to)
	end,
}
