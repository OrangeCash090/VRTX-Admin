local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "message",
	Aliases = { "m" },
	Description = "Shows a message banner to the target players.",
	Level = Rank.Mod,
	Window = "MessageGUI",
})
