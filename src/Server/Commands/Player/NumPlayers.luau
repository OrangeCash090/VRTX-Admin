local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))
local Players = game:GetService("Players")

return {
	Name = "numplayers",
	Aliases = { "pnum", "playercount" },
	Category = Category.Information,
	Description = "Tells you how many players are in the server.",
	Level = Rank.Player,
	Params = {},
	Run = function(context)
		context.notifyOutput(string.format("%d player(s) in the server", #Players:GetPlayers()))
		return true
	end,
}
