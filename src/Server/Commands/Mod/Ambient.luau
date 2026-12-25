local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "ambient",
	Aliases = {},
	Category = CategoryTypes.World,
	Description = "Changes the ambient lighting color.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "color", Type = "color" },
	},
	Service = "World",
	Method = "SetAmbient",
	Args = { "color" },
})
