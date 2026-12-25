local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CommandFactory = require(VRTXAdmin:WaitForChild("Server"):WaitForChild("Dispatch"):WaitForChild("CommandFactory"))
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))
local WindowTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("WindowTypes"))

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

return CommandFactory.Window({
	Name = "credits",
	Aliases = {},
	Category = CategoryTypes.Information,
	Description = "Shows the credits for VRTX Admin.",
	Level = RankTypes.Player,
	Window = WindowTypes.Credits,
	Payload = { lines = Credits },
})
