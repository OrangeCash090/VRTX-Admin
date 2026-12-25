local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Protocol = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "flyspeed",
	Aliases = { "fspeed", "fs" },
	Category = CategoryTypes.Character,
	Description = "Sets the fly speed for the target players.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "speed", Type = "number" },
	},

	Run = function(context, params)
		local FlyServer = context.services.FlyServer

		for _, player in ipairs(params.targets) do
			local speed = FlyServer.SetSpeed(player, params.speed)
			context.send(player, Protocol.Events.Fly, { speed = speed })
		end

		return true
	end,
}
