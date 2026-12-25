local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CategoryTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

local BODY_PARTS = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }

local function setColor(player, color)
	local character = player.Character
	local bodyColors = character and character:FindFirstChildOfClass("BodyColors")

	if not bodyColors then return end

	for _, part in ipairs(BODY_PARTS) do
		bodyColors[part .. "Color3"] = color
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Color = color
		end
	end
end

return {
	Name = "playercolor",
	Aliases = { "col", "color", "bodycolor" },
	Category = CategoryTypes.Appearance,
	Description = "Recolors the target players' characters, or uses a random color.",
	Level = RankTypes.VIP,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "color", Type = "color", Optional = true },
	},
	Run = function(context, params)
		local color = params.color or Color3.fromRGB(math.random(0, 255), math.random(0, 255), math.random(0, 255))

		for _, player in ipairs(params.targets) do
			setColor(player, color)
		end

		return true
	end,
}
