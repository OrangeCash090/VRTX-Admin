local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "transparency",
	Aliases = { "transp" },
	Category = Category.Appearance,
	Description = "Sets the transparency of the target players' characters.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "value", Type = "number" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.SetTransparency(player, params.value)
		end

		return true
	end,
}
