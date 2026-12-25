local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "removetools",
	Aliases = { "notools", "rtools", "deltools" },
	Category = CategoryTypes.Tools,
	Description = "Removes every tool from the target players' backpacks and hands.",
	Level = RankTypes.Mod,
	Service = "Tools",
	Method = "RemoveAll",
})
