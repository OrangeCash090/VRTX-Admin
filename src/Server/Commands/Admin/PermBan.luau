local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local Permissions = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Access"):WaitForChild("Permissions"))
local Players = game:GetService("Players")

return {
	Name = "permban",
	Aliases = { "pban" },
	Category = Category.Moderation,
	Description = "Permanently bans the target user from the game.",
	Level = Rank.Admin,
	Params = {
		{ Name = "target", Type = "string" },
		{ Name = "reason", Type = "rest", Optional = true },
	},
	Run = function(context, params)
		local userId, err = context.services.Players.ResolveUserId(params.target, context.executor, context.notify)
		if not userId then return false, err end

		local online = Players:GetPlayerByUserId(userId)
		local targetId = context.services.Players.ParseUserId(params.target)
		local targetLevel = if online then Permissions.GetLevel(online) else Permissions.GetConfiguredLevel(if targetId then "" else params.target, userId)

		if online ~= context.executor and Permissions.GetLevel(context.executor) <= targetLevel then
			return false, "you cannot ban a player with the same or higher rank"
		end

		local reason = params.reason
		if reason == "" then reason = "No reason provided" end

		local actorName = context.executor.Name
		local userName = if online then online.Name else (if targetId then nil else params.target)

		local saved, saveErr = context.services.Bans.AddPersistent(userId, reason, actorName, "banned", userName)

		if not saved then
			return false, saveErr or "failed to save ban"
		end

		if online then online:Kick("Banned from this game: " .. reason) end
		return true
	end,
}
