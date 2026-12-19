local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "speed",
	Aliases = { "walkspeed", "ws" },
	Category = Category.Character,
	Description = "Sets WalkSpeed on the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "speed", Type = "number" },
	},

	Run = function(context, params)
		local speed = math.clamp(params.speed, 0, 1000)

		for _, player in ipairs(params.targets) do
			context.services.Players.SetWalkSpeed(player, speed)
		end

		return true
	end,
}
