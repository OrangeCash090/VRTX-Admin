local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))
local Permissions = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Server"):WaitForChild("Access"):WaitForChild("Permissions"))

return {
	Name = "kick",
	Aliases = { "desboot" },
	Category = Category.Moderation,
	Description = "Disconnects a player from the game.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "player" },
		{ Name = "reason", Type = "rest", Optional = true },
	},

	Run = function(context, params)
		local target = params.target

		if not Permissions.CanModerate(context.executor, target) then
			return false, "you cannot kick a player with the same or higher rank"
		end

		return context.services.Players.Kick(target, params.reason)
	end,
}
