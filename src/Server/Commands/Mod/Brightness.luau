local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "brightness",
	Aliases = {},
	Category = CategoryTypes.World,
	Description = "Changes the sunlight brightness.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "value", Type = "number" },
	},
	Service = "World",
	Method = "SetBrightness",
	Args = { "value" },
})
