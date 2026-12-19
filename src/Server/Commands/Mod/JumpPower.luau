local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "jumppower",
	Aliases = { "jp", "jpower", "setjumppower" },
	Category = Category.Character,
	Description = "Sets the target players' jump power.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "power", Type = "number" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.SetJumpPower(player, params.power)
		end

		return true
	end,
}
