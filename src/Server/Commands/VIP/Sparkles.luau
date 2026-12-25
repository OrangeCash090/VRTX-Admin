local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Effects = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Effects"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Effects.Command({
	Name = "sparkles",
	Description = "Puts sparkles on the target players.",
	Level = RankTypes.VIP,
	Method = "Sparkles",
	Color = true,
})
