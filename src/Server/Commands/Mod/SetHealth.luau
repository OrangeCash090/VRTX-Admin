local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "sethealth",
	Aliases = { "health" },
	Category = CategoryTypes.Character,
	Description = "Sets the target players' health and max health.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "health", Type = "number" },
	},
	Method = "SetHealth",
	ArgName = "health",
})
