local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "sethealth",
	Aliases = { "health" },
	Category = Category.Character,
	Description = "Sets the target players' health and max health.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "health", Type = "number" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.SetHealth(player, params.health)
		end

		return true
	end,
}
