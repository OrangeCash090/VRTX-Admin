local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Messaging"):WaitForChild("Messages"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return Messages.Command({
	Name = "sethint",
	Aliases = { "seth" },
	Description = "Sets a permanent hint banner for the target players.",
	Level = RankTypes.Admin,
	Window = WindowTypes.Hint,
	Options = { permanent = true },
})
