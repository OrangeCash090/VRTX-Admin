local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "respawn",
	Aliases = { "re", "reset", "res" },
	Category = Category.Character,
	Description = "Respawns the target players instantly at their current position.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		context.services.Players.RespawnMany(params.targets)
		return true
	end,
}
