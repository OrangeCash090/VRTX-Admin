local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Messaging"):WaitForChild("Messages"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return Messages.Command({
	Name = "serveralert",
	Aliases = { "sa" },
	Description = "Shows an anonymous alert window from the server to the target players.",
	Level = RankTypes.Admin,
	Window = WindowTypes.Alert,
	Options = { anonymous = true },
})
