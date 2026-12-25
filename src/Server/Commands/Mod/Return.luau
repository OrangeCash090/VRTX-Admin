local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "return",
	Aliases = { "back" },
	Category = CategoryTypes.Teleportation,
	Description = "Returns players to the position saved by :to.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players", Optional = true },
	},
	Run = function(context, params)
		local targets = params.targets or { context.executor }

		for _, player in ipairs(targets) do
			context.services.Teleport.Return(player)
		end

		return true
	end,
}
