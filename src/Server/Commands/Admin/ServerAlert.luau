local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "serveralert",
	Aliases = { "sa" },
	Description = "Shows an anonymous alert window from the server to the target players.",
	Level = Rank.Admin,
	Window = "AlertGUI",
	Options = { anonymous = true },
})
