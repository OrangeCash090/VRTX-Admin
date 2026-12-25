--[[
	Shared/Core/ThemeMap.luau

	This file defines the editable theme options shown by the theme editor and
	the helpers used to validate and convert theme colors.

	ThemeMap.IsKey(string key): bool - Returns whether key is an editable
	theme option.

	ThemeMap.Normalize(table colors): (table?, string?) - Strictly validates a
	map of option keys to hex colors and returns a normalized copy.

	ThemeMap.Clean(table? colors): table - Leniently returns only the valid
	option entries from a stored color map.

	ThemeMap.FromHex(string value): Color3? - Parses "#RRGGBB".

	ThemeMap.ToHex(Color3 color): string - Formats a color as "#RRGGBB".

	ThemeMap.Equal(table a, table b): bool - Returns whether two color maps
	contain the same keys and values.
]]--

local ThemeMap = {}

ThemeMap.Groups = {
	{
		Name = "Window",
		Options = {
			{
				Key = "Window",
				Label = "Background",
				Targets = { "Window", "Child", "Popup", "TitleBar" },
			},
			{ Key = "Border", Label = "Border", Targets = { "Border" } },
		},
	},
	{
		Name = "Controls",
		Options = {
			{
				Key = "Frame",
				Label = "Frame",
				Targets = { "Frame", "FrameHovered", "FrameActive", "PlotHistogram" },
			},
			{
				Key = "Button",
				Label = "Button",
				Targets = { "Button", "ButtonHovered", "ButtonActive", "ResizeGrip" },
			},
			{
				Key = "Header",
				Label = "Header",
				Targets = { "Header", "HeaderHovered", "HeaderActive", "TitleBarActive" },
			},
		},
	},
	{
		Name = "Text & Accents",
		Options = {
			{ Key = "Text", Label = "Text", Targets = { "Text" } },
			{ Key = "TextDisabled", Label = "Disabled Text", Targets = { "TextDisabled" } },
			{ Key = "ScrollbarGrab", Label = "Scrollbar", Targets = { "ScrollbarGrab" } },
		},
	},
}

ThemeMap.Options = {}
ThemeMap.Keys = {}

for _, group in ipairs(ThemeMap.Groups) do
	for _, option in ipairs(group.Options) do
		ThemeMap.Options[option.Key] = option
		ThemeMap.Keys[option.Key] = true
	end
end

function ThemeMap.IsKey(key)
	return type(key) == "string" and ThemeMap.Keys[key] == true
end

function ThemeMap.FromHex(value)
	if type(value) ~= "string" then
		return nil
	end

	local r, g, b = string.match(value, "^#(%x%x)(%x%x)(%x%x)$")
	if not r then return nil end

	return Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

function ThemeMap.ToHex(color)
	return string.format("#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5))
end

function ThemeMap.Normalize(colors)
	if type(colors) ~= "table" then
		return nil, "invalid theme"
	end

	local out = {}

	for key, value in pairs(colors) do
		if not ThemeMap.IsKey(key) then
			return nil, "unknown theme option: " .. tostring(key)
		end

		local color = ThemeMap.FromHex(value)
		if not color then
			return nil, "invalid color for " .. key
		end

		out[key] = ThemeMap.ToHex(color)
	end

	return out
end

function ThemeMap.Equal(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end

	for key, value in pairs(a) do
		if b[key] ~= value then
			return false
		end
	end

	for key in pairs(b) do
		if a[key] == nil then
			return false
		end
	end

	return true
end

function ThemeMap.Clean(colors)
	local out = {}

	if type(colors) ~= "table" then
		return out
	end

	for key, value in pairs(colors) do
		if ThemeMap.IsKey(key) then
			local color = ThemeMap.FromHex(value)

			if color then
				out[key] = ThemeMap.ToHex(color)
			end
		end
	end

	return out
end

return ThemeMap
