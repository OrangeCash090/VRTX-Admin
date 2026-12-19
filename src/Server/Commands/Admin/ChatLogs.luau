local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "chatlogs",
	Aliases = { "chlogs" },
	Category = Category.Information,
	Description = "Opens the chat log window.",
	Level = Rank.Admin,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "LogsGUI",
			logType = "chat",
		})

		return true
	end,
}
