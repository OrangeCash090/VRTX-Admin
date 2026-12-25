local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Protocol = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "fly",
	Aliases = {},
	Category = CategoryTypes.Character,
	Description = "Lets the target players fly.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},

	Run = function(context, params)
		local FlyServer = context.services.FlyServer
		local count = 0
		local lastErr = nil

		for _, player in ipairs(params.targets) do
			local ok, err = FlyServer.Start(player)

			if ok then
				if context.send(player, Protocol.Events.Fly, {
					active = true,
					speed = FlyServer.GetSpeed(player),
				}) then
					count += 1
				else
					FlyServer.Stop(player, false)
					lastErr = "no clients to send to"
				end
			else
				lastErr = err
			end
		end

		if count == 0 then
			return false, lastErr or "no clients to send to"
		end

		return true
	end,
}
