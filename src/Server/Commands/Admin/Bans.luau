local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))
local LogTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("LogTypes"))

return CommandFactory.Window({
	Name = "bans",
	Aliases = { },
	Category = CategoryTypes.Information,
	Description = "Opens the bans window.",
	Level = RankTypes.Admin,
	Window = WindowTypes.Logs,
	Payload = {
		logType = LogTypes.Bans,
		logKey = LogTypes.Bans,
		title = "VRTX Admin Bans",
		sortable = false,
	},
})
