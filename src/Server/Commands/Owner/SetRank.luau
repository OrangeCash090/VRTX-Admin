local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Rank"))

local CLEAR_NAMES = {
	none = true,
	default = true,
	clear = true,
	remove = true,
}

local function parseLevel(text)
	local lower = string.lower(tostring(text or ""))

	if CLEAR_NAMES[lower] then
		return true, nil
	end

	for name, value in pairs(Rank) do
		if type(value) == "number" and string.lower(name) == lower then
			return true, value
		end
	end

	return false, nil
end

return {
	Name = "setrank",
	Aliases = { "setlevel" },
	Category = Category.General,
	Description = "Sets a persistent rank override for a user.",
	Level = Rank.Owner,
	Params = {
		{ Name = "target", Type = "string" },
		{ Name = "rank", Type = "string" },
	},
	Run = function(context, params)
		local valid, level = parseLevel(params.rank)

		if not valid then
			return false, "unknown rank '" .. tostring(params.rank) .. "'"
		end

		return context.services.Ranks.SetStored(context, params.target, level)
	end,
}
