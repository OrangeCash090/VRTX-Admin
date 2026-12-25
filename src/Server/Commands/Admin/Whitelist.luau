local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "whitelist",
	Aliases = { "wl" },
	Category = CategoryTypes.Moderation,
	Description = "Allows a player to join the server while it is locked.",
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

		local ok, err = context.services.ServerLock.AddWhitelist(userId)

		if not ok then
			return false, err or "failed to whitelist player"
		end

		context.output(string.format("Whitelisted %s", targetName))
		return true
	end,
}
