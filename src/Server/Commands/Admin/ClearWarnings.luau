local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Targets = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Targets"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Moderation"):WaitForChild("Warnings"))

return {
	Name = "clearwarnings",
	Aliases = { "clearwarns", "clrwarns" },
	Category = CategoryTypes.Moderation,
	Description = "Removes all warnings from a player, online or offline.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "target", Type = "string" },
	},

	Run = function(context, params)
		local userId, targetName = Targets.ResolveTarget(params.target, context.executor, context.showWindow)

		if not userId then
			return false, targetName
		end

		local cleared, clearErr = Warnings.Clear(userId)

		if not cleared then
			return false, clearErr or "failed to clear warnings"
		end

		context.output(string.format("Cleared all warnings for %s", targetName))
		return true
	end,
}
