--[[
	Shared/Core/Parser.luau
	Author: @orangecash

	This file tokenizes and parses chat command input, trimming whitespace and
	splitting multiple prefixed commands out of one chat message.

	Parser.Tokenize(string input): table - Splits input into tokens, honoring
	single and double quoted strings and backslash escapes.

	Parser.Parse(string? line): (string?, table) - Parses a command into
	the command name and a table of arguments.

	Parser.Trim(string? text): string - Trims leading and trailing whitespace
	from text.

	Parser.HasPrefix(string? text, string? prefix): bool - Returns whether text
	starts with prefix.

	Parser.StripPrefix(string? text, string? prefix): string - Trims text and
	removes one leading prefix if present.

	Parser.AddPrefix(string? text, string? prefix): string - Trims text and
	applies prefix when it is not already present.

	Parser.SplitCommands(
		string? input, string? prefix
	): table - Returns each prefixed command in a chat message as a separate
	trimmed command string, ignoring the prefix inside quoted arguments.

	Parser.ParseUserId(string? text): int? - Parses an explicit UserId that
	the user typed in command text using the percent syntax.
]]--

local Parser = {}

local function isSpace(char)
	return char == " " or char == "\t" or char == "\n" or char == "\r"
end

function Parser.Tokenize(input)
	local tokens = {}
	local index = 1
	local length = #input

	while index <= length do
		local char = string.sub(input, index, index)

		if isSpace(char) then
			index += 1
		elseif char == '"' or char == "'" then
			local quote = char
			local buffer = {}
			index += 1

			while index <= length do
				local current = string.sub(input, index, index)

				if current == "\\" and index < length then
					table.insert(buffer, string.sub(input, index + 1, index + 1))
					index += 2
				elseif current == quote then
					index += 1
					break
				else
					table.insert(buffer, current)
					index += 1
				end
			end

			table.insert(tokens, table.concat(buffer))
		else
			local start = index

			while index <= length and not isSpace(string.sub(input, index, index)) do
				index += 1
			end

			table.insert(tokens, string.sub(input, start, index - 1))
		end
	end

	return tokens
end

function Parser.Parse(line)
	local tokens = Parser.Tokenize(tostring(line or ""))
	local name = table.remove(tokens, 1)

	return name, tokens
end

function Parser.Trim(text)
	return (string.gsub(tostring(text or ""), "^%s+", ""):gsub("%s+$", ""))
end

function Parser.HasPrefix(text, prefix)
	if type(text) ~= "string" or type(prefix) ~= "string" or prefix == "" then
		return false
	end

	return string.sub(text, 1, #prefix) == prefix
end

function Parser.StripPrefix(text, prefix)
	text = Parser.Trim(text)

	if Parser.HasPrefix(text, prefix) then
		text = Parser.Trim(string.sub(text, #prefix + 1))
	end

	return text
end

function Parser.AddPrefix(text, prefix)
	text = Parser.Trim(text)

	if type(prefix) == "string" and prefix ~= "" and not Parser.HasPrefix(text, prefix) then
		return prefix .. text
	end

	return text
end

function Parser.SplitCommands(input, prefix)
	local commands = {}

	if type(input) ~= "string" or type(prefix) ~= "string" or prefix == "" then
		return commands
	end

	local length = #input
	local prefixLength = #prefix

	if string.sub(input, 1, prefixLength) ~= prefix then
		return commands
	end

	local starts = { 1 }
	local quote = nil
	local index = 1 + prefixLength

	while index <= length do
		local char = string.sub(input, index, index)
		local previous = string.sub(input, index - 1, index - 1)

		if quote then
			if char == "\\" and index < length then
				index += 2
			elseif char == quote then
				quote = nil
				index += 1
			else
				index += 1
			end
		else
			local startsQuote = (char == '"' or char == "'") and isSpace(previous)

			if startsQuote then
				quote = char
				index += 1
			elseif isSpace(previous)
				and string.sub(input, index, index + prefixLength - 1) == prefix
			then
				table.insert(starts, index)
				index += prefixLength
			else
				index += 1
			end
		end
	end

	for startIndex, start in ipairs(starts) do
		local finish = (starts[startIndex + 1] or (length + 1)) - 1
		local command = Parser.Trim(string.sub(input, start, finish))

		if command ~= "" then
			table.insert(commands, command)
		end
	end

	return commands
end

function Parser.ParseUserId(text)
	local match = string.match(tostring(text or ""), "^%%(%d+)$")
	return if match then tonumber(match) else nil
end

return Parser
