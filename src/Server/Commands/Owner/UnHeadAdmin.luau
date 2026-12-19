local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local Ranks = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Actions"):WaitForChild("Ranks"))

return {
	Name = "unheadadmin",
	Aliases = {},
	Category = Category.General,
	Description = "Removes the HeadAdmin rank from the target user.",
	Level = Rank.Owner,
	Params = {
		{ Name = "target", Type = "string" },
	},
	Run = function(context, params)
		return Ranks.Unset(context, params.target, Rank.HeadAdmin, "HeadAdmin")
	end,
}
