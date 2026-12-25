--[[
	Client/Core/Theme.luau
	Author: @orangecash

	This file stores the client's live theme colors, applies them to the VTGui
	context, and loads/saves the player's overrides through the Network module.

	Theme.Start(VTGui gui): void - Binds the GUI context and snapshots its
	default theme colors.

	Theme.Load(): (bool, table | string) - Loads the player's saved overrides and
	applies them.

	Theme.Save(): (bool, table | string) - Saves the current overrides.

	Theme.SetColor(string key, Color3 color): void - Sets one theme option and
	applies it live, deriving related theme colors by preserving their default
	color difference from the option's base color.

	Theme.Reset(): void - Restores every option to its default color, live.

	Theme.GetColor(string key): Color3 - Returns the current color for an
	option key.

	Theme.IsDirty(): bool - Whether there are unsaved changes.

	Theme.IsLoaded(): bool - Whether a load has completed successfully.

	Theme.IsLoading(): bool - Whether a load is currently in progress.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local ThemeMap = require(Shared:WaitForChild("Core"):WaitForChild("ThemeMap"))
local Network = require(script.Parent:WaitForChild("Network"))

local Theme = {}

local guiContext = nil
local defaults = {}
local overrides = {}
local loaded = false
local loading = false
local dirty = false

local MIN_DERIVE_SCALE = 0.25

local function limitDelta(scale, value, delta)
	if delta > 0 then
		return math.min(scale, (1 - value) / delta)
	elseif delta < 0 then
		return math.min(scale, value / -delta)
	end

	return scale
end

local function deriveColor(color, baseDefault, targetDefault)
	local dr = targetDefault.R - baseDefault.R
	local dg = targetDefault.G - baseDefault.G
	local db = targetDefault.B - baseDefault.B

	if dr == 0 and dg == 0 and db == 0 then
		return Color3.new(color.R, color.G, color.B)
	end

	local scale = 1

	if baseDefault.R > 0 then scale = math.min(scale, color.R / baseDefault.R) end
	if baseDefault.G > 0 then scale = math.min(scale, color.G / baseDefault.G) end
	if baseDefault.B > 0 then scale = math.min(scale, color.B / baseDefault.B) end

	scale = limitDelta(scale, color.R, dr)
	scale = limitDelta(scale, color.G, dg)
	scale = limitDelta(scale, color.B, db)
	scale = math.max(MIN_DERIVE_SCALE, scale)

	return Color3.new(
		math.clamp(color.R + dr * scale, 0, 1),
		math.clamp(color.G + dg * scale, 0, 1),
		math.clamp(color.B + db * scale, 0, 1)
	)
end

local function applyOption(option)
	local baseTarget = option.Targets[1]
	local baseDefault = defaults[baseTarget]
	local color = overrides[option.Key] or baseDefault

	guiContext.Theme[baseTarget] = color

	for index = 2, #option.Targets do
		local target = option.Targets[index]
		guiContext.Theme[target] = deriveColor(color, baseDefault, defaults[target])
	end
end

local function applyAll()
	for _, group in ipairs(ThemeMap.Groups) do
		for _, option in ipairs(group.Options) do
			applyOption(option)
		end
	end
end

local function parseColors(value)
	local out = {}

	for key, hex in pairs(ThemeMap.Clean(value)) do
		local color = ThemeMap.FromHex(hex)

		if color then
			out[key] = color
		end
	end

	return out
end

function Theme.Start(context)
	if guiContext then return end
	guiContext = context

	for _, group in ipairs(ThemeMap.Groups) do
		for _, option in ipairs(group.Options) do
			for _, target in ipairs(option.Targets) do
				defaults[target] = guiContext.Theme[target]
			end
		end
	end
end

function Theme.GetColor(key)
	if not guiContext then
		return Color3.new(1, 1, 1)
	end

	local option = ThemeMap.Options[key]

	if not option then
		return guiContext.Theme.Text
	end

	return overrides[key] or defaults[option.Targets[1]] or guiContext.Theme[option.Targets[1]]
end

function Theme.SetColor(key, color)
	local option = ThemeMap.Options[key]

	if not option or not guiContext then return end
	if Theme.GetColor(key) == color then return end

	local default = defaults[option.Targets[1]]

	overrides[key] = if default and color == default then nil else color
	dirty = true

	applyOption(option)
end

function Theme.Reset()
	if not guiContext then return end
	if next(overrides) == nil and not dirty then return end

	table.clear(overrides)
	dirty = true
	
	applyAll()
end

function Theme.Load()
	if loading then
		return false, "already loading"
	end

	loading = true
	local ok, result = Network.Call(Protocol.Requests.ThemeGet)
	loading = false

	if not ok or type(result) ~= "table" then
		return false, tostring(result or "failed to load theme")
	end

	overrides = parseColors(result)
	loaded = true
	dirty = false

	applyAll()
	return true, table.clone(overrides)
end

function Theme.Save()
	local colors = {}

	for key, color in pairs(overrides) do
		colors[key] = ThemeMap.ToHex(color)
	end

	local ok, result = Network.Call(Protocol.Requests.ThemeSave, {
		colors = colors,
	})

	if not ok then
		return false, tostring(result or "failed to save theme")
	end

	overrides = if type(result) == "table" then parseColors(result) else table.clone(overrides)
	loaded = true
	dirty = false
	applyAll()

	return true, table.clone(overrides)
end

function Theme.IsDirty()
	return dirty
end

function Theme.IsLoaded()
	return loaded
end

function Theme.IsLoading()
	return loading
end

return Theme
