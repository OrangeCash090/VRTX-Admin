local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "ping",
	Aliases = {},
	Category = Category.General,
	Description = "Checks that the command pipeline is working.",
	Level = Rank.Player,
	Params = {},

	Run = function(context)
		context.notifyOutput("pong")
		return true
	end,
}
