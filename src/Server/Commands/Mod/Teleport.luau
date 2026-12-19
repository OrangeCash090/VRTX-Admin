local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "teleport",
	Aliases = { "tp" },
	Category = Category.Teleportation,
	Description = "Teleports player(s) to another player.",
	Level = Rank.Mod,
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

		local cframe = context.services.Players.GetCFrame(destination)

		if not cframe then
			return false, destination.Name .. " has no character"
		end

		local count = 0

		for _, player in ipairs(who) do
			if player ~= destination then
				local offset = CFrame.new(count * 4, 0, 4)

				if context.services.Players.MoveTo(player, cframe * offset) then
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
