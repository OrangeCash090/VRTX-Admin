local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "damage",
	Aliases = { "hurt" },
	Category = CategoryTypes.Character,
	Description = "Removes health from the target players.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "amount", Type = "number" },
	},
	Method = "Damage",
	ArgName = "amount",
})
