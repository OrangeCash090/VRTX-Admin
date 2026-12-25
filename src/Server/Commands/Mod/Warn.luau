local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = VRTXAdmin:WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))
local Protocol = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local Targets = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Targets"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Moderation"):WaitForChild("Warnings"))

return {
	Name = "warn",
	Aliases = {},
	Category = CategoryTypes.Moderation,
	Description = "Warns a player with a reason, online or offline.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "target", Type = "string" },
		{ Name = "reason", Type = "rest" },
	},

	Run = function(context, params)
		local reason = Parser.Trim(params.reason)

		if reason == "" then
			return false, "usage: warn <target> <reason>"
		end

		local userId, targetName = Targets.ResolveTarget(params.target, context.executor, context.showWindow)

		if not userId then
			return false, targetName
		end

		local online = Players:GetPlayerByUserId(userId)
		local actorName = context.executor.Name
		local saved, addErr = Warnings.Add(userId, targetName, actorName, reason)

		if not saved then
			return false, addErr or "failed to save warning"
		end

		if online then
			context.send(online, Protocol.Events.WindowShow, context.services.Messages.NotifyPayload(
				string.format("You have been warned by %s: %s", actorName, reason),
				{
					header = "Warning:",
					title = "Warning",
					severity = "warning",
				}
			))
		end

		context.output(string.format("Warned %s: %s", targetName, reason))
		return true
	end,
}
