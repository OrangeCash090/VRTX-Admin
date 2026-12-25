local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "removehats",
	Aliases = { "nohats", "clearhats", "rhats" },
	Category = CategoryTypes.Appearance,
	Description = "Removes the target players' worn accessories.",
	Level = RankTypes.VIP,
	Method = "RemoveAccessories",
})
