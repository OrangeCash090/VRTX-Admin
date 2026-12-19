local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "serverlock",
	Aliases = { "slock", "lockserver" },
	Category = Category.Moderation,
	Description = "Locks or unlocks the server. Locked servers reject new non-Mod players.",
	Level = Rank.Admin,
	Params = {
		{ Name = "locked", Type = "boolean", Optional = true },
	},

	Run = function(context, params)
		local server = context.services.Server
		local value = params.locked

		if value == nil then
			value = not server.IsLocked()
		end

		server.SetLocked(value)

		context.notifyOutput(if value then "Server locked." else "Server unlocked.")
		return true
	end,
}
