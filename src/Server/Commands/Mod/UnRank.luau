local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Ranks"))

return {
	Name = "unrank",
	Aliases = {},
	Category = Category.General,
	Description = "Removes the target user's rank and returns them to the default rank.",
	Level = Rank.Mod,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		return Ranks.Clear(context, params.target)
	end,
}
