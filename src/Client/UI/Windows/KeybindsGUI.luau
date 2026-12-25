--[[
	Client/UI/Windows/KeybindsGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by VTGui, and it deals with
	adding, removing, and remapping player command keybinds.

	KeybindsGUI::Show(): void - Shows the UI.

	KeybindsGUI::Hide(): void - Hides the UI.

	KeybindsGUI::Draw(VTGui ui, Interface interface) - Draws the UI.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Parser = require(Shared:WaitForChild("Core"):WaitForChild("Parser"))

local Client = script.Parent.Parent.Parent
local Core = Client:WaitForChild("Core")
local Commands = require(Core:WaitForChild("Commands"))
local Keybinds = require(Core:WaitForChild("Keybinds"))
local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))

local KeybindsGUI = {}

local WINDOW_SIZE = Vector2.new(520, 380)
local ERROR_COLOR = Color3.fromRGB(235, 85, 85)

local visible = false
local needsCenter = true
local needsFocus = true

local bindings = {}
local loaded = false
local loading = false
local saving = false

local errorMessage = nil
local draftKey = nil
local draftCommand = ""
local capturing = nil

Keybinds.OnChanged(function(list)
	bindings = list
	loaded = true
end)

local function cancelCapture()
	Keybinds.CancelCapture()
	capturing = nil
end

local function keyButtonWidthFor(rowWidth)
	return math.min(130, math.max(80, math.floor(rowWidth * 0.25)))
end

local function saveBindings(nextBindings, onSuccess)
	if saving then return end

	saving = true
	errorMessage = nil

	task.spawn(function()
		local ok, result = Keybinds.Save(nextBindings)
		saving = false

		if ok then
			bindings = Keybinds.GetBindings()
			loaded = true
			errorMessage = nil

			if onSuccess then
				onSuccess()
			end
		else
			errorMessage = tostring(result or "failed to save keybinds")
		end
	end)
end

local function startCapture(target)
	if saving then return end

	capturing = target
	errorMessage = nil

	Keybinds.BeginCapture(function(keyName)
		capturing = nil

		if not keyName then
			return
		end

		if target == "new" then
			draftKey = keyName
			return
		end

		local oldKey = target
		if keyName == oldKey then return end

		local nextBindings = {}

		for _, binding in ipairs(Keybinds.GetBindings()) do
			if binding.key == oldKey then
				table.insert(nextBindings, {
					key = keyName,
					command = binding.command,
				})
			else
				table.insert(nextBindings, binding)
			end
		end

		saveBindings(nextBindings)
	end)
end

local function removeBinding(keyName)
	if saving then return end

	local nextBindings = {}

	for _, binding in ipairs(Keybinds.GetBindings()) do
		if binding.key ~= keyName then
			table.insert(nextBindings, binding)
		end
	end

	saveBindings(nextBindings)
end

local function addBinding()
	local command = Parser.Trim(draftCommand)

	if not draftKey then
		errorMessage = nil
		return
	elseif command == "" then
		errorMessage = "Enter a command."
		return
	end

	local nextBindings = {}
	local replaced = false

	for _, binding in ipairs(Keybinds.GetBindings()) do
		if binding.key == draftKey then
			table.insert(nextBindings, {
				key = draftKey,
				command = command,
			})
			replaced = true
		else
			table.insert(nextBindings, binding)
		end
	end

	if not replaced then
		table.insert(nextBindings, {
			key = draftKey,
			command = command,
		})
	end

	saveBindings(nextBindings, function()
		draftKey = nil
		draftCommand = ""
	end)
end

function KeybindsGUI:Show()
	visible = true
	needsCenter = true
	needsFocus = true

	errorMessage = nil
	draftKey = nil
	draftCommand = ""

	capturing = nil
	loading = false

	bindings = Keybinds.GetBindings()
	loaded = Keybinds.IsLoaded()

	if not loaded and not Keybinds.IsLoading() then
		loading = true

		local ok, err = Keybinds.Load()
		loading = false
		loaded = Keybinds.IsLoaded()

		if ok then
			bindings = Keybinds.GetBindings()
		else
			errorMessage = tostring(err or "failed to load keybinds")
		end
	end
