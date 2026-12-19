local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "damage",
	Aliases = { "hurt" },
	Category = Category.Character,
	Description = "Removes health from the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "amount", Type = "number" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.Damage(player, params.amount)
		end

		return true
	end,
}
