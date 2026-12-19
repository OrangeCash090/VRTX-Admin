local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "loopkill",
	Aliases = { "lk" },
	Category = Category.Moderation,
	Description = "Repeatedly kills the target players.",
	Level = Rank.Admin,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		local Loops = context.services.Loops
		local Actions = context.services.Players

		for _, player in ipairs(params.targets) do
			Loops.Start(Loops.Key("loopkill", player), 0.5, function()
				Actions.Kill(player)
			end)
		end

		return true
	end,
}
