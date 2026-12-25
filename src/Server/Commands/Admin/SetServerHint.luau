local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Messaging"):WaitForChild("Messages"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return Messages.Command({
	Name = "setserverhint",
	Aliases = { "setsh" },
	Description = "Sets a permanent anonymous hint banner from the server for the target players.",
	Level = RankTypes.Admin,
	Window = WindowTypes.Hint,
	Options = { anonymous = true, permanent = true },
})
