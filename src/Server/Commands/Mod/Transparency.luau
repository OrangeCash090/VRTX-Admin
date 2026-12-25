local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "transparency",
	Aliases = { "transp" },
	Category = CategoryTypes.Appearance,
	Description = "Sets the transparency of the target players' characters.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "value", Type = "number" },
	},
	Method = "SetTransparency",
	ArgName = "value",
})
