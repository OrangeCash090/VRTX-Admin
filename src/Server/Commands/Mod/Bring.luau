local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "bring",
	Aliases = {  },
	Category = Category.Teleportation,
	Description = "Teleports the target players to you.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		local destination = context.services.Players.GetCFrame(context.executor)
		if not destination then return false, "you have no character" end

		for index, player in ipairs(params.targets) do
			if player ~= context.executor then
				local offset = CFrame.new((index - 1) * 4, 0, 4)
				context.services.Players.MoveTo(player, destination * offset)
			end
		end

		return true
	end,
}
