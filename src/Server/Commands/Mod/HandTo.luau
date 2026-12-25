local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "handto",
	Aliases = {  },
	Category = CategoryTypes.Tools,
	Description = "Hands one of your tools to a player.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "target", Type = "player" },
		{ Name = "tool", Type = "string" },
	},
	Run = function(context, params)
		return context.services.Tools.HandTo(context.executor, params.target, params.tool)
	end,
}
