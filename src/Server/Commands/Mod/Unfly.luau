local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Protocol = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "unfly",
	Aliases = { "nofly" },
	Category = CategoryTypes.Character,
	Description = "Stops the target players from flying.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},

	Run = function(context, params)
		local FlyServer = context.services.FlyServer
		local count = 0

		for _, player in ipairs(params.targets) do
			FlyServer.Stop(player, false)

			if context.send(player, Protocol.Events.Fly, { active = false }) then
				count += 1
			end
		end

		if count == 0 then
			return false, "no clients to send to"
		end

		return true
	end,
}
