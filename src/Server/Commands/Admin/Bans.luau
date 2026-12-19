local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "bans",
	Aliases = { "serverbans" },
	Category = Category.Information,
	Description = "Opens the bans window.",
	Level = Rank.Admin,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "LogsGUI",
			logType = "bans",
			logKey = "bans",
			title = "VRTX Admin Bans",
			sortable = false,
		})

		return true
	end,
}
