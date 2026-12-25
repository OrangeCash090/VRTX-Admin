local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Loops = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Loops"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Loops.Command({
	Name = "loopheal",
	Aliases = { "lh" },
	Category = CategoryTypes.Character,
	Description = "Continuously heals the target players.",
	Level = RankTypes.Admin,
	Action = "start",
	Key = "loopheal",
	Interval = 0.25,
	Method = "Heal",
})
