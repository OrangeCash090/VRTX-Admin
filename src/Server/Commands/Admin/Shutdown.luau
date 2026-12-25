local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Parser = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Parser"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "shutdown",
	Aliases = { "kickall" },
	Category = CategoryTypes.Moderation,
	Description = "Kicks every player in the server, regardless of rank.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "reason", Type = "rest", Optional = true },
	},

	Run = function(context, params)
		local reason = Parser.Trim(params.reason or "")

		if reason == "" then
			reason = "Server is shutting down."
		end

		for _, player in ipairs(Players:GetPlayers()) do
			player:Kick(reason)
		end

		return true
	end,
}
