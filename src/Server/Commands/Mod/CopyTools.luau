local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "copytools",
	Aliases = { "copytool" },
	Category = CategoryTypes.Tools,
	Description = "Copies all tools from one player to another.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "from", Type = "player" },
		{ Name = "to", Type = "player" },
	},
	Run = function(context, params)
		return context.services.Tools.Copy(params.from, params.to)
	end,
}
