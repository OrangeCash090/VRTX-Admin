--[[
	Client/UI/Windows/NotifyGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with displaying notifications
	from VRTX Admin.

	NotifyGUI::Show(): void - Shows the UI.

	NotifyGUI::Hide(): void - Hides the UI.

	NotifyGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))
local NotifyGUI = {}

local NOTIFY_WIDTH = 360
local NOTIFY_TEXT_SIZE = 16
local ENTER_TIME = 0.1

local ERROR_STYLE = {
	Window = Color3.fromRGB(32, 15, 17),
	TitleBarActive = Color3.fromRGB(168, 44, 54),
	Border = Color3.fromRGB(214, 80, 90),
	Hover = Color3.fromRGB(196, 62, 72),
	Progress = Color3.fromRGB(235, 85, 85),
}

local WARNING_STYLE = {
	Window = Color3.fromRGB(32, 27, 14),
	TitleBarActive = Color3.fromRGB(190, 132, 34),
	Border = Color3.fromRGB(232, 170, 66),
	Hover = Color3.fromRGB(214, 152, 46),
	Progress = Color3.fromRGB(235, 175, 70),
}

local WHITE_STYLE = {
	Window = Color3.fromRGB(34, 34, 34),
	TitleBarActive = Color3.fromRGB(245, 245, 245),
	Border = Color3.fromRGB(255, 255, 255),
	Hover = Color3.fromRGB(220, 220, 220),
	Text = Color3.fromRGB(25, 25, 25),
	Progress = Color3.fromRGB(255, 255, 255),
}

local notifications = {}
local allocateSlot, releaseSlot = WindowUtils.CreateSlotPool()

local function windowStyleFor(severity)
	if severity == "error" then
		return ERROR_STYLE
	elseif severity == "warning" then
		return WARNING_STYLE
	elseif severity == "neutral" or severity == "white" then
		return WHITE_STYLE
	end

	return nil
end

local function pushWindowStyle(ui, style)
	if not style then
		ui:PushStyleColor(ui.Col.TitleBg, ui.Theme.TitleBarActive)
		return 1
	end

	ui:PushStyleColor(ui.Col.WindowBg, style.Window)
	ui:PushStyleColor(ui.Col.TitleBg, style.TitleBarActive)
	ui:PushStyleColor(ui.Col.TitleBgActive, style.TitleBarActive)
	ui:PushStyleColor(ui.Col.Border, style.Border)
	ui:PushStyleColor(ui.Col.HeaderHovered, style.Hover)

	return 5
end

local function applyTitleTextColor(ui, style)
	local context = ui._context
	local node = context and context.node

	if not node then return	end
	local color = if style and style.Text then style.Text else ui.Theme.Text

	if node.title then
		node.title.TextColor3 = color
	end

	if node.close then
		node.close.TextColor3 = color
	end
end

local function measureEntry(ui, entry)
	local padding = ui.Theme.Padding
	local reserved = if entry.anonymous then 0 else WindowUtils.AvatarSize.X + ui.Theme.SpacingX
	local sender = WindowUtils.SenderText(entry)

	ui:PushFont(ui.Theme.Font, NOTIFY_TEXT_SIZE)
	local senderWidth = ui:CalcTextSize(sender).X
	ui:PopFont()

	local width = math.max(
		NOTIFY_WIDTH,
		math.ceil(senderWidth) + 2 * padding + reserved + 4
	)
	entry.width = width

	local columnWidth = WindowUtils.ColumnWidth(ui, width, entry.anonymous, 80)
	local bodyHeight = WindowUtils.MeasureMessage(ui, sender, entry.message, NOTIFY_TEXT_SIZE, columnWidth)

	entry.bodyHeight = bodyHeight
	entry.height = WindowUtils.BannerHeight(ui, bodyHeight)
end

local function startExit(entry, offscreenX, now)
	entry.phase = "exit"
	WindowUtils.StartTween(entry, "x", "xTween", offscreenX, ENTER_TIME, now)
end

function NotifyGUI:Show(payload)
	WindowUtils.PushBanner(notifications, payload, 5, allocateSlot, function(entry, data)
		entry.header = if type(data.header) == "string" and data.header ~= "" then data.header else nil
		entry.severity = if type(data.severity) == "string" then data.severity:lower() else nil
	end)
end

function NotifyGUI:Hide()
	WindowUtils.HideBanners(notifications, releaseSlot)
end

function NotifyGUI:Draw(ui, interface)
	if #notifications == 0 then return end

	local now = os.clock()
	local screen = WindowUtils.ScreenSize(ui)

	for _, entry in ipairs(notifications) do
		if entry.height == nil then
			measureEntry(ui, entry)
		end
	end

	WindowUtils.AdvanceBannerTweens(notifications, { "x", "y" }, "x", now, function(entry, at)
		entry.expiresAt = at + entry.duration
	end)

	if WindowUtils.RemoveFinishedBanners(notifications, releaseSlot) and #notifications == 0 then
		return
	end

	local offscreenX = screen.X + 4

	local targets = {}
	local bottom = screen.Y - 100

	for _, entry in ipairs(notifications) do
		local targetY = bottom - entry.height
		targets[entry] = targetY
		bottom = targetY - 8
	end

	for _, entry in ipairs(notifications) do
		local targetY = targets[entry]
		local restX = math.max(0, screen.X - entry.width - 16)

		if entry.x == nil then
			entry.x = offscreenX
			entry.y = targetY
			entry.phase = "enter"

			WindowUtils.StartTween(entry, "x", "xTween", restX, ENTER_TIME, now)
		elseif entry.phase ~= "exit" then
			WindowUtils.DriveBannerTween(entry, "x", restX, ENTER_TIME, now)
			WindowUtils.DriveBannerTween(entry, "y", targetY, ENTER_TIME, now)
		end

		if entry.phase == "visible" and entry.expiresAt and now >= entry.expiresAt then
			startExit(entry, offscreenX, now)
		end
	end

	for _, entry in ipairs(notifications) do
		local columnWidth = WindowUtils.ColumnWidth(ui, entry.width, entry.anonymous, 80)

		ui:SetNextWindowPos(Vector2.new(math.floor(entry.x), math.floor(entry.y)))
		ui:SetNextWindowSize(Vector2.new(entry.width, entry.height))

		if entry.needsFocus then
			ui:SetNextWindowFocus()
			entry.needsFocus = false
		end

		local style = windowStyleFor(entry.severity)
		local pushedColors = pushWindowStyle(ui, style)

		local open, closed = ui:Begin(
			"VRTX Admin Notification" .. "###notifywindow_" .. tostring(entry.slot),
			WindowUtils.MessageWindowOptions(entry.width, entry.height)
		)

		ui:PopStyleColor(pushedColors)
		applyTitleTextColor(ui, style)

		if closed and entry.phase ~= "exit" then
			startExit(entry, offscreenX, now)
		end

		if open then
			local fillColor = if style and style.Progress then style.Progress else nil

			WindowUtils.DrawBannerBody(ui, {
				childId = "##notifybody",
				width = entry.width,
				bodyHeight = entry.bodyHeight,
				sender = WindowUtils.SenderText(entry),
				message = entry.message,
				author = entry.author,
				authorId = entry.authorId,
				anonymous = entry.anonymous,
				textSize = NOTIFY_TEXT_SIZE,
				columnWidth = columnWidth,
				fraction = WindowUtils.ProgressFraction(entry.expiresAt, entry.duration, now),
				progressColor = fillColor,
			})
		end

		ui:End()
	end
end

return NotifyGUI
