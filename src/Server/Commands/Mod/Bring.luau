local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "bring",
	Aliases = {  },
	Category = CategoryTypes.Teleportation,
	Description = "Teleports the target players to you.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		local destination = context.services.Teleport.GetCFrame(context.executor)
		if not destination then return false, "you have no character" end

		for index, player in ipairs(params.targets) do
			if player ~= context.executor then
				context.services.Teleport.MoveTo(player, destination)
			end
		end

		return true
	end,
}
