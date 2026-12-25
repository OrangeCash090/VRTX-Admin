local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Bans = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Moderation"):WaitForChild("Bans"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Bans.Command({
	Name = "permban",
	Aliases = { "pban" },
	Description = "Permanently bans the target user from the game.",
	Level = RankTypes.Admin,
	Kind = "banned",
	Persistent = true,
})
