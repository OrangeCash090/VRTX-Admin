local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "ranks",
	Aliases = {},
	Category = Category.Information,
	Description = "Opens the ranked player list window.",
	Level = Rank.Player,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "RanksGUI",
		})

		return true
	end,
}
