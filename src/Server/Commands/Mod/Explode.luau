local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "explode",
	Aliases = {},
	Category = Category.Moderation,
	Description = "Explodes the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "radius", Type = "number", Optional = true },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.Explode(player, params.radius)
		end

		return true
	end,
}
