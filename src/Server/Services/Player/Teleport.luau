--[[
	Server/Services/Player/Teleport.luau
	Author: @orangecash

	This file moves players to CFrames and remembers per-player return points
	for the goto and return commands.

	Teleport.GetCFrame(Player player): CFrame? - Returns the CFrame of the
	player's root part or nil.

	Teleport.MoveTo(
		Player player, CFrame cframe
	): (bool, string?) - Teleports the player's root part to the given CFrame.

	Teleport.MoveToFacing(
		Player player, CFrame cframe, Vector3 lookAt
	): (bool, string?) - Teleports the player to the given position and faces
	them toward lookAt.

	Teleport.SetReturnPoint(Player player): (bool, string?) - Saves the
	player's current root CFrame as their return point for this session.

	Teleport.Return(Player player): (bool, string?) - Teleports the player
	back to their saved return point and clears it.
]]--

local Character = require(script.Parent:WaitForChild("Character"))
local Lifecycle = require(script.Parent.Parent:WaitForChild("Lifecycle"))

local Teleport = {}
local returnPoints = setmetatable({}, { __mode = "k" })

function Teleport.GetCFrame(player)
	local root = Character.Root(player)
	return if root then root.CFrame else nil
end

function Teleport.MoveTo(player, cframe)
	local root = Character.Root(player)
	if not root then return false, "player has no character" end

	root.CFrame = cframe
	return true
end

function Teleport.MoveToFacing(player, cframe, lookAt)
	return Teleport.MoveTo(player, CFrame.new(cframe.Position, lookAt))
end

function Teleport.SetReturnPoint(player)
	local cframe = Teleport.GetCFrame(player)
	if not cframe then return false, "player has no character" end

	returnPoints[player] = cframe
	return true
end

function Teleport.Return(player)
	local cframe = returnPoints[player]

	if not cframe then return false, "no return point saved" end
	local ok, err = Teleport.MoveTo(player, cframe)

	if ok then returnPoints[player] = nil end
	return ok, err
end

Lifecycle.Track({
	onCharacterAdded = function(player)
		returnPoints[player] = nil
	end,
	onLeave = function(player)
		returnPoints[player] = nil
	end,
})

return Teleport
