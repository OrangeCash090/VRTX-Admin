local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Ranks"):WaitForChild("Ranks"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Ranks.Command({
	Name = "tempadmin",
	Description = "Temporarily gives the target user the Admin rank for this server.",
	Level = RankTypes.HeadAdmin,
	Action = "temp",
	RankLevel = RankTypes.Admin,
})
