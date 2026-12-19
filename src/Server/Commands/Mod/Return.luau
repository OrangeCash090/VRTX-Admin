local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "return",
	Aliases = { "back" },
	Category = Category.Teleportation,
	Description = "Returns players to the position saved by :to.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players", Optional = true },
	},
	Run = function(context, params)
		local targets = params.targets or { context.executor }

		for _, player in ipairs(targets) do
			context.services.Players.Return(player)
		end

		return true
	end,
}
