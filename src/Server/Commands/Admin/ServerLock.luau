local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

return {
	Name = "serverlock",
	Aliases = { "slock", "lockserver" },
	Category = CategoryTypes.Moderation,
	Description = "Locks or unlocks the server. Locked servers reject new players unless they are whitelisted or have a rank above Admin.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "locked", Type = "boolean", Optional = true },
	},

	Run = function(context, params)
		local serverLock = context.services.ServerLock
		local value = params.locked

		if value == nil then
			value = not serverLock.IsLocked()
		end

		serverLock.SetLocked(value)

		context.output(if value then "Server locked." else "Server unlocked.")
		return true
	end,
}
