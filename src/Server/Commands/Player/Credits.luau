local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Category = require(Shared:WaitForChild("Category"))
local Rank = require(Shared:WaitForChild("Rank"))

local Credits = {
	"Made by @orangecash",
	"",
	"Attributions:",
	"Adonis Admin - Epix Incorporated",
	"ImGUI (VTGui) - Omar Cornut",
	"RBXUtility - Shaun Brown",
	"",
	"Special Thanks:",
	"@kindtracker - Fast respawn mechanism.",
	"@Xenix - vrtx file format docs.",
	"@Waset - Avatar thumbnail method.",
}

return {
	Name = "credits",
	Aliases = {},
	Category = Category.Information,
	Description = "Shows the credits for VRTX Admin.",
	Level = Rank.Player,
	Params = {},

	Run = function(context)
		context.notify({
			kind = "showwindow",
			window = "CreditsGUI",
			lines = Credits,
		})

		return true
	end,
}
