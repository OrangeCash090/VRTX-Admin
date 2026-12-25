local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "fog",
	Aliases = {},
	Category = CategoryTypes.World,
	Description = "Sets the fog start and end distances.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "start", Type = "number" },
		{ Name = "end", Type = "number" },
	},
	Service = "World",
	Method = "SetFog",
	Args = { "start", "end" },
})
