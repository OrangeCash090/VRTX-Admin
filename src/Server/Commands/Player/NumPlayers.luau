local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Players = game:GetService("Players")

return {
	Name = "numplayers",
	Aliases = { "pnum", "playercount" },
	Category = CategoryTypes.Information,
	Description = "Tells you how many players are in the server.",
	Level = RankTypes.Player,
	Params = {},
	Run = function(context)
		context.output(string.format("%d player(s) in the server", #Players:GetPlayers()))
		return true
	end,
}
