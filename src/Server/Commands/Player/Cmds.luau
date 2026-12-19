local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "cmds",
	Aliases = { "commands", "cmdlist" },
	Category = Category.General,
	Description = "Opens the command window.",
	Level = Rank.Player,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "CommandsGUI",
		})

		return true
	end,
}
