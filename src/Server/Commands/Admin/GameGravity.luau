local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "gamegravity",
	Aliases = { "ggrav", "gamegrav", "workspacegrav" },
	Category = Category.World,
	Description = "Sets Workspace.Gravity.",
	Level = Rank.Admin,
	Params = {
		{ Name = "value", Type = "number" },
	},
	Run = function(context, params)
		context.services.World.SetGravity(params.value)
		return true
	end,
}
