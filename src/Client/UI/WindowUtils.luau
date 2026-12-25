--[[
	Client/UI/WindowUtils.luau
	Author: @orangecash

	This file is basically just a bunch of helpful
	windows functions and global variables used by
	the GUIs.
]]--

local WindowUtils = {}

WindowUtils.AvatarSize = Vector2.new(96, 96)
WindowUtils.AvatarTitleColor = Color3.fromRGB(36, 69, 109)
WindowUtils.ProgressHeight = 3

function WindowUtils.ScreenSize(ui)
	local screen = ui.Gui.AbsoluteSize

	if screen.X <= 0 or screen.Y <= 0 then
		return Vector2.new(1920, 1080)
	end

	return screen
end

function WindowUtils.ProgressFraction(expiresAt, duration, now)
	if not expiresAt or duration <= 0 then return 1 end
	return math.clamp((expiresAt - now) / duration, 0, 1)
end

function WindowUtils.CleanDuration(value, default, minimum, maximum)
	if type(value) ~= "number" or value <= 0 then
		return default
	end

	return math.clamp(value, minimum, maximum)
end

function WindowUtils.AvatarInitial(name)
	local clean = string.gsub(tostring(name or ""), "^@+", "")
	local first = string.match(clean, "%S")

	return if first then string.upper(first) else "?"
end

function WindowUtils.FormatAuthor(name, rank)
	name = tostring(name or "")
	if name == "" then return "" end

	local author = name

	if string.sub(author, 1, 1) ~= "@" then
		author = "@" .. author
	end

	if rank and rank ~= "" then
		author ..= " (" .. rank .. ")"
	end

	return author
end

-- thanks Waset for the headshot method
function WindowUtils.HeadshotImageId(userId)
	userId = tonumber(userId)

	if not userId or userId <= 0 then return nil end
	return "/texture/headshot/" .. tostring(userId) .. "?res=256"
end

function WindowUtils.DrawAvatar(ui, name, userId)
	local imageId = WindowUtils.HeadshotImageId(userId)

	if imageId then
		ui:Image(imageId, WindowUtils.AvatarSize)
	else
		ui:Button(WindowUtils.AvatarInitial(name) .. "##headshot", {
			Size = WindowUtils.AvatarSize,
			Color = WindowUtils.AvatarTitleColor,
		})
	end
end

function WindowUtils.DrawMessageBody(ui, sender, message, textSize, columnWidth)
	ui:PushFont(ui.Theme.Font, textSize)
	ui:PushTextWrapPos(columnWidth)

	ui:PushStyleColor(ui.Col.Text, Color3.fromRGB(255, 255, 255))
	ui:TextWrapped(sender)
	ui:PopStyleColor()

	ui:PushStyleColor(ui.Col.Text, ui.Theme.TextDisabled)
	ui:TextWrapped(message)
	ui:PopStyleColor()

	ui:PopTextWrapPos()
	ui:PopFont()
end

function WindowUtils.DrawMessageRow(ui, sender, message, author, authorId, anonymous, textSize, columnWidth)
	if anonymous then
		WindowUtils.DrawMessageBody(ui, sender, message, textSize, columnWidth)
		return
	end

	WindowUtils.DrawAvatar(ui, author, authorId)

	ui:SameLine()
	ui:BeginGroup("##messagebody_text")

	WindowUtils.DrawMessageBody(ui, sender, message, textSize, columnWidth)

	ui:EndGroup()
end

function WindowUtils.DrawProgressBar(ui, fraction, width, height, color)
	local fillColor = color or ui.Theme.PlotHistogram
	local trackColor = fillColor:Lerp(Color3.new(0, 0, 0), 0.7)

	ui:PushStyleColor(ui.Col.FrameBg, trackColor)
	ui:PushStyleColor(ui.Col.PlotHistogram, fillColor)
	ui:ProgressBar(
		fraction,
		"",
		Vector2.new(math.max(1, width), height or WindowUtils.ProgressHeight)
	)

	ui:PopStyleColor(2)
end

local function ensureTitleRefreshButton(ui, node)
	if node.vrtxRefreshButton then return node.vrtxRefreshButton end

	local rowHeight = ui.Theme.RowHeight
	local button = Instance.new("TextButton")

	button.Name = "RefreshButton"
	button.Text = "R"
	button.Font = ui.Theme.Font
	button.TextSize = ui.Theme.TextSize
	button.TextColor3 = ui.Theme.Text
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.BackgroundColor3 = ui.Theme.HeaderHovered
	button.BorderSizePixel = 0
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -rowHeight, 0, 0)
	button.Size = UDim2.fromOffset(rowHeight, rowHeight)
	button.ZIndex = 4
	button.Parent = node.titleBar

	button.Activated:Connect(function()
		if node.vrtxOnRefresh then
			node.vrtxOnRefresh()
		end
	end)

	button.MouseEnter:Connect(function()
		button.BackgroundTransparency = 0
	end)

	button.MouseLeave:Connect(function()
		button.BackgroundTransparency = 1
	end)

	node.vrtxRefreshButton = button
	return button
