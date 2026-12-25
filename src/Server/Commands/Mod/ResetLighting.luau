local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "resetlighting",
	Aliases = { "fixlighting" },
	Category = CategoryTypes.World,
	Description = "Restores the lighting values captured at server start.",
	Level = RankTypes.Mod,
	Service = "World",
	Method = "ResetLighting",
})
