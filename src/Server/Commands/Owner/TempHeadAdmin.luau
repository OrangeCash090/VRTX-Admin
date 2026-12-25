local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Ranks"):WaitForChild("Ranks"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Ranks.Command({
	Name = "tempheadadmin",
	Description = "Temporarily gives the target user the HeadAdmin rank for this server.",
	Level = RankTypes.Owner,
	Action = "temp",
	RankLevel = RankTypes.HeadAdmin,
})
