local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "unwhitelist",
	Aliases = { "unwl", "removewhitelist" },
	Category = CategoryTypes.Moderation,
	Description = "Removes a player from the server lock whitelist.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "target", Type = "string" },
	},

	Run = function(context, params)
		local userId, targetName = context.services.Targets.ResolveTarget(
			params.target,
			context.executor,
			context.showWindow
		)

		if not userId then
			return false, targetName
		end

		local ok, existed = context.services.ServerLock.RemoveWhitelist(userId)

		if not ok then
			return false, existed or "failed to remove whitelist entry"
		end

		if not existed then
			return false, "that player is not whitelisted"
		end

		context.output(string.format("Removed %s from the whitelist", targetName))
		return true
	end,
}
