local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "loopheal",
	Aliases = { "lh" },
	Category = Category.Character,
	Description = "Continuously heals the target players.",
	Level = Rank.Admin,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		local Loops = context.services.Loops
		local Actions = context.services.Players

		for _, player in ipairs(params.targets) do
			Loops.Start(Loops.Key("loopheal", player), 0.25, function()
				Actions.Heal(player)
			end)
		end

		return true
	end,
}
