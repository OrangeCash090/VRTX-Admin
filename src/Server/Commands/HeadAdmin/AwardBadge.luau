local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Category = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Rank"))
local BadgeService = game:GetService("BadgeService")

return {
	Name = "awardbadge",
	Aliases = { "badge", "givebadge" },
	Category = Category.General,
	Description = "Awards a badge to the target players.",
	Level = Rank.HeadAdmin,
	Params = {
		{ Name = "targets", Type = "players" },
		{ Name = "badgeId", Type = "number" },
	},
	Run = function(context, params)
		local badgeId = tonumber(params.badgeId)

		if not badgeId or badgeId < 1 or badgeId % 1 ~= 0 then
			return false, "invalid badge id"
		end

		for _, player in ipairs(params.targets) do
			local ok, err = pcall(function()
				return BadgeService:AwardBadge(player, badgeId)
			end)

			if not ok then
				return false, "could not award badge " .. tostring(badgeId) .. ": " .. tostring(err)
			end
		end

		return true
	end,
}
