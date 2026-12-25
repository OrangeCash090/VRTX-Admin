local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Ranks"):WaitForChild("Ranks"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Ranks.Command({
	Name = "headadmin",
	Description = "Sets the target user's rank to HeadAdmin.",
	Level = RankTypes.Owner,
	Action = "set",
	RankLevel = RankTypes.HeadAdmin,
})
