local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Bans = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Moderation"):WaitForChild("Bans"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return Bans.Command({
	Name = "ban",
	Aliases = { "serverban", "sban" },
	Description = "Bans the target user from this server until it shuts down.",
	Level = RankTypes.Admin,
	Kind = "serverbanned",
	Persistent = false,
})
