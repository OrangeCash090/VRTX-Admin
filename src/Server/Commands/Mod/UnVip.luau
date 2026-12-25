local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Ranks"):WaitForChild("Ranks"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Ranks.Command({
	Name = "unvip",
	Description = "Removes the VIP rank from the target user.",
	Level = RankTypes.Mod,
	Action = "unset",
	RankLevel = RankTypes.VIP,
	RankName = "VIP",
})
