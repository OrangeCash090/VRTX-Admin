local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return CommandFactory.TargetAction({
	Name = "speed",
	Aliases = { "walkspeed", "ws" },
	Category = CategoryTypes.Character,
	Description = "Sets WalkSpeed on the target players.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "speed", Type = "number" },
	},
	Method = "SetWalkSpeed",
	ArgName = "speed",
	Transform = function(value) return math.clamp(value, 0, 1000) end,
})
