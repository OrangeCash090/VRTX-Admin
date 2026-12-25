--[[
	Shared/Types/RankTypes.luau
	Author: @orangecash

	This file defines the rank level enum, the level-to-name mapping, and rank
	validation helpers.

	RankTypes.IsValid(int level): bool - Returns whether the numeric level is defined
	in RankTypes.Names.

	RankTypes.GetName(int level): string - Returns the rank name for a level, or
	'Level <n>' when unknown.
]]--

local RankTypes = {
	Player = 0,
	VIP = 2,
	Mod = 3,
	Admin = 4,
	HeadAdmin = 5,
	Owner = 6,
}

RankTypes.Names = {}
local highest = 0

for name, level in pairs(RankTypes) do
	if type(level) == "number" then
		RankTypes.Names[level] = name

		if level > highest then
			highest = level
		end
	end
end

RankTypes.Highest = highest

function RankTypes.IsValid(level)
	level = tonumber(level)
	return level ~= nil and RankTypes.Names[level] ~= nil
end

function RankTypes.GetName(level)
	return RankTypes.Names[tonumber(level)] or ("Level " .. tostring(level))
end

return RankTypes