end

local function reserveTitleButtonSpace(ui, node)
	if not node or not node.title then return end

	local rowHeight = ui.Theme.RowHeight
	local titleLeft = node.title.Position.X.Offset
	node.title.Size = UDim2.new(1, -(titleLeft + rowHeight * 2 + 8), 0, rowHeight)
end

function WindowUtils.AttachTitleRefresh(ui, onRefresh)
	local node = ui._context and ui._context.node

	if node and node.titleBar then
		node.vrtxOnRefresh = onRefresh
		ensureTitleRefreshButton(ui, node)
		reserveTitleButtonSpace(ui, node)
	end
end

function WindowUtils.DrawSearchSortRow(ui, searchId, query, sortIndex, sortModes, placeholder, sortId)
	local available = math.max(1, ui:GetContentRegionAvail().X)

	if not sortModes then
		ui:SetNextItemWidth(available)
		return ui:InputText("##" .. searchId, query, placeholder)
	end

	local longest = 0

	for _, name in ipairs(sortModes) do
		longest = math.max(longest, ui:CalcTextSize(name).X)
	end

	local sortWidth = math.ceil(longest + ui.Theme.RowHeight + 2 * ui.Theme.FramePadding)
	local structuralGap = ui.Theme.Spacing + ui.Theme.SpacingX
	local inputWidth = math.max(24, available - sortWidth - structuralGap)

	ui:SetNextItemWidth(inputWidth)
	local newQuery = ui:InputText("##" .. searchId, query, placeholder)

	ui:SameLine()
	ui:SetNextItemWidth(sortWidth)
	local newSortIndex = ui:Combo("##" .. sortId, sortIndex, sortModes)

	return newQuery, newSortIndex
end

function WindowUtils.DrawEntryContextMenu(ui, actionLabel)
	if not ui:BeginPopupContextItem("entry") then return false end

	local closeLabel = "Close"
	local padding = 2 * ui.Theme.FramePadding
	local buttonWidth = math.ceil(math.max(
		ui:CalcTextSize(actionLabel).X + padding,
		ui:CalcTextSize(closeLabel).X + padding
	))
	local buttonSize = Vector2.new(buttonWidth, ui.Theme.RowHeight)

	local action = ui:Button(actionLabel, buttonSize)
	local close = ui:Button(closeLabel, buttonSize)

	if action or close then
		ui:CloseCurrentPopup()
	end

	ui:EndPopup()
	return action
end

local function listHeight(ui, fallback)
	local windowSize = ui:GetWindowSize()
	return math.max(120, math.floor((windowSize and windowSize.Y or fallback) - 70))
end

function WindowUtils.BeginListChild(ui, id, fallbackHeight)
	ui:BeginChild(id, Vector2.new(0, listHeight(ui, fallbackHeight)), {
		Border = true,
		Padding = 4,
	})
end

function WindowUtils.MessageWindowOptions(width, height)
	return {
		Size = Vector2.new(width, height),
		Closable = true,
		NoResize = true,
		NoMove = true,
		NoScrollbar = true,
		NoScrollWithMouse = true,
		NoCollapse = true,
	}
end

function WindowUtils.EntryFromPayload(payload, defaultDuration)
	payload = if type(payload) == "table" then payload else {}

	local text = tostring(payload.message or "")
	if text == "" then return nil end

	return {
		message = text,
		author = tostring(payload.author or "Admin"),
		authorRank = tostring(payload.authorRank or ""),
		authorId = tonumber(payload.authorId) or 0,
		anonymous = payload.anonymous == true,
		duration = WindowUtils.CleanDuration(payload.duration, defaultDuration, 1, 120),
		phase = "enter",
		needsFocus = true,
	}
end

function WindowUtils.CreateSlotPool()
	local freeSlots = {}
	local slotCount = 0

	local function allocate()
		local slot = table.remove(freeSlots)
		if slot then return slot end

		slotCount += 1
		return slotCount
	end

	local function release(slot)
		table.insert(freeSlots, slot)
	end

	return allocate, release
end

function WindowUtils.StartTween(holder, field, tweenField, targetValue, duration, now)
	holder[tweenField] = {
		from = holder[field],
		to = targetValue,
		start = now,
		duration = duration,
	}
end

-- its cheaper if we just avoid tweenservice, it's linear
function WindowUtils.AdvanceTween(holder, field, tweenField, now)
	local tween = holder[tweenField]
	if not tween then return false end

	local alpha = 1

	if tween.duration > 0 then
		alpha = math.clamp((now - tween.start) / tween.duration, 0, 1)
	end

	holder[field] = tween.from + (tween.to - tween.from) * alpha

	if alpha >= 1 then
		holder[field] = tween.to
		holder[tweenField] = nil

		return true
	end

	return false
end

function WindowUtils.PrepareWindow(ui, needsCenter, needsFocus, centerSize)
	if needsCenter then
		ui:SetNextWindowPosCenter(centerSize)
		needsCenter = false
	end

	if needsFocus then
		ui:SetNextWindowFocus()
		needsFocus = false
	end

	return needsCenter, needsFocus
