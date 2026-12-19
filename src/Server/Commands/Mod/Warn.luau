local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local PlayerActions = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Players"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Data"):WaitForChild("Warnings"))

return {
	Name = "warn",
	Aliases = {},
	Category = Category.Moderation,
	Description = "Warns a player with a reason, online or offline.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "string" },
		{ Name = "reason", Type = "rest" },
	},

	Run = function(context, params)
		local targetText = tostring(params.target)
		local reason = context.services.Messages.Trim(params.reason)

		if reason == "" then
			return false, "usage: warn <target> <reason>"
		end

		local userId, err = PlayerActions.ResolveUserId(targetText, context.executor, context.notify)

		if not userId then
			return false, err or ("could not resolve user '" .. targetText .. "'")
		end

		local online = Players:GetPlayerByUserId(userId)
		local targetName = if online then online.Name else targetText
		local actorName = context.executor.Name
		local saved, addErr = Warnings.Add(userId, targetName, actorName, reason)

		if not saved then
			return false, addErr or "failed to save warning"
		end

		if online then
			context.send(online, {
				kind = "showwindow",
				window = "NotifyGUI",
				message = string.format("You have been warned by %s: %s", actorName, reason),
				header = "Warning:",
				title = "Warning",
				severity = "warning",
				anonymous = true,
			})
		end

		context.notifyOutput(string.format("Warned %s: %s", targetName, reason))
		return true
	end,
}
