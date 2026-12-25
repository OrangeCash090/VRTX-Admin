local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "teleport",
	Aliases = { "tp" },
	Category = CategoryTypes.Teleportation,
	Description = "Teleports player(s) to another player.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "who", Type = "players", Optional = true },
		{ Name = "destination", Type = "player", Optional = true },
	},

	Run = function(context, params)
		local who = params.who
		local destination = params.destination

		if not destination then
			if not who then
				return false, "provide a destination player, or use 'tp <who> <destination>'"
			end

			if #who ~= 1 then
				return false, "provide a destination player: 'tp all me' or 'tp <who> <destination>'"
			end

			destination = who[1]
			who = { context.executor }
		end

		local cframe = context.services.Teleport.GetCFrame(destination)

		if not cframe then
			return false, destination.Name .. " has no character"
		end

		local count = 0

		for _, player in ipairs(who) do
			if player ~= destination then
				if context.services.Teleport.MoveTo(player, cframe) then
					count += 1
				end
			end
		end

		if count == 0 then
			return false, "no players to teleport"
		end

		return true
	end,
}
