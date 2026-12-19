local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "unban",
	Aliases = { },
	Category = Category.Moderation,
	Description = "Removes a user's server ban and global ban.",
	Level = Rank.Admin,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		local userId, err = context.services.Players.ResolveUserId(params.target, context.executor, context.notify)
		if not userId then return false, err end

		local ok, existed = context.services.Bans.RemovePersistent(userId)

		if not ok then
			return false, existed or "failed to remove ban"
		end

		local removedServer = context.services.Bans.Remove(userId) == true

		if not existed and not removedServer then
			return false, "that user is not banned"
		end

		context.notifyOutput(string.format("Unbanned %s", tostring(params.target)))
		return true
	end,
}
