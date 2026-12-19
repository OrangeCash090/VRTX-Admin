--[[
	Server/Dispatch/Params.luau
	Author: @orangecash

	This file converts raw parsed command tokens into typed parameters.
	It resolves players, colors, materials and numbers, applies "me"
	and "all" behavior, and reports resolution errors.

	Params.Convert(
		table spec, table raw, Player? executor, function? notify
	): (table?, string?) - Returns a table of converted parameter values keyed
	by parameter name, or nil plus an error message.
]]--

local Players = game:GetService("Players")
local Permissions = require(script.Parent.Parent:WaitForChild("Access"):WaitForChild("Permissions"))
local PlayerActions = require(script.Parent.Parent:WaitForChild("Actions"):WaitForChild("Players"))
local Messages = require(script.Parent.Parent:WaitForChild("Actions"):WaitForChild("Messages"))

local Params = {}

local NAMED_COLORS = {
	red = { 255, 0, 0 },
	green = { 0, 170, 0 },
	blue = { 0, 0, 255 },
	white = { 255, 255, 255 },
	black = { 0, 0, 0 },
	gray = { 128, 128, 128 },
	grey = { 128, 128, 128 },
	yellow = { 255, 255, 0 },
	orange = { 255, 165, 0 },
	purple = { 128, 0, 128 },
	pink = { 255, 105, 180 },
	brown = { 139, 69, 19 },
	cyan = { 0, 255, 255 },
	magenta = { 255, 0, 255 },
	lime = { 0, 255, 0 },
}

local LOOKAHEAD_TYPES = {
	boolean = true,
	color = true,
	material = true,
	number = true,
}

local function splitList(text, separator)
	local out = {}

	for part in string.gmatch(text .. separator, "(.-)" .. separator) do
		table.insert(out, part)
	end

	return out
end

local function allPlayers()
	return Players:GetPlayers()
end

local function massTargetError(executor)
	if Permissions.CanUseMassTarget(executor) then
		return nil
	end

	return "your rank cannot use 'all' or 'others'"
end

local function resolveOne(text, executor, notify)
	local query = tostring(text)
	local lower = query:lower()

	if lower == "me" and executor then
		return executor
	end

	local players = allPlayers()
	local idText = string.match(query, "^%%(%d+)$")

	if idText then
		local userId = tonumber(idText)

		for _, player in ipairs(players) do
			if player.UserId == userId then
				return player
			end
		end

		return nil, "no player matches '" .. query .. "'", "none"
	end

	local matches = PlayerActions.FindOnlinePlayers(query)

	if #matches > 0 then
		local chosen = matches[1]
		Messages.WarnMultipleMatches(notify, query, matches, chosen)
		
		return chosen
	end

	return nil, "no player matches '" .. query .. "'", "none"
end

local function resolveMany(text, executor, notify)
	local query = tostring(text)
	local lower = query:lower()

	if lower == "all" then
		local denied = massTargetError(executor)

		if denied then
			return nil, denied, "forbidden"
		end

		return allPlayers()
	end

	if lower == "others" then
		local denied = massTargetError(executor)

		if denied then
			return nil, denied, "forbidden"
		end

		local out = {}

		for _, player in ipairs(allPlayers()) do
			if player ~= executor then
				table.insert(out, player)
			end
		end

		return out
	end

	local out = {}

	for _, part in ipairs(splitList(query, ",")) do
		local name = string.gsub(part, "%s+", "")

		if name ~= "" then
			local player, err, reason = resolveOne(name, executor, notify)

			if not player then
				return nil, err, reason
			end

			table.insert(out, player)
		end
	end

	if #out == 0 then
		return nil, "no targets", "none"
	end

	return out
end

local converters = {}

converters.player = function(text, executor, notify)
	return resolveOne(text, executor, notify)
end

converters.players = function(text, executor, notify)
	return resolveMany(text, executor, notify)
end

converters.number = function(text)
	local value = tonumber(text)

	if value == nil then
		return nil, "'" .. text .. "' is not a number"
	end

	return value
end

converters.boolean = function(text)
	local lower = tostring(text):lower()

	if lower == "true" or lower == "yes" or lower == "on" or lower == "1" then
		return true
	end

	if lower == "false" or lower == "no" or lower == "off" or lower == "0" then
		return false
	end

	return nil, "'" .. text .. "' is not a boolean"
end

converters.string = function(text)
	return text
end

converters.color = function(text)
	local value = tostring(text)
	local named = NAMED_COLORS[value:lower()]

	if named then
		return Color3.fromRGB(named[1], named[2], named[3])
	end

	local hex = string.match(value, "^#?(%x%x%x%x%x%x)$")

	if hex then
		return Color3.fromRGB(
			tonumber(string.sub(hex, 1, 2), 16),
			tonumber(string.sub(hex, 3, 4), 16),
			tonumber(string.sub(hex, 5, 6), 16)
		)
	end

	local r, g, b = string.match(value, "^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")

	if r then
		return Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
	end

	return nil, "'" .. value .. "' is not a color (use a name, #RRGGBB, or r,g,b)"
end

converters.material = function(text)
	local wanted = tostring(text):lower()

	for _, item in ipairs(Enum.Material:GetEnumItems()) do
		if item.Name:lower() == wanted then
			return item
		end
	end

	return nil, "'" .. tostring(text) .. "' is not a material"
end

function Params.Convert(spec, raw, executor, notify)
	local values = {}
	local index = 1

	for paramIndex, param in ipairs(spec.Params) do
		if param.Type == "rest" then
			values[param.Name] = table.concat(raw, " ", index)
			index = #raw + 1
		else
			local text = raw[index]

			if text == nil then
				if not param.Optional and (param.Type == "player" or param.Type == "players") then
					if param.ImplicitAll and param.Type == "players" then
						local denied = massTargetError(executor)

						if denied then
							return nil, denied
						end

						values[param.Name] = allPlayers()
					elseif not executor then
						-- missing required param means "me"
						return nil, "missing parameter <" .. param.Name .. ">"
					else
						values[param.Name] = if param.Type == "player" then executor else { executor }
					end
				elseif not param.Optional then
					return nil, "missing parameter <" .. param.Name .. ">"
				else
					values[param.Name] = nil
				end
			else
				local converter = converters[param.Type]
				local value, err, reason = converter(text, executor, notify)

				if value ~= nil then
					index += 1
					values[param.Name] = value
				elseif param.ImplicitAll and param.Type == "players" and reason == "none" then
					-- implied to be "all"
					local denied = massTargetError(executor)

					if denied then
						return nil, denied
					end

					values[param.Name] = allPlayers()
				elseif (param.Type == "player" or param.Type == "players") and not param.Optional then
					local nextParam = spec.Params[paramIndex + 1]
					local nextConverter = nextParam and LOOKAHEAD_TYPES[nextParam.Type] and converters[nextParam.Type]
					local nextValue = if nextConverter then nextConverter(text, executor, notify) else nil

					if nextValue ~= nil then
						values[param.Name] = if param.Type == "player" then executor else { executor }
					else
						return nil, err or ("invalid <" .. param.Name .. ">")
					end
				else
					return nil, err or ("invalid <" .. param.Name .. ">")
				end
			end
		end
	end

	return values
end

return Params
