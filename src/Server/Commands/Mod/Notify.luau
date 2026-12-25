local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Messaging"):WaitForChild("Messages"))
local RankTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(Root:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return Messages.Command({
	Name = "notify",
	Aliases = { "n" },
	Description = "Shows a small client notification to the target players.",
	Level = RankTypes.Mod,
	Window = WindowTypes.Notify,
})
