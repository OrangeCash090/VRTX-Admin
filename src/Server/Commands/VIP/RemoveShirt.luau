local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "removeshirt",
	Aliases = { "unshirt", "noshirt" },
	Category = CategoryTypes.Appearance,
	Description = "Removes the target players' shirts.",
	Level = RankTypes.VIP,
	Method = "RemoveClothing",
	StaticArg = "Shirt",
})
