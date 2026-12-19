local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "unloopkill",
	Aliases = { "unlk" },
	Category = Category.Moderation,
	Description = "Stops loop-killing the target players.",
	Level = Rank.Admin,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Loops.Stop(context.services.Loops.Key("loopkill", player))
		end

		return true
	end,
}
