--[[
	Server/Services/World/World.luau
	Author: @orangecash

	This file edits and resets global Lighting and Workspace settings.
	Original values are captured when the module loads.

	World.SetTime(number hours): bool - Sets the time of day.

	World.SetBrightness(number value): bool - Sets the brightness in Lighting
	to a specified value.

	World.SetAmbient(Color3 color): bool - Sets Lighting.Ambient to the given
	color.

	World.SetFogColor(Color3 color): bool - Sets Lighting.FogColor to the given
	color.

	World.SetFog(
		number startDistance, number endDistance
	): (bool, string?) - Sets Lighting.FogStart and FogEnd, rejecting an end
	distance smaller than the start distance.

	World.RemoveFog(): bool - Pushes fog out of view by setting FogStart to 0
	and FogEnd to 100000.

	World.SetGravity(number value): bool - Sets Workspace.Gravity to a specific
	value.

	World.ResetGravity(): bool - Restores Workspace.Gravity to its value at
	module load.

	World.ResetLighting(): bool - Restores Lighting time, brightness, ambient
	and fog settings to their original values.
]]--

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local World = {}

local originals = {
	ClockTime = Lighting.ClockTime,
	Brightness = Lighting.Brightness,
	Ambient = Lighting.Ambient,
	FogColor = Lighting.FogColor,
	FogStart = Lighting.FogStart,
	FogEnd = Lighting.FogEnd,
	Gravity = Workspace.Gravity,
}

function World.SetTime(hours)
	Lighting.ClockTime = hours % 24
	return true
end

function World.SetBrightness(value)
	Lighting.Brightness = math.max(0, value)
	return true
end

function World.SetAmbient(color)
	Lighting.Ambient = color
	return true
end

function World.SetFogColor(color)
	Lighting.FogColor = color
	return true
end

function World.SetFog(startDistance, endDistance)
	if endDistance < startDistance then
		return false, "fog end must be at least the fog start"
	end

	Lighting.FogStart = math.max(0, startDistance)
	Lighting.FogEnd = math.max(0, endDistance)

	return true
end

function World.RemoveFog()
	Lighting.FogStart = 0
	Lighting.FogEnd = 100000

	return true
end

function World.SetGravity(value)
	Workspace.Gravity = value
	return true
end

function World.ResetGravity()
	Workspace.Gravity = originals.Gravity
	return true
end

function World.ResetLighting()
	Lighting.ClockTime = originals.ClockTime
	Lighting.Brightness = originals.Brightness
	Lighting.Ambient = originals.Ambient
	Lighting.FogColor = originals.FogColor
	Lighting.FogStart = originals.FogStart
	Lighting.FogEnd = originals.FogEnd

	return true
end

return World
