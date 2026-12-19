local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "removetool",
	Aliases = { "rtool", "deltool" },
	Category = Category.Tools,
	Description = "Removes a named tool from the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "tool", Type = "string" },
	},
	Run = function(context, params)
		for _, player in ipairs(params.targets) do
			context.services.Tools.RemoveNamed(player, params.tool)
		end

		return true
	end,
}
