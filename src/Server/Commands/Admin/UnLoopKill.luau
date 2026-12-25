local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Loops = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Loops"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Loops.Command({
	Name = "unloopkill",
	Aliases = { "unlk" },
	Category = CategoryTypes.Moderation,
	Description = "Stops loop-killing the target players.",
	Level = RankTypes.Admin,
	Action = "stop",
	Key = "loopkill",
})
