local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Messaging"):WaitForChild("Messages"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return Messages.Command({
	Name = "serverhint",
	Aliases = { "sh" },
	Description = "Shows an anonymous hint banner from the server to the target players.",
	Level = RankTypes.Admin,
	Window = WindowTypes.Hint,
	Options = { anonymous = true },
})
