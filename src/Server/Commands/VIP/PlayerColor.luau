local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "playercolor",
	Aliases = { "col", "color", "bodycolor" },
	Category = Category.Appearance,
	Description = "Recolors the target players' characters, or uses a random color.",
	Level = Rank.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "color", Type = "color", Optional = true },
	},
	Run = function(context, params)
		local color = params.color or Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255))

		for _, player in ipairs(params.targets) do
			context.services.Players.SetColor(player, color)
		end

		return true
	end,
}
