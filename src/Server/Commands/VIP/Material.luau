local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "material",
	Aliases = { "mat" },
	Category = CategoryTypes.Appearance,
	Description = "Sets the target players' body material.",
	Level = RankTypes.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "material", Type = "material" },
	},
	Method = "SetMaterial",
	ArgName = "material",
})
