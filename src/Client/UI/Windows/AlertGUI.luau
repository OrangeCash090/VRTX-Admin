--[[
	Client/UI/Windows/AlertGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with showing alerts on the screen
	of clients.

	AlertGUI::Show(): void - Shows the UI.

	AlertGUI::Hide(): void - Hides the UI.

	AlertGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))
local AlertGUI = {}

local MESSAGE_WIDTH = 640
local MESSAGE_TEXT_SIZE = 18

local active = false
local messageText = ""

local authorName = "Admin"
local authorRank = ""
local authorUserId = 0
local anonymous = false

local duration = 10
local expiresAt = 0

local needsFocus = false
local needsCenter = false

local layoutHeight = nil
local layoutBodyHeight = nil
local layoutColumnWidth = nil

local function senderText()
	return WindowUtils.SenderText({
		anonymous = anonymous,
		author = authorName,
		authorRank = authorRank,
	})
end

local function measureLayout(ui)
	local columnWidth = WindowUtils.ColumnWidth(ui, MESSAGE_WIDTH, anonymous, 160)
	local bodyHeight = WindowUtils.MeasureMessage(ui, senderText(), messageText, MESSAGE_TEXT_SIZE, columnWidth)

	layoutBodyHeight = bodyHeight
	layoutColumnWidth = columnWidth
	layoutHeight = WindowUtils.BannerHeight(ui, bodyHeight)
end

function AlertGUI:Show(payload)
	payload = if type(payload) == "table" then payload else {}

	messageText = tostring(payload.message or "")
	authorName = tostring(payload.author or "Admin")
	authorRank = tostring(payload.authorRank or "")
	authorUserId = tonumber(payload.authorId) or 0
	anonymous = payload.anonymous == true

	duration = WindowUtils.CleanDuration(payload.duration, 10, 1, 120)
	expiresAt = os.clock() + duration
	active = true

	needsFocus = true
	needsCenter = true

	layoutHeight = nil
	layoutBodyHeight = nil
	layoutColumnWidth = nil
end

function AlertGUI:Hide()
	active = false
end

function AlertGUI:Draw(ui, interface)
	if not active then return end

	local now = os.clock()

	if expiresAt - now <= 0 then
		active = false
		return
	end

	if not layoutHeight then
		measureLayout(ui)
	end

	local fraction = WindowUtils.ProgressFraction(expiresAt, duration, now)

	needsCenter, needsFocus = WindowUtils.PrepareWindow(
		ui,
		needsCenter,
		needsFocus,
		Vector2.new(MESSAGE_WIDTH, layoutHeight)
	)

	ui:PushStyleColor(ui.Col.TitleBg, ui.Theme.TitleBarActive)

	local open, closed = ui:Begin(
		"VRTX Admin Alert###alertwindow",
		WindowUtils.MessageWindowOptions(MESSAGE_WIDTH, layoutHeight)
	)

	ui:PopStyleColor()

	if closed then
		active = false
	end

	if open and active then
		WindowUtils.DrawBannerBody(ui, {
			childId = "##alertbody",
			width = MESSAGE_WIDTH,
			bodyHeight = layoutBodyHeight,
			sender = senderText(),
			message = messageText,
			author = authorName,
			authorId = authorUserId,
			anonymous = anonymous,
			textSize = MESSAGE_TEXT_SIZE,
			columnWidth = layoutColumnWidth,
			fraction = fraction,
		})
	end

	ui:End()
end

return AlertGUI
