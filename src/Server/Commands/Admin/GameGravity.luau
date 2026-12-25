local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.ServiceCall({
	Name = "gamegravity",
	Aliases = { "ggrav", "gamegrav", "workspacegrav" },
	Category = CategoryTypes.World,
	Description = "Sets Workspace.Gravity.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "value", Type = "number" },
	},
	Service = "World",
	Method = "SetGravity",
	Args = { "value" },
})
