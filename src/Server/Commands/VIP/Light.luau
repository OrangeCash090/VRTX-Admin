local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Effects = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Effects"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Effects.Command({
	Name = "light",
	Description = "Adds a colored light to the target players.",
	Level = RankTypes.VIP,
	Method = "Light",
	Color = true,
})
