--[[
	Shared/Core/Fly.luau
	Author: @orangecash

	This file holds shared flight tuning values and pure helpers used by both
	the client and server fly controllers.

	Fly.ClampSpeed(number? speed): number - Clamps a speed into the allowed
	range, defaulting to Fly.DefaultSpeed.

	Fly.ClampPitch(number pitch): number - Clamps pitch to +/-Fly.MaxPitch.

	Fly.Rotation(number yaw, number pitch): CFrame - Builds the flight-facing
	rotation.
]]--

local Fly = {}

Fly.DefaultSpeed = 50
Fly.MinSpeed = 1
Fly.MaxSpeed = 1000
Fly.MaxPitch = 1.3962634015954636

function Fly.ClampSpeed(speed)
	return math.clamp(tonumber(speed) or Fly.DefaultSpeed, Fly.MinSpeed, Fly.MaxSpeed)
end

function Fly.ClampPitch(pitch)
	return math.clamp(pitch, -Fly.MaxPitch, Fly.MaxPitch)
end

function Fly.Rotation(yaw, pitch)
	return CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0)
end

return Fly
