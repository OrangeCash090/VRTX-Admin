local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))
local FlyConfig = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Misc"):WaitForChild("FlyConfig"))

return {
	Name = "flyspeed",
	Aliases = { "fspeed", "fs" },
	Category = Category.Character,
	Description = "Sets the fly speed for the target players.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "speed", Type = "number" },
	},

	Run = function(context, params)
		local speed = math.clamp(params.speed, FlyConfig.MinSpeed, FlyConfig.MaxSpeed)
		local FlyServer = context.services.FlyServer

		for _, player in ipairs(params.targets) do
			FlyServer.SetSpeed(player, speed)
			context.services.ClientEvents.Send(context, player, "fly", { speed = speed })
		end

		return true
	end,
}
