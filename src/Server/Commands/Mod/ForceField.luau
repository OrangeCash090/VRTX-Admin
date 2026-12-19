local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "forcefield",
	Aliases = { "ff" },
	Category = Category.Character,
	Description = "Gives a force field to the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "visible", Type = "boolean", Optional = true },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.ForceField(player, params.visible)
		end

		return true
	end,
}
