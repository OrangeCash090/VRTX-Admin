local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "removehats",
	Aliases = { "nohats", "clearhats", "rhats" },
	Category = Category.Appearance,
	Description = "Removes the target players' worn accessories.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.RemoveAccessories(player)
		end

		return true
	end,
}
