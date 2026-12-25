local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "respawn",
	Aliases = { "re", "reset", "res" },
	Category = CategoryTypes.Character,
	Description = "Respawns the target players instantly at their current position.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		context.services.Respawn.RespawnMany(params.targets)
		return true
	end,
}
