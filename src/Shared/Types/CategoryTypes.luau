--[[
	Shared/Types/CategoryTypes.luau
	Author: @orangecash

	This file defines the command category enum and the sorted CategoryTypes.All list
	used by command validation and the Commands GUI.

	CategoryTypes.IsValid(string value): bool - Returns whether value is a member of
	the category enum.
]]--

local CategoryTypes = {
	General = "General",
	Players = "Players",
	Moderation = "Moderation",
	Character = "Character",
	Appearance = "Appearance",
	Fun = "Fun",
	Teleportation = "Teleportation",
	World = "World",
	Information = "Information",
	Messages = "Messages",
	Tools = "Tools",
}

CategoryTypes.All = {}

for _, value in pairs(CategoryTypes) do
	if type(value) == "string" then
		table.insert(CategoryTypes.All, value)
	end
end

table.sort(CategoryTypes.All)

function CategoryTypes.IsValid(value)
	return table.find(CategoryTypes.All, value) ~= nil
end

return CategoryTypes
