local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "logs",
	Aliases = { "commandlogs", "clogs" },
	Category = Category.Information,
	Description = "Opens the command log window.",
	Level = Rank.Admin,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "LogsGUI",
			logType = "command",
		})

		return true
	end,
}
