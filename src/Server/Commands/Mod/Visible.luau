local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "visible",
	Aliases = { "vis", "uninvisible" },
	Category = Category.Appearance,
	Description = "Makes the target players visible again.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.Visible(player)
		end

		return true
	end,
}
