local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))
local LogTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("LogTypes"))
local Targets = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Targets"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Moderation"):WaitForChild("Warnings"))

return {
	Name = "warns",
	Aliases = {},
	Category = CategoryTypes.Information,
	Description = "Opens the warnings window for a player, online or offline.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "target", Type = "string" },
	},

	Run = function(context, params)
		local targetText = tostring(params.target)
		local userId, err = Targets.ResolveUserId(targetText, context.executor, context.showWindow)

		if not userId then
			return false, err
		end

		local entries = Warnings.Entries(userId)
		local storedName = if entries[1] and type(entries[1].targetName) == "string" then entries[1].targetName else nil
		local name = Targets.ResolveName(userId, storedName or targetText)

		context.showWindow({
			window = WindowTypes.Logs,
			logType = LogTypes.Warns,
			logKey = "warns:" .. tostring(userId),
			targetId = userId,
			title = "VRTX Admin Warnings: " .. name,
			sortable = false,
		})

		return true
	end,
}
