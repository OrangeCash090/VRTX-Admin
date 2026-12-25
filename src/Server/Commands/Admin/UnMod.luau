local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Ranks"):WaitForChild("Ranks"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Ranks.Command({
	Name = "unmod",
	Description = "Removes the Mod rank from the target user.",
	Level = RankTypes.Admin,
	Action = "unset",
	RankLevel = RankTypes.Mod,
	RankName = "Mod",
})
