local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Category = require(Shared:WaitForChild("Category"))
local Rank = require(Shared:WaitForChild("Rank"))
local Version = require(Shared:WaitForChild("Version"))

return {
	Name = "info",
	Aliases = { "version" },
	Category = Category.Information,
	Description = "Shows information about VRTX Admin.",
	Level = Rank.Player,
	Params = {},

	Run = function(context)
		context.notifyOutput(string.format(
			"%s\nServer-authoritative admin system for Vortex.",
			Version
		))
		return true
	end,
}