end

function KeybindsGUI:Hide()
	visible = false
	cancelCapture()
end

function KeybindsGUI:Draw(ui, interface)
	if not visible then return end

	needsCenter, needsFocus = WindowUtils.PrepareWindow(ui, needsCenter, needsFocus)

	local open, closed = ui:Begin("VRTX Admin Keybinds###keybinds", {
		Size = WINDOW_SIZE,
		Closable = true,
		NoScrollbar = true,
		NoScrollWithMouse = true,
	})

	if closed then
		visible = false
			cancelCapture()
	end

	if open then
		local childPadding = 4
		local sidePadding = ui.Theme.SpacingX + ui.Theme.FramePadding
		local commandRowPadding = math.max(0, (sidePadding + childPadding) * 0.5 - childPadding)

		local available = math.max(1, ui:GetContentRegionAvail().X)
		local listRowWidth = math.max(1, available - 2 * childPadding - commandRowPadding)
		
		local keyWidth = keyButtonWidthFor(listRowWidth)
		local inputWidth = math.max(80, available - keyWidth - ui.Theme.SpacingX)
		local prefix = Commands.GetPrefix(interface)

		local keyButtonText

		if capturing == "new" then
			keyButtonText = "Press a key..."
		elseif draftKey then
			keyButtonText = Keybinds.FormatKey(draftKey)
		else
			keyButtonText = "Set Key"
		end

		if ui:Button(keyButtonText .. "###capturekey", Vector2.new(keyWidth, ui.Theme.RowHeight)) then
			startCapture("new")
		end

		ui:SameLine()
		ui:SetNextItemWidth(inputWidth)
		draftCommand = ui:InputText("##keybindcommand", draftCommand, "command line")

		if ui:Button("Add Keybind", Vector2.new(available, ui.Theme.RowHeight)) then
			addBinding()
		end

		if errorMessage then
			ui:Text(errorMessage, ERROR_COLOR)
		end

		ui:Spacing()

		local errorSpace = if errorMessage then ui:GetTextLineHeight() + ui.Theme.Spacing else 0
		local listHeight = math.max(80, WINDOW_SIZE.Y
			- ui.Theme.RowHeight
			- (2 * ui.Theme.Padding)
			- (2 * ui.Theme.RowHeight)
			- (4 * ui.Theme.Spacing)
			- errorSpace)

		ui:BeginChild("##keybindlist", Vector2.new(0, listHeight), {
			Border = true,
			Padding = 4,
		})

		if (loading or Keybinds.IsLoading()) and not loaded then
			ui:TextDisabled("Loading keybinds...")
		elseif #bindings == 0 then
			ui:TextDisabled("No keybinds configured.")
		else
			for index, binding in ipairs(bindings) do
				ui:PushID("keybind_" .. tostring(index))

				local indentAmount = commandRowPadding / ui.Theme.Indent
				ui:Indent(indentAmount)

				local rowWidth = math.max(1, ui:GetContentRegionAvail().X)
				local keyButtonWidth = keyWidth
				local removeWidth = 84
				local buttonsOffset = math.max(0, rowWidth - keyButtonWidth - ui.Theme.SpacingX - removeWidth)
				local keyLabel = if capturing == binding.key
					then "Press a key..."
					else Keybinds.FormatKey(binding.key)

				ui:AlignTextToFramePadding()
				ui:Text(Commands.FormatLine(binding.command, prefix))

				ui:SameLine(buttonsOffset)

				if ui:Button(keyLabel .. "###rebind", Vector2.new(keyButtonWidth, ui.Theme.RowHeight)) then
					startCapture(binding.key)
				end

				ui:SameLine()

				if ui:Button("Remove", Vector2.new(removeWidth, ui.Theme.RowHeight)) then
					removeBinding(binding.key)
				end

				ui:Unindent(indentAmount)
				ui:PopID()
			end
		end

		ui:EndChild()
	end

	ui:End()
end

return KeybindsGUI
