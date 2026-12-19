local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "to",
	Aliases = { "goto" },
	Category = Category.Teleportation,
	Description = "Teleports you to a player.",
	Level = Rank.Mod,
	Params = {
		{ Name = "destination", Type = "player" },
	},
	Run = function(context, params)
		local destinationCFrame = context.services.Players.GetCFrame(params.destination)

		if not destinationCFrame then
			return false, "target has no character"
		end

		context.services.Players.SetReturnPoint(context.executor)

		return context.services.Players.MoveToFacing(
			context.executor,
			destinationCFrame * CFrame.new(0, 0, -4),
			destinationCFrame.Position
		)
	end,
}
