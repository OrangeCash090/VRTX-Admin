--[[
	Client/UI/Windows/ThemeGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by VTGui, and it deals with
	editing, saving, and resetting the player's VRTX Admin theme colors.

	ThemeGUI::Show(): void - Shows the UI.

	ThemeGUI::Hide(): void - Hides the UI.

	ThemeGUI::Draw(VTGui ui, Interface interface) - Draws the UI.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local ThemeMap = require(Shared:WaitForChild("Core"):WaitForChild("ThemeMap"))

local Client = script.Parent.Parent.Parent
local Core = Client:WaitForChild("Core")
local Theme = require(Core:WaitForChild("Theme"))
local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))

local ThemeGUI = {}

local WINDOW_SIZE = Vector2.new(420, 440)

local visible = false
local needsCenter = true
local needsFocus = true
local saving = false

local function loadTheme()
	if Theme.IsLoaded() or Theme.IsLoading() then return end
	Theme.Load()
end

local function saveTheme()
	if saving then return end
	saving = true

	task.spawn(function()
		Theme.Save()
		saving = false
	end)
end

local function drawColorOptions(ui)
	for _, group in ipairs(ThemeMap.Groups) do
		if ui:CollapsingHeader(group.Name, true) then
			ui:Indent()

			for _, option in ipairs(group.Options) do
				local color = Theme.GetColor(option.Key)
				local newColor, changed = ui:ColorEdit3(option.Label .. "###theme_" .. option.Key, color)

				if changed then
					Theme.SetColor(option.Key, newColor)
				end
			end

			ui:Unindent()
		end
	end
end

function ThemeGUI:Show()
	visible = true
	needsCenter = true
	needsFocus = true
	saving = false

	loadTheme()
end

function ThemeGUI:Hide()
	visible = false
end

function ThemeGUI:Draw(ui, interface)
	if not visible then return end

	needsCenter, needsFocus = WindowUtils.PrepareWindow(ui, needsCenter, needsFocus)

	local open, closed = ui:Begin("VRTX Admin Theme###theme", {
		Size = WINDOW_SIZE,
		Closable = true,
	})

	if closed then
		visible = false
	end

	if open then
		local available = math.max(1, ui:GetContentRegionAvail().X)
		local gap = ui.Theme.SpacingX
		
		local buttonWidth = math.max(1, math.floor((available - gap) / 2))
		local buttonSize = Vector2.new(buttonWidth, ui.Theme.RowHeight)

		if ui:Button("Save Theme", buttonSize) and not (saving or Theme.IsLoading()) then
			saveTheme()
		end

		ui:SameLine()

		if ui:Button("Reset Defaults", buttonSize) and not (saving or Theme.IsLoading()) then
			Theme.Reset()
			saveTheme()
		end

		ui:Spacing()
		drawColorOptions(ui)
	end

	ui:End()
end

return ThemeGUI
