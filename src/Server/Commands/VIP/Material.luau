local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "material",
	Aliases = { "mat" },
	Category = Category.Appearance,
	Description = "Sets the target players' body material.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "material", Type = "material" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Players.SetMaterial(player, params.material)
		end

		return true
	end,
}
