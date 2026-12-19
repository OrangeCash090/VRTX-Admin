local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local PlayerActions = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Players"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Data"):WaitForChild("Warnings"))

return {
	Name = "clearwarnings",
	Aliases = { "clearwarns", "clrwarns" },
	Category = Category.Moderation,
	Description = "Removes all warnings from a player, online or offline.",
	Level = Rank.Admin,
	Params = {
		{ Name = "target", Type = "string" },
	},

	Run = function(context, params)
		local targetText = tostring(params.target)
		local userId, err = PlayerActions.ResolveUserId(targetText, context.executor, context.notify)

		if not userId then
			return false, err or ("could not resolve user '" .. targetText .. "'")
		end

		local cleared, clearErr = Warnings.Clear(userId)

		if not cleared then
			return false, clearErr or "failed to clear warnings"
		end

		context.notifyOutput(string.format("Cleared all warnings for %s", targetText))
		return true
	end,
}
