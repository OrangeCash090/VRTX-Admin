local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "modlogs",
	Aliases = { "moderationlogs" },
	Category = Category.Information,
	Description = "Opens the moderation command log window.",
	Level = Rank.Admin,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "LogsGUI",
			logType = "mod",
		})

		return true
	end,
}
