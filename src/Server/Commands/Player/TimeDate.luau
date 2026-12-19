local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "timedate",
	Aliases = { "date" },
	Category = Category.Information,
	Description = "Shows the current server time and date.",
	Level = Rank.Player,
	Params = {},
	Run = function(context)
		context.notifyOutput("Server time: " .. os.date("%Y-%m-%d %H:%M:%S"))
		return true
	end,
}
