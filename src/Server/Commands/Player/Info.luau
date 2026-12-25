local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local Version = require(Shared:WaitForChild("Version"))

return {
	Name = "info",
	Aliases = { "version" },
	Category = CategoryTypes.Information,
	Description = "Shows information about VRTX Admin.",
	Level = RankTypes.Player,
	Params = {},

	Run = function(context)
		context.output(string.format(
			"%s\nServer-authoritative admin system for Vortex.",
			Version
		))
		return true
	end,
}
