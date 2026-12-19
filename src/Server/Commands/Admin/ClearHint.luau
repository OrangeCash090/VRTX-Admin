local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

return {
	Name = "clearhint",
	Aliases = { "clrhint", "clearh", "clrh" },
	Category = Category.Messages,
	Description = "Clears the hint banner for the target players.",
	Level = Rank.Admin,
	Params = {
		{ Name = "targets", Type = "players", ImplicitAll = true },
	},
	Run = function(context, params)
		local count = context.services.Messages.Send(context, params.targets, {
			kind = "hidewindow",
			window = "HintGUI",
		})

		if count == 0 then
			return false, "no clients to send to"
		end

		return true
	end,
}
