local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "removeshirt",
	Aliases = { "unshirt", "noshirt" },
	Category = Category.Appearance,
	Description = "Removes the target players' shirts.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.RemoveClothing(player, "Shirt")
		end

		return true
	end,
}
