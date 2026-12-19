local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "thaw",
	Aliases = { "unfreeze", "unice" },
	Category = Category.Moderation,
	Description = "Unfreezes the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.Thaw(player)
		end

		return true
	end,
}