end

function WindowUtils.SenderText(entry)
	if entry.header then
		return entry.header
	end

	if entry.anonymous then
		return "Server:"
	end

	return WindowUtils.FormatAuthor(entry.author, entry.authorRank) .. ":"
end

function WindowUtils.ColumnWidth(ui, width, anonymous, minimum)
	local padding = ui.Theme.Padding
	local reserved = if anonymous then 0 else WindowUtils.AvatarSize.X + ui.Theme.SpacingX

	return math.max(minimum or 80, width - 2 * padding - reserved)
end

function WindowUtils.MeasureMessage(ui, sender, message, textSize, columnWidth)
	ui:PushFont(ui.Theme.Font, textSize)

	local senderHeight = ui:CalcTextSize(sender, columnWidth).Y
	local textHeight = ui:CalcTextSize(message, columnWidth).Y

	ui:PopFont()

	return math.max(WindowUtils.AvatarSize.Y, senderHeight + ui.Theme.Spacing + textHeight)
end

function WindowUtils.BannerHeight(ui, bodyHeight)
	local extras = 1 + WindowUtils.ProgressHeight + 2 * ui.Theme.Spacing
	return math.ceil(bodyHeight + extras + 2 * ui.Theme.Padding + ui.Theme.RowHeight)
end

function WindowUtils.DrawBannerBody(ui, options)
	local bodyWidth = math.max(1, options.width - 2 * ui.Theme.Padding)

	ui:BeginChild(options.childId, Vector2.new(bodyWidth, options.bodyHeight), {
		Border = false,
		BackgroundTransparency = 1,
		Padding = 0,
	})

	WindowUtils.DrawMessageRow(
		ui,
		options.sender,
		options.message,
		options.author,
		options.authorId,
		options.anonymous,
		options.textSize,
		options.columnWidth
	)

	ui:EndChild()
	ui:Separator()

	local available = ui:GetContentRegionAvail().X
	WindowUtils.DrawProgressBar(
		ui,
		options.fraction,
		available,
		WindowUtils.ProgressHeight,
		options.progressColor
	)
end

function WindowUtils.PushBanner(entries, payload, defaultDuration, allocateSlot, configure)
	payload = if type(payload) == "table" then payload else {}

	local entry = WindowUtils.EntryFromPayload(payload, defaultDuration)
	if not entry then return nil end

	entry.slot = allocateSlot()

	if configure then
		configure(entry, payload)
	end

	for _, existing in ipairs(entries) do
		existing.needsFocus = false
	end

	table.insert(entries, 1, entry)
	return entry
end

function WindowUtils.HideBanners(entries, releaseSlot)
	for _, entry in ipairs(entries) do
		releaseSlot(entry.slot)
	end

	table.clear(entries)
end

function WindowUtils.AdvanceBannerTweens(entries, axes, primaryAxis, now, onEnter)
	for _, entry in ipairs(entries) do
		local primaryCompleted = false

		for _, axis in ipairs(axes) do
			local completed = WindowUtils.AdvanceTween(entry, axis, axis .. "Tween", now)

			if axis == primaryAxis then
				primaryCompleted = completed
			end
		end

		if primaryCompleted then
			if entry.phase == "enter" then
				entry.phase = "visible"

				if onEnter then
					onEnter(entry, now)
				end
			elseif entry.phase == "exit" then
				entry.finished = true
			end
		end
	end
end

function WindowUtils.RemoveFinishedBanners(entries, releaseSlot)
	local index = #entries
	local removedAny = false

	while index >= 1 do
		local entry = entries[index]

		if entry.finished then
			releaseSlot(entry.slot)
			table.remove(entries, index)
			removedAny = true
		end

		index -= 1
	end

	return removedAny
end

function WindowUtils.DriveBannerTween(entry, axis, target, duration, now)
	local field = axis .. "Tween"
	local tween = entry[field]

	if tween then
		if tween.to ~= target then
			WindowUtils.StartTween(entry, axis, field, target, duration, now)
		end
	elseif math.abs(entry[axis] - target) > 0.5 then
		WindowUtils.StartTween(entry, axis, field, target, duration, now)
	else
		entry[axis] = target
	end
end

function WindowUtils.DrawSelectableEntry(ui, label, options)
	local labelWidth = math.ceil(ui:CalcTextSize(label).X + 2 * ui.Theme.FramePadding)
	local lineWidth = ui:GetContentRegionAvail().X

	ui:Selectable(label, false, { Width = labelWidth, HoverWidth = lineWidth })

	if options.tooltip then
		ui:SetItemTooltip(options.tooltip)
	end

	if options.actionLabel then
		if WindowUtils.DrawEntryContextMenu(ui, options.actionLabel) then
			options.onAction()
		end
	end

	if options.idText then
		ui:SameLine()
		ui:AlignTextToFramePadding()
		ui:TextDisabled(options.idText)
	end
end

return WindowUtils
