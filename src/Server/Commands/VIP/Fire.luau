local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "fire",
	Aliases = {},
	Category = Category.Fun,
	Description = "Sets the target players on fire.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "color", Type = "color", Optional = true },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Effects.Fire(player, params.color)
		end

		return true
	end,
}
