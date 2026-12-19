local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "resetgravity",
	Aliases = { "fixgravity", "normalgravity" },
	Category = Category.World,
	Description = "Restores the workspace gravity captured at server start.",
	Level = Rank.Admin,
	Params = {},
	Run = function(context, params)
		context.services.World.ResetGravity()
		return true
	end,
}
