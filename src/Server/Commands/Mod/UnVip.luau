local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Ranks"))

return {
	Name = "unvip",
	Aliases = {},
	Category = Category.General,
	Description = "Removes the VIP rank from the target user.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		return Ranks.Unset(context, params.target, Rank.VIP, "VIP")
	end,
}
