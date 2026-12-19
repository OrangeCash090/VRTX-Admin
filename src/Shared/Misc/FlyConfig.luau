--[[
	Shared/Misc/FlyConfig.luau
	Author: @orangecash

	This file holds the shared fly constants and math used by both the client
	controller and the server handler.

	FlyConfig.Rotation(
		number yaw, number pitch
	): CFrame - Builds the fly rotation CFrame from yaw and pitch angles.

	FlyConfig.Direction(
		CFrame rotation, number forward, number strafe, number vertical
	): Vector3 - Combines movement inputs with the rotation's look, right, and up
	vectors into a world-space direction.
]]--

local FlyConfig = {}

FlyConfig.Speed = 50
FlyConfig.MinSpeed = 1
FlyConfig.MaxSpeed = 1000
FlyConfig.Control = 1
FlyConfig.VerticalScale = 0.2
FlyConfig.MaxPitch = 1.3962634015954636 -- I like big decimal :)

function FlyConfig.Rotation(yaw, pitch)
	return CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0)
end

function FlyConfig.Direction(rotation, forward, strafe, vertical)
	return rotation.LookVector * forward
		+ rotation.RightVector * strafe
		+ rotation.UpVector * vertical
end

return FlyConfig
