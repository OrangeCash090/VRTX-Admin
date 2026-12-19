local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "unfly",
	Aliases = { "nofly" },
	Category = Category.Character,
	Description = "Stops the target players from flying.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},

	Run = function(context, params)
		local FlyServer = context.services.FlyServer

		for _, player in ipairs(params.targets) do
			FlyServer.Stop(player, false)
		end

		local count = context.services.ClientEvents.SendMany(context, params.targets, "fly", {
			active = false,
		})

		if count == 0 then
			return false, "no clients to send to"
		end

		return true
	end,
}
