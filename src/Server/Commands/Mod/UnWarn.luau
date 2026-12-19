local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local PlayerActions = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Players"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Data"):WaitForChild("Warnings"))

return {
	Name = "unwarn",
	Aliases = {},
	Category = Category.Moderation,
	Description = "Removes a warning with the given reason from a player, online or offline.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "string" },
		{ Name = "reason", Type = "rest" },
	},

	Run = function(context, params)
		local targetText = tostring(params.target)
		local reason = context.services.Messages.Trim(params.reason)

		if reason == "" then
			return false, "usage: unwarn <target> <reason>"
		end

		local userId, err = PlayerActions.ResolveUserId(targetText, context.executor, context.notify)

		if not userId then
			return false, err or ("could not resolve user '" .. targetText .. "'")
		end

		local removed, removeErr = Warnings.Remove(userId, reason)

		if not removed then
			return false, removeErr or "failed to remove warning"
		end

		context.notifyOutput(string.format("Removed warning from %s: %s", targetText, reason))
		return true
	end,
}
