local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "setserverhint",
	Aliases = { "setsh" },
	Description = "Sets a permanent anonymous hint banner from the server for the target players.",
	Level = Rank.Admin,
	Window = "HintGUI",
	Options = { anonymous = true, permanent = true },
})
