local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "serverhint",
	Aliases = { "sh" },
	Description = "Shows an anonymous hint banner from the server to the target players.",
	Level = Rank.Admin,
	Window = "HintGUI",
	Options = { anonymous = true },
})
