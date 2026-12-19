local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "kill",
	Aliases = { },
	Category = Category.Moderation,
	Description = "Sets the target players' health to zero.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},

	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.Kill(player)
		end

		return true
	end,
}
