local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "hint",
	Aliases = { "h" },
	Description = "Shows a small hint banner at the top of the target players' screens.",
	Level = Rank.Mod,
	Window = "HintGUI",
})
