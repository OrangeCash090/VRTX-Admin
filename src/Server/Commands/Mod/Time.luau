local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "time",
	Aliases = { "timeofday" },
	Category = CategoryTypes.World,
	Description = "Changes the time of day.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "hours", Type = "number" },
	},
	Service = "World",
	Method = "SetTime",
	Args = { "hours" },
})
