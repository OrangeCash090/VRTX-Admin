local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Loops = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Loops"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Loops.Command({
	Name = "loopkill",
	Aliases = { "lk" },
	Category = CategoryTypes.Moderation,
	Description = "Repeatedly kills the target players.",
	Level = RankTypes.Admin,
	Action = "start",
	Key = "loopkill",
	Interval = 0.5,
	Method = "Kill",
})
