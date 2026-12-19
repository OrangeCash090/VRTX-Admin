local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "time",
	Aliases = { "timeofday" },
	Category = Category.World,
	Description = "Changes the time of day.",
	Level = Rank.Mod,
	Params = {
		{ Name = "hours", Type = "number" },
	},
	Run = function(context, params)
		context.services.World.SetTime(params.hours)
		return true
	end,
}
