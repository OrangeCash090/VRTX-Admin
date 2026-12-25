local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "to",
	Aliases = { "goto" },
	Category = CategoryTypes.Teleportation,
	Description = "Teleports you to a player.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "destination", Type = "player" },
	},
	Run = function(context, params)
		local destinationCFrame = context.services.Teleport.GetCFrame(params.destination)

		if not destinationCFrame then
			return false, "target has no character"
		end

		context.services.Teleport.SetReturnPoint(context.executor)

		return context.services.Teleport.MoveToFacing(
			context.executor,
			destinationCFrame * CFrame.new(0, 0, -4),
			destinationCFrame.Position
		)
	end,
}
