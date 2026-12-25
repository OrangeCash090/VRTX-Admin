local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "unban",
	Aliases = { },
	Category = CategoryTypes.Moderation,
	Description = "Removes a user's server ban and global ban.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		local userId, err = context.services.Targets.ResolveUserId(
			params.target,
			context.executor,
			context.showWindow,
			context.targetUserId
		)
		
		if not userId then return false, err end

		local targetName = context.services.Targets.ResolveName(userId, params.target)
		local ok, existed = context.services.Bans.RemovePersistent(userId)

		if not ok then
			return false, existed or "failed to remove ban"
		end

		local removedServer = context.services.Bans.Remove(userId) == true

		if not existed and not removedServer then
			return false, "that user is not banned"
		end

		context.output(string.format("Unbanned %s", targetName))
		return true
	end,
}
