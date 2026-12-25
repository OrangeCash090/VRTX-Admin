--[[
	Client/UI/Windows/CommandsGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with showing all of the commands
	of VRTX Admin.

	CommandsGUI::Show(): void - Shows the UI.

	CommandsGUI::Hide(): void - Hides the UI.

	CommandsGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local ListLoader = require(script.Parent.Parent:WaitForChild("ListLoader"))
local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))

local CommandsGUI = {}

local SORT_MODES = { "Rank", "Category", "None" }

local visible = false
local needsCenter = true
local query = ""
local sortIndex = 1
local loader = ListLoader.New(Protocol.Requests.CommandsList, "failed to load commands")

local function matches(command, needle)
	if needle == "" then return true end

	local lower = needle:lower()
	local fields = {
		command.Name,
		command.Category,
		command.Description,
		command.Usage,
	}

	for _, alias in ipairs(command.Aliases or {}) do
		table.insert(fields, alias)
	end

	for _, field in ipairs(fields) do
		if type(field) == "string" and string.find(field:lower(), lower, 1, true) then
			return true
		end
	end

	return false
end

local function filterCommands(needle, list)
	local out = {}

	for _, command in ipairs(list) do
		if matches(command, needle) then
			table.insert(out, command)
		end
	end

	return out
end

local function byName(a, b)
	return a.Name < b.Name
end

local function categoryOrder(name)
	return table.find(CategoryTypes.All, name) or (#CategoryTypes.All + 1)
end

local function groupByCategory(list)
	local groups, order = {}, {}

	for _, command in ipairs(list) do
		local category = command.Category or CategoryTypes.General
		local entries = groups[category]

		if not entries then
			entries = {}
			groups[category] = entries
			table.insert(order, category)
		end

		table.insert(entries, command)
	end

	table.sort(order, function(a, b)
		local indexA, indexB = categoryOrder(a), categoryOrder(b)

		if indexA ~= indexB then
			return indexA < indexB
		end

		return a < b
	end)

	for _, category in ipairs(order) do
		table.sort(groups[category], byName)
	end

	return groups, order
end

local function groupByRank(list)
	local groups, levels = {}, {}

	for _, command in ipairs(list) do
		local level = command.Level or 0
		local entries = groups[level]

		if not entries then
			entries = {}
			groups[level] = entries
			table.insert(levels, level)
		end

		table.insert(entries, command)
	end

	table.sort(levels, function(a, b)
		return a < b
	end)

	for _, level in ipairs(levels) do
		table.sort(groups[level], byName)
	end

	return groups, levels
end

local function commandTooltip(command)
	local aliases = command.Aliases or {}
	local aliasText = if #aliases > 0 then table.concat(aliases, ", ") else "(none)"
	local description = if command.Description and command.Description ~= "" then command.Description else "(none)"

	return string.format(
		"Aliases: %s\nDescription: %s\nRank: %s",
		aliasText,
		description,
		RankTypes.GetName(command.Level or 0)
	)
end

local function drawCommandRow(ui, command, commandPrefix)
	local name = command.Name or command.Usage or "?"
	local usage = command.Usage or name

	local displayName = commandPrefix .. name
	local nameWidth = math.ceil(ui:CalcTextSize(displayName).X + 2 * ui.Theme.FramePadding)

	local paramsText = string.match(string.sub(usage, #name + 1), "^%s*(.*)$") or ""
	local lineWidth = ui:GetContentRegionAvail().X
	local tooltip = commandTooltip(command)

	ui:Selectable(displayName, false, { Width = nameWidth, HoverWidth = lineWidth })
	ui:SetItemTooltip(tooltip)

	if paramsText ~= "" then
		ui:SameLine()
		ui:AlignTextToFramePadding()
		ui:TextDisabled(paramsText)
	end
end

local function open()
	visible = true
	needsCenter = true
end

function CommandsGUI:Show()
	open()
	
	loader:Reset()
	loader:Load()
end

function CommandsGUI:Hide()
	visible = false
end

function CommandsGUI:Draw(ui, interface)
	if not visible then return end

	if loader.refreshRequested then
		loader.refreshRequested = false
		loader:Load()
	end

	local prefix = interface.state.prefix or ""

	needsCenter = WindowUtils.PrepareWindow(ui, needsCenter, false)

	local windowOpen, closed = ui:Begin("VRTX Admin Commands##commands", { Closable = true })

	WindowUtils.AttachTitleRefresh(ui, function()
		loader.refreshRequested = true
	end)

	if closed then
		visible = false
	end

	if windowOpen then
		query, sortIndex = WindowUtils.DrawSearchSortRow(
			ui,
			"command",
			query,
			sortIndex,
			SORT_MODES,
			"Search commands",
			"sort"
		)
		ui:Spacing()

		WindowUtils.BeginListChild(ui, "##commandlist", 360)

		local list = loader.data or {}
		local visibleCommands = filterCommands(string.match(query, "^%S*"), list)

		if #visibleCommands == 0 then
			if loader.loading and not loader.loaded then
				ui:TextDisabled("Loading commands...")
			elseif loader.errorMessage then
				ui:TextDisabled("Could not load commands: " .. loader.errorMessage)
			elseif not loader.loaded then
				ui:TextDisabled("No commands loaded.")
			elseif #list == 0 then
				ui:TextDisabled("No commands available.")
			else
				ui:TextDisabled("No matching commands.")
			end
		elseif sortIndex == 2 then
			local groups, order = groupByCategory(visibleCommands)

			for _, category in ipairs(order) do
				local entries = groups[category]
				local header = string.format("%s (%d)##category_%s", category, #entries, category)

				if ui:CollapsingHeader(header, true) then
					ui:Indent()

					for _, command in ipairs(entries) do
						drawCommandRow(ui, command, prefix)
					end

					ui:Unindent()
				end
			end
		elseif sortIndex == 3 then
			table.sort(visibleCommands, byName)

			for _, command in ipairs(visibleCommands) do
				drawCommandRow(ui, command, prefix)
			end
		else
			local groups, levels = groupByRank(visibleCommands)

			for _, level in ipairs(levels) do
				local entries = groups[level]
				local header = string.format("%s (%d)##rank_%d", RankTypes.GetName(level), #entries, level)

				if ui:CollapsingHeader(header, true) then
					ui:Indent()

					for _, command in ipairs(entries) do
						drawCommandRow(ui, command, prefix)
					end

					ui:Unindent()
				end
			end
		end

		ui:EndChild()
	end

	ui:End()
end

return CommandsGUI
