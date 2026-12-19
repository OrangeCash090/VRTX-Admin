local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "fling",
	Aliases = {},
	Category = Category.Character,
	Description = "Flings the target players into the air.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},

	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.Fling(player)
		end

		return true
	end,
}
