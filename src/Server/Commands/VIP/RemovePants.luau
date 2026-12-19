local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "removepants",
	Aliases = { "unpants", "nopants" },
	Category = Category.Appearance,
	Description = "Removes the target players' pants.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.RemoveClothing(player, "Pants")
		end

		return true
	end,
}
