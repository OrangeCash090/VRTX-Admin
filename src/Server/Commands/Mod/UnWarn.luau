local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = VRTXAdmin:WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Targets = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Targets"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Moderation"):WaitForChild("Warnings"))

return {
	Name = "unwarn",
	Aliases = {},
	Category = CategoryTypes.Moderation,
	Description = "Removes a warning with the given reason from a player, online or offline.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "target", Type = "string" },
		{ Name = "reason", Type = "rest" },
	},

	Run = function(context, params)
		local reason = Parser.Trim(params.reason)

		if reason == "" then
			return false, "usage: unwarn <target> <reason>"
		end

		local userId, targetName = Targets.ResolveTarget(
			params.target,
			context.executor,
			context.showWindow,
			context.targetUserId
		)

		if not userId then
			return false, targetName
		end

		local removed, removeErr = Warnings.Remove(userId, reason)

		if not removed then
			return false, removeErr or "failed to remove warning"
		end

		context.output(string.format("Removed warning from %s: %s", targetName, reason))
		return true
	end,
}
