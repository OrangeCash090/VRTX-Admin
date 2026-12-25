local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))
local LogTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("LogTypes"))

return CommandFactory.Window({
	Name = "chatlogs",
	Aliases = { "chlogs" },
	Category = CategoryTypes.Information,
	Description = "Opens the chat log window.",
	Level = RankTypes.Mod,
	Window = WindowTypes.Logs,
	Payload = { logType = LogTypes.Chat },
})
