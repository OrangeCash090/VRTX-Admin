local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Protocol = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

return {
	Name = "clearhint",
	Aliases = { "clrhint", "clearh", "clrh" },
	Category = CategoryTypes.Messages,
	Description = "Clears the hint banner for the target players.",
	Level = RankTypes.Admin,
	Params = {
		{ Name = "targets", Type = "players", ImplicitAll = true },
	},
	Run = function(context, params)
		local count = context.services.Messages.Send(context, params.targets, Protocol.Events.WindowHide, {
			window = WindowTypes.Hint,
		})

		if count == 0 then
			return false, "no clients to send to"
		end

		return true
	end,
}
