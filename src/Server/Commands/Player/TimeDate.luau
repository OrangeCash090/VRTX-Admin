local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "timedate",
	Aliases = { "date" },
	Category = CategoryTypes.Information,
	Description = "Shows the current server time and date.",
	Level = RankTypes.Player,
	Params = {},
	Run = function(context)
		context.output("Server time: " .. os.date("%Y-%m-%d %H:%M:%S"))
		return true
	end,
}
