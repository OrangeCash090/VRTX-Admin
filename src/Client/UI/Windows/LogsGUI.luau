--[[
	Client/UI/Windows/LogsGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with many different types of logs
	from VRTX Admin.

	LogsGUI::Show(): void - Shows the UI.

	LogsGUI::Hide(): void - Hides the UI.

	LogsGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local CommandTypes = require(Shared:WaitForChild("Types"):WaitForChild("CommandTypes"))
local LogTypes = require(Shared:WaitForChild("Types"):WaitForChild("LogTypes"))
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))

local Client = script.Parent.Parent.Parent
local Core = Client:WaitForChild("Core")
local Commands = require(Core:WaitForChild("Commands"))
local ListLoader = require(script.Parent.Parent:WaitForChild("ListLoader"))
local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))

local LogsGUI = {}

local WINDOW_SIZE = Vector2.new(560, 380)
local SORT_MODES = { "None", "Player" }

local sessions = {}
local sessionOrder = {}

local function normalizeType(value, default)
	if type(value) ~= "string" or value == "" then
		return default or LogTypes.Command
	end

	return value:lower()
end

local function titleCase(kind)
	if kind == "" then
		return "Log"
	end

	return string.upper(string.sub(kind, 1, 1)) .. string.sub(kind, 2)
end

local function windowTitle(session)
	if session.title then
		return session.title
	end

	return "VRTX Admin " .. titleCase(session.logType) .. " Logs"
end

local function loadLogs(session)
	local payload = { kind = session.logType }
	if session.targetId ~= nil then payload.target = session.targetId end

	session.loader:Load(payload)
end

local function matchesAnyField(fields, lower)
	for _, field in ipairs(fields) do
		if string.find(tostring(field):lower(), lower, 1, true) then
			return true
		end
	end

	return false
end

local function banMatches(entry, lower)
	return matchesAnyField({
		entry.scope or "",
		entry.name or "",
		entry.userId or "",
		entry.actor or "",
		entry.reason or "",
	}, lower)
end

local function formatWarningTime(time)
	return os.date("%m/%d/%Y %H:%M:%S", tonumber(time) or 0)
end

local function warningLabel(entry)
	return string.format(
		"[%s] [Warning #%d] %s",
		formatWarningTime(entry.time),
		tonumber(entry.number) or 0,
		tostring(entry.reason or "")
	)
end

local function warningMatches(entry, lower)
	return matchesAnyField({
		warningLabel(entry),
		entry.actor or "",
		entry.reason or "",
	}, lower)
end

local function filterLogs(session, needle)
	local logs = session.loader.data or {}

	if needle == "" then return logs end

	local lower = needle:lower()
	local out = {}

	if session.logType == LogTypes.Bans then
		for _, entry in ipairs(logs) do
			if type(entry) == "table" and banMatches(entry, lower) then
				table.insert(out, entry)
			end
		end

		return out
	end

	if session.logType == LogTypes.Warns then
		for _, entry in ipairs(logs) do
			if type(entry) == "table" and warningMatches(entry, lower) then
				table.insert(out, entry)
			end
		end

		return out
	end

	for _, line in ipairs(logs) do
		if string.find(line:lower(), lower, 1, true) then
			table.insert(out, line)
		end
	end

	return out
end

local function executeCommand(name, args, session, targetId)
	task.spawn(function()
		Commands.Execute(name, args, nil, targetId)

		if session then
			session.loader.refreshRequested = true
		end
	end)
end

local function drawBanEntry(ui, session, entry)
	entry = if type(entry) == "table" then entry else {}

	local scope = if entry.scope == "Global" then "Global" else "Server"
	local name = tostring(entry.name or "?")
	local userId = tonumber(entry.userId)
	local label = string.format("[%s] %s", scope, name)

	local actor = WindowUtils.FormatAuthor(entry.actor or "console")
	local reason = tostring(entry.reason or "No reason provided")
	local tooltip = string.format("Issued by %s | Reason: %s", actor, reason)

	ui:PushID(string.format("%s:%s:%s", scope, tostring(entry.userId or "?"), tostring(entry.time or 0)))

	WindowUtils.DrawSelectableEntry(ui, label, {
		tooltip = tooltip,
		actionLabel = if userId then "Remove Ban" else nil,
		onAction = function()
			executeCommand(CommandTypes.Unban, { name }, session, userId)
		end,
		idText = if userId then string.format("(%d)", userId) else nil,
	})

	ui:PopID()
end

local function drawWarningEntry(ui, session, entry)
	entry = if type(entry) == "table" then entry else {}

	local label = warningLabel(entry)
	local actor = WindowUtils.FormatAuthor(entry.actor or "console")
	local reason = tostring(entry.reason or "")

	local tooltip = string.format("Issued by %s | %s", actor, reason)
	local userId = tonumber(entry.userId)
	local targetName = tostring(entry.targetName or "?")

	ui:PushID(string.format("warn:%s:%s", tostring(entry.number or 0), tostring(entry.time or 0)))

	WindowUtils.DrawSelectableEntry(ui, label, {
		tooltip = tooltip,
		actionLabel = if userId then "Remove Warn" else nil,
		onAction = function()
			executeCommand(CommandTypes.Unwarn, { targetName, reason }, session, userId)
		end,
	})
	
	ui:PopID()
end

