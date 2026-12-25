local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "fogcolor",
	Aliases = {},
	Category = CategoryTypes.World,
	Description = "Changes the fog color.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "color", Type = "color" },
	},
	Service = "World",
	Method = "SetFogColor",
	Args = { "color" },
})
