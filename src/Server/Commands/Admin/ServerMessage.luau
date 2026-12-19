local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Messages = require(Root:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Messages"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))

return Messages.Command({
	Name = "servermessage",
	Aliases = { "sm" },
	Description = "Shows an anonymous message banner from the server to the target players.",
	Level = Rank.Admin,
	Window = "MessageGUI",
	Options = { anonymous = true },
})
