local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local PlayerActions = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Players"))
local Warnings = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Data"):WaitForChild("Warnings"))

return {
	Name = "warns",
	Aliases = {},
	Category = Category.Information,
	Description = "Opens the warnings window for a player, online or offline.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "string" },
	},

	Run = function(context, params)
		local targetText = tostring(params.target)
		local userId, err = PlayerActions.ResolveUserId(targetText, context.executor, context.notify)

		if not userId then
			return false, err or ("could not resolve user '" .. targetText .. "'")
		end

		local online = Players:GetPlayerByUserId(userId)
		local name = if online then online.Name else nil

		if not name then
			local entries = Warnings.Entries(userId)

			if entries[1] and type(entries[1].targetName) == "string" and entries[1].targetName ~= "" then
				name = entries[1].targetName
			elseif PlayerActions.ParseUserId(targetText) then
				name = "User " .. tostring(userId)
			else
				name = targetText
			end
		end

		context.notify({
			kind = "showwindow",
			window = "LogsGUI",
			logType = "warns",
			logKey = "warns:" .. tostring(userId),
			targetId = userId,
			title = "VRTX Admin Warnings: " .. name,
			sortable = false,
		})

		return true
	end,
}
