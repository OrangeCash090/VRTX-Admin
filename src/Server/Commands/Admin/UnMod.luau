local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Ranks"))

return {
	Name = "unmod",
	Aliases = {},
	Category = Category.General,
	Description = "Removes the Mod rank from the target user.",
	Level = Rank.Admin,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		return Ranks.Unset(context, params.target, Rank.Mod, "Mod")
	end,
}
