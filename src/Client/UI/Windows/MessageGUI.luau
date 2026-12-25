--[[
	Client/UI/Windows/MessageGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with displaying server messages
	from VRTX Admin.

	MessageGUI::Show(): void - Shows the UI.

	MessageGUI::Hide(): void - Hides the UI.

	MessageGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))
local MessageGUI = {}

local MESSAGE_WIDTH = 640
local MESSAGE_TEXT_SIZE = 18

local OFFSCREEN_PAD = 4
local ENTER_TIME = 0.1
local LETTER_SPEED = 40

local messages = {}
local allocateSlot, releaseSlot = WindowUtils.CreateSlotPool()

local function measureEntry(ui, entry)
	local columnWidth = WindowUtils.ColumnWidth(ui, MESSAGE_WIDTH, entry.anonymous, 160)
	local bodyHeight = WindowUtils.MeasureMessage(
		ui,
		WindowUtils.SenderText(entry),
		entry.message,
		MESSAGE_TEXT_SIZE,
		columnWidth
	)

	entry.bodyHeight = bodyHeight
	return WindowUtils.BannerHeight(ui, bodyHeight)
end

local function visibleText(entry, now)
	if not entry.typeStart then return "" end

	local count = math.floor((now - entry.typeStart) * LETTER_SPEED)
	if count <= 0 then return "" end

	if count >= entry.length then
		return entry.message
	end

	local byteEnd = utf8.offset(entry.message, count + 1)

	if byteEnd then
		return string.sub(entry.message, 1, byteEnd - 1)
	end

	return string.sub(entry.message, 1, count)
end

local function startExit(entry, now)
	entry.phase = "exit"
	WindowUtils.StartTween(entry, "y", "yTween", -(entry.height + OFFSCREEN_PAD), ENTER_TIME, now)
end

function MessageGUI:Show(payload)
	WindowUtils.PushBanner(messages, payload, 5, allocateSlot, function(entry)
		entry.length = #entry.message
	end)
end

function MessageGUI:Hide()
	WindowUtils.HideBanners(messages, releaseSlot)
end

function MessageGUI:Draw(ui, interface)
	if #messages == 0 then return end

	local now = os.clock()
	local screen = WindowUtils.ScreenSize(ui)

	for _, entry in ipairs(messages) do
		if entry.height == nil then
			entry.height = measureEntry(ui, entry)
		end
	end

	WindowUtils.AdvanceBannerTweens(messages, { "y" }, "y", now, function(entry, at)
		entry.typeStart = at + 0.5
		entry.typeEnd = entry.typeStart + entry.length / LETTER_SPEED
		entry.expiresAt = entry.typeEnd + entry.duration
	end)

	if WindowUtils.RemoveFinishedBanners(messages, releaseSlot) and #messages == 0 then
		return
	end

	local targets = {}
	local cursorY = 8

	for _, entry in ipairs(messages) do
		targets[entry] = cursorY
		cursorY += entry.height + 8
	end

	for _, entry in ipairs(messages) do
		local targetY = targets[entry]

		if entry.y == nil then
			entry.y = -(entry.height + OFFSCREEN_PAD)
			entry.phase = "enter"
			WindowUtils.StartTween(entry, "y", "yTween", targetY, ENTER_TIME, now)
		elseif entry.phase ~= "exit" then
			WindowUtils.DriveBannerTween(entry, "y", targetY, ENTER_TIME, now)
		end

		if entry.phase == "visible" and entry.expiresAt and now >= entry.expiresAt then
			startExit(entry, now)
		end
	end

	local x = math.max(0, math.floor((screen.X - MESSAGE_WIDTH) / 2))

	for _, entry in ipairs(messages) do
		local columnWidth = WindowUtils.ColumnWidth(ui, MESSAGE_WIDTH, entry.anonymous, 160)
		local shown = visibleText(entry, now)

		ui:SetNextWindowPos(Vector2.new(x, math.floor(entry.y)))
		ui:SetNextWindowSize(Vector2.new(MESSAGE_WIDTH, entry.height))

		if entry.needsFocus then
			ui:SetNextWindowFocus()
			entry.needsFocus = false
		end

		ui:PushStyleColor(ui.Col.TitleBg, ui.Theme.TitleBarActive)

		local open, closed = ui:Begin(
			"VRTX Admin Message" .. "###messagewindow_" .. tostring(entry.slot),
			WindowUtils.MessageWindowOptions(MESSAGE_WIDTH, entry.height)
		)

		ui:PopStyleColor()

		if closed and entry.phase ~= "exit" then
			startExit(entry, now)
		end

		if open then
			WindowUtils.DrawBannerBody(ui, {
				childId = "##messagebody",
				width = MESSAGE_WIDTH,
				bodyHeight = entry.bodyHeight,
				sender = WindowUtils.SenderText(entry),
				message = shown,
				author = entry.author,
				authorId = entry.authorId,
				anonymous = entry.anonymous,
				textSize = MESSAGE_TEXT_SIZE,
				columnWidth = columnWidth,
				fraction = WindowUtils.ProgressFraction(entry.expiresAt, entry.duration, now),
			})
		end

		ui:End()
	end
end

return MessageGUI
