local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "ping",
	Aliases = {},
	Category = CategoryTypes.General,
	Description = "Checks that the command pipeline is working.",
	Level = RankTypes.Player,
	Params = {},

	Run = function(context)
		context.output("pong")
		return true
	end,
}
