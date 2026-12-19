local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "light",
	Aliases = {  },
	Category = Category.Fun,
	Description = "Adds a colored light to the target players.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "color", Type = "color", Optional = true },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Effects.Light(player, params.color)
		end

		return true
	end,
}
