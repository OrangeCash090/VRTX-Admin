local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRTXAdmin = ReplicatedStorage:WaitForChild("VRTXAdmin")
local CategoryTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(VRTXAdmin:WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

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

	for name, value in pairs(RankTypes) do
		if type(value) == "number" and string.lower(name) == lower then
			return true, value
		end
	end

	return false, nil
end

return {
	Name = "setrank",
	Aliases = { "setlevel" },
	Category = CategoryTypes.General,
	Description = "Sets a persistent rank override for a user.",
	Level = RankTypes.Owner,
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
