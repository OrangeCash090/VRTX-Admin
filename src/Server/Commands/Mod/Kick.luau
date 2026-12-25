local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Permissions = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Access"):WaitForChild("Permissions"))

return {
	Name = "kick",
	Aliases = { "desboot" },
	Category = CategoryTypes.Moderation,
	Description = "Disconnects a player from the game.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "target", Type = "player" },
		{ Name = "reason", Type = "rest", Optional = true },
	},

	Run = function(context, params)
		local target = params.target

		if not Permissions.CanModerate(context.executor, target) then
			return false, "you cannot kick a player with the same or higher rank"
		end

		target:Kick(params.reason)
		return true
	end,
}
