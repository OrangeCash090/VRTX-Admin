local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "copytools",
	Aliases = { "copytool" },
	Category = Category.Tools,
	Description = "Copies all tools from one player to another.",
	Level = Rank.Mod,
	Params = {
		{ Name = "from", Type = "player" },
		{ Name = "to", Type = "player" },
	},
	Run = function(context, params)
		return context.services.Tools.Copy(params.from, params.to)
	end,
}
