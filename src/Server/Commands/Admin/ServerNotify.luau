local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Messaging"):WaitForChild("Messages"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return Messages.Command({
	Name = "servernotify",
	Aliases = { "sn" },
	Description = "Shows an anonymous notification from the server to the target players.",
	Level = RankTypes.Admin,
	Window = WindowTypes.Notify,
	Options = { anonymous = true },
})
