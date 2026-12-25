--[[
	Shared/Core/Command.luau
	Author: @orangecash

	This file validates and normalizes command definitions into the command
	table used by the registry, including generated Usage text and parameter
	metadata.

	Command.Define(table spec): table - Validates a command spec and returns the
	command with Name, Aliases, Category, Description, Params, Level, Run and Usage 
	fields.
]]--

local CategoryTypes = require(script.Parent.Parent:WaitForChild("Types"):WaitForChild("CategoryTypes"))

local Command = {}

local VALID_TYPES = {
	player = true,
	players = true,
	string = true,
	number = true,
	boolean = true,
	color = true,
	material = true,
	rest = true,
}

local function buildUsage(spec)
	local parts = { spec.Name }

	for _, param in ipairs(spec.Params) do
		local label = param.Name

		if param.Type == "rest" then
			label ..= "..."
		end

		if param.Optional then
			table.insert(parts, "[" .. label .. "]")
		else
			table.insert(parts, "<" .. label .. ">")
		end
	end

	return table.concat(parts, " ")
end

function Command.Define(spec)
	assert(type(spec) == "table", "command must be a table")
	assert(type(spec.Name) == "string" and spec.Name ~= "", "command needs a Name")
	assert(type(spec.Run) == "function", "command '" .. tostring(spec.Name) .. "' needs Run")

	local params = {}

	for index, param in ipairs(spec.Params or {}) do
		assert(type(param) == "table", "parameter " .. index .. " must be a table")
		assert(type(param.Name) == "string" and param.Name ~= "", "parameter " .. index .. " needs a Name")
		assert(VALID_TYPES[param.Type], "parameter '" .. tostring(param.Name) .. "' has unknown type " .. tostring(param.Type))

		table.insert(params, {
			Name = param.Name,
			Type = param.Type,
			Optional = param.Optional == true,
			ImplicitAll = param.ImplicitAll == true,
		})
	end

	local aliases = {}

	for _, alias in ipairs(spec.Aliases or {}) do
		table.insert(aliases, tostring(alias))
	end

	local category = spec.Category or CategoryTypes.General

	assert(
		CategoryTypes.IsValid(category),
		"command '" .. tostring(spec.Name) .. "' has an unknown Category: " .. tostring(category)
	)

	local command = {
		Name = spec.Name,
		Aliases = aliases,
		Category = category,
		Description = tostring(spec.Description or ""),
		Params = params,
		Level = tonumber(spec.Level) or 0,
		Run = spec.Run,
	}

	command.Usage = buildUsage(command)
	return command
end

return Command
