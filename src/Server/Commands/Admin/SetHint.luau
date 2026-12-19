local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "sethint",
	Aliases = { "seth" },
	Description = "Sets a permanent hint banner for the target players.",
	Level = Rank.Admin,
	Window = "HintGUI",
	Options = { permanent = true },
})
