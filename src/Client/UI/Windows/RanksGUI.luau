--[[
	Client/UI/Windows/RanksGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with displaying admin ranks
	from VRTX Admin.

	RanksGUI::Show(): void - Shows the UI.

	RanksGUI::Hide(): void - Hides the UI.

	RanksGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local CommandTypes = require(Shared:WaitForChild("Types"):WaitForChild("CommandTypes"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))

local Client = script.Parent.Parent.Parent
local Core = Client:WaitForChild("Core")
local Commands = require(Core:WaitForChild("Commands"))
local ListLoader = require(script.Parent.Parent:WaitForChild("ListLoader"))
local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))

local RanksGUI = {}

local WINDOW_SIZE = Vector2.new(480, 380)

local visible = false
local needsCenter = true
local needsFocus = true
local query = ""
local loader = ListLoader.New(Protocol.Requests.RanksList, "failed to load players")

local function displayName(entry)
	local name = tostring(entry.Name or "?")

	if entry.Temporary then
		return "[TEMP] " .. name
	end

	return name
end

local function filterPlayers(needle, list)
	if needle == "" then return list end

	local lower = needle:lower()
	local out = {}

	for _, entry in ipairs(list) do
		local name = displayName(entry)
		local rank = tostring(entry.Rank or "")

		if string.find(name:lower(), lower, 1, true) or string.find(rank:lower(), lower, 1, true) then
			table.insert(out, entry)
		end
	end

	return out
end

local function executeCommand(name, args, targetId)
	task.spawn(function()
		Commands.Execute(name, args, nil, targetId)
		loader.refreshRequested = true
	end)
end

local function groupByRank(list)
	local groups, order = {}, {}

	for _, entry in ipairs(list) do
		local level = tonumber(entry.Level) or 0
		local group = groups[level]

		if not group then
			group = {
				level = level,
				rank = tostring(entry.Rank or ("Level " .. tostring(level))),
				entries = {},
			}

			groups[level] = group
			table.insert(order, level)
		end

		table.insert(group.entries, entry)
	end

	table.sort(order, function(a, b)
		return a > b
	end)

	return groups, order
end

function RanksGUI:Show()
	visible = true
	needsCenter = true
	needsFocus = true
	query = ""

	loader:Reset()
	loader:Load()
end

function RanksGUI:Hide()
	visible = false
end

function RanksGUI:Draw(ui, interface)
	if not visible then return end

	if loader.refreshRequested then
		loader.refreshRequested = false
		loader:Load()
	end

	needsCenter, needsFocus = WindowUtils.PrepareWindow(ui, needsCenter, needsFocus)

	local open, closed = ui:Begin("VRTX Admin Ranks###ranks", {
		Size = WINDOW_SIZE,
		Closable = true,
	})

	WindowUtils.AttachTitleRefresh(ui, function()
		loader.refreshRequested = true
	end)

	if closed then visible = false end

	if open then
		query = WindowUtils.DrawSearchSortRow(ui, "ranksearch", query, nil, nil, "Search players")
		ui:Spacing()

		WindowUtils.BeginListChild(ui, "##ranklist", WINDOW_SIZE.Y)

		local list = loader.data or {}
		local shown = filterPlayers(query, list)

		if loader.loading and not loader.loaded then
			ui:TextDisabled("Loading players...")
		elseif loader.errorMessage then
			ui:TextDisabled("Could not load players: " .. loader.errorMessage)
		elseif #list == 0 then
			ui:TextDisabled("No ranked players found.")
		elseif #shown == 0 then
			ui:TextDisabled("No matching players.")
		else
			local groups, order = groupByRank(shown)

			for _, level in ipairs(order) do
				local group = groups[level]
				local header = string.format("%s (%d)##rankgroup_%d", group.rank, #group.entries, level)

				if ui:CollapsingHeader(header, true) then
					local entryIndent = 1 + ui.Theme.SpacingX / ui.Theme.Indent
					ui:Indent(entryIndent)

					for _, entry in ipairs(group.entries) do
						local name = displayName(entry)
						local userId = tonumber(entry.UserId)
						local targetName = tostring(entry.Name or "?")

						ui:PushID(string.format("rank:%s:%s", tostring(entry.UserId or name), tostring(level)))

						WindowUtils.DrawSelectableEntry(ui, name, {
							actionLabel = if userId then "Remove Rank" else nil,
							onAction = function()
								executeCommand(CommandTypes.Unrank, { targetName }, userId)
							end,
							idText = if userId then string.format("(%d)", userId) else nil,
						})

						ui:PopID()
					end

					ui:Unindent(entryIndent)
				end
			end
		end

		ui:EndChild()
	end

	ui:End()
end

return RanksGUI