local function playerNameFromLine(line)
	return string.match(line, "^%[[^%]]+%] ([^:]+):") or ""
end

local function groupByPlayer(lines)
	local groups, order = {}, {}

	for _, line in ipairs(lines) do
		local player = playerNameFromLine(line)
		if player == "" then player = "Unknown" end

		local entries = groups[player]

		if not entries then
			entries = {}
			groups[player] = entries
			table.insert(order, player)
		end

		table.insert(entries, line)
	end

	table.sort(order, function(a, b)
		return a:lower() < b:lower()
	end)

	return groups, order
end

local function drawSession(ui, session)
	if session.loader.refreshRequested then
		session.loader.refreshRequested = false
		loadLogs(session)
	end

	session.needsCenter, session.needsFocus = WindowUtils.PrepareWindow(
		ui,
		session.needsCenter,
		session.needsFocus
	)

	local open, closed = ui:Begin(windowTitle(session) .. "###logs_" .. session.key, {
		Size = WINDOW_SIZE,
		Closable = true,
	})

	WindowUtils.AttachTitleRefresh(ui, function()
		session.loader.refreshRequested = true
	end)

	if closed then
		session.visible = false
	end

	if open then
		local sortModes = if session.sortable then SORT_MODES else nil

		session.query, session.sortIndex = WindowUtils.DrawSearchSortRow(
			ui,
			"logsearch",
			session.query,
			session.sortIndex,
			sortModes,
			"Search logs",
			"logsort"
		)

		ui:Spacing()

		WindowUtils.BeginListChild(ui, "##loglist", WINDOW_SIZE.Y)

		local shown = filterLogs(session, session.query)
		local logs = session.loader.data or {}

		local isBans = session.logType == LogTypes.Bans
		local isWarns = session.logType == LogTypes.Warns

		local noun = if isBans then "bans" elseif isWarns then "warnings" else "logs"
		local emptyText = if isBans then "No active bans." elseif isWarns then "No warnings." else "No logs."
		local noMatchText = if isBans then "No matching bans." elseif isWarns then "No matching warnings." else "No matching logs."

		if session.loader.loading and not session.loader.loaded then
			ui:TextDisabled("Loading " .. noun .. "...")
		elseif session.loader.errorMessage then
			ui:TextDisabled("Could not load " .. noun .. ": " .. session.loader.errorMessage)
		elseif #logs == 0 then
			ui:TextDisabled(emptyText)
		elseif #shown == 0 then
			ui:TextDisabled(noMatchText)
		elseif isBans then
			for _, entry in ipairs(shown) do
				drawBanEntry(ui, session, entry)
			end
		elseif isWarns then
			for _, entry in ipairs(shown) do
				drawWarningEntry(ui, session, entry)
			end
		elseif session.sortable and session.sortIndex == 2 then
			local groups, order = groupByPlayer(shown)

			for _, player in ipairs(order) do
				local entries = groups[player]
				local header = string.format("%s (%d)##logplayer_%s", player, #entries, player)

				if ui:CollapsingHeader(header, true) then
					ui:Indent(1 + ui.Theme.FramePadding / ui.Theme.Indent)

					for _, line in ipairs(entries) do
						ui:TextWrapped(line)
					end

					ui:Unindent(1 + ui.Theme.FramePadding / ui.Theme.Indent)
				end
			end
		else
			for _, line in ipairs(shown) do
				ui:TextWrapped(line)
			end
		end

		ui:EndChild()
	end

	ui:End()
end

local function getSession(key, kind)
	local session = sessions[key]
	if session then return session end

	session = {
		key = key,
		logType = kind,
		targetId = nil,
		title = nil,
		sortIndex = 1,
		sortable = true,
		visible = false,
		needsCenter = true,
		needsFocus = false,
		query = "",
		loader = ListLoader.New(Protocol.Requests.LogsGet, "failed to load logs"),
	}

	sessions[key] = session
	table.insert(sessionOrder, session)

	return session
end

function LogsGUI:Show(payload)
	payload = if type(payload) == "table" then payload else {}

	local kind = normalizeType(payload.logType, LogTypes.Command)
	local key = if type(payload.logKey) == "string" and payload.logKey ~= "" then payload.logKey else kind
	local session = getSession(key, kind)
	local anotherVisible = false

	for _, other in ipairs(sessionOrder) do
		if other ~= session and other.visible then
			anotherVisible = true
			break
		end
	end

	session.logType = kind
	session.targetId = payload.targetId

	session.title = if type(payload.title) == "string" and payload.title ~= "" then payload.title else nil
	session.sortable = payload.sortable ~= false
	session.visible = true

	session.needsCenter = not anotherVisible
	session.needsFocus = true
	
	session.query = ""
	session.loader:Reset()

	loadLogs(session)
end

function LogsGUI:Hide(payload)
	if type(payload) == "table" and (payload.logKey ~= nil or payload.logType ~= nil) then
		local key = if type(payload.logKey) == "string" and payload.logKey ~= "" then payload.logKey else normalizeType(payload.logType, LogTypes.Command)
		local session = sessions[key]

		if session then
			session.visible = false
		end

		return
	end

	for _, session in ipairs(sessionOrder) do
		session.visible = false
	end
end

function LogsGUI:Draw(ui, interface)
	for _, session in ipairs(sessionOrder) do
		if session.visible then
			drawSession(ui, session)
		end
	end
end

return LogsGUI
