local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "removetool",
	Aliases = { "rtool", "deltool" },
	Category = CategoryTypes.Tools,
	Description = "Removes a named tool from the target players.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "tool", Type = "string" },
	},
	Service = "Tools",
	Method = "RemoveNamed",
	ArgName = "tool",
})
