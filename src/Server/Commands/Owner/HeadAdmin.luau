local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Ranks"))

return {
	Name = "headadmin",
	Aliases = {},
	Category = Category.General,
	Description = "Sets the target user's rank to HeadAdmin.",
	Level = Rank.Owner,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		return Ranks.SetPersistent(context, params.target, Rank.HeadAdmin)
	end,
}
