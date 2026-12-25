--[[
	Client/UI/Windows/CommandBarGUI.luau
	Author: @orangecash

	This file is an instance of a GUI that is drawn by
	VTGui, and it deals with typing and executing a command
	through the client command helper.

	CommandBarGUI::Show(): void - Shows the UI.

	CommandBarGUI::Hide(): void - Hides the UI.

	CommandBarGUI::Draw(VTGui ui, Interface interface) - Draws
	the UI.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local Protocol = require(Shared:WaitForChild("Core"):WaitForChild("Protocol"))
local Commands = require(script.Parent.Parent.Parent:WaitForChild("Core"):WaitForChild("Commands"))
local WindowUtils = require(script.Parent.Parent:WaitForChild("WindowUtils"))

local CommandBarGUI = {}

local WINDOW_SIZE = Vector2.new(464, 100)
local EXECUTE_LABEL = "Execute"

local visible = false
local needsCenter = true
local needsFocus = true
local input = ""

local function execute(text, interface)
	local name, args = Commands.ParseLine(text, Commands.GetPrefix(interface))
	if not name then return end

	input = ""

	task.spawn(function()
		Commands.Execute(name, args, Protocol.Sources.CommandBar)
	end)
end

function CommandBarGUI:Show()
	visible = true
	needsCenter = true
	needsFocus = true
end

function CommandBarGUI:Hide()
	visible = false
end

function CommandBarGUI:Draw(ui, interface)
	if not visible then return end

	needsCenter, needsFocus = WindowUtils.PrepareWindow(ui, needsCenter, needsFocus)

	local open, closed = ui:Begin("VRTX Admin Command Bar##commandbar", {
		Size = WINDOW_SIZE,
		Closable = true,
		NoResize = true,
		NoScrollbar = true,
		NoScrollWithMouse = true,
	})

	if closed then
		visible = false
	end

	if open then
		local padding = 2 * ui.Theme.FramePadding
		local buttonWidth = math.ceil(math.max(
			ui:CalcTextSize(EXECUTE_LABEL).X + padding,
			72
		))
		
		local available = math.max(1, ui:GetContentRegionAvail().X)
		local structuralGap = ui.Theme.Spacing + ui.Theme.SpacingX
		local inputWidth = math.max(80, available - buttonWidth - structuralGap)

		ui:SetNextItemWidth(inputWidth)
		local text, _, entered = ui:InputText("##commandbar_input", input, "command line")
		input = text

		ui:SameLine()
		local clicked = ui:Button(EXECUTE_LABEL, Vector2.new(buttonWidth, ui.Theme.RowHeight))

		if entered or clicked then
			execute(text, interface)
		end
	end

	ui:End()
end

return CommandBarGUI
