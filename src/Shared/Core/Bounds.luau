--[[
	Shared/Core/Bounds.luau
	Author: @orangecash

	This file provides bounds helpers for keeping characters
	inside KeepInside structures and jail cells.

	Bounds.FromModel(Instance model, number? margin): table - Returns a bounds
	table with center, size and margin fields.

	Bounds.Clamp(Vector3 position, table bounds): Vector3 - Clamps a position
	inside the bounds, honoring their margin.
]]--

local Bounds = {}

function Bounds.FromModel(model, margin)
	local cframe, size = model:GetBoundingBox()

	return {
		center = cframe.Position,
		size = size,
		margin = margin or 0,
	}
end

function Bounds.Clamp(position, bounds)
	local margin = bounds.margin or 0

	local halfX = math.max(0, bounds.size.X / 2 - margin)
	local halfY = math.max(0, bounds.size.Y / 2 - margin)
	local halfZ = math.max(0, bounds.size.Z / 2 - margin)
	
	local offset = position - bounds.center

	return bounds.center + Vector3.new(
		math.clamp(offset.X, -halfX, halfX),
		math.clamp(offset.Y, -halfY, halfY),
		math.clamp(offset.Z, -halfZ, halfZ)
	)
end

return Bounds
