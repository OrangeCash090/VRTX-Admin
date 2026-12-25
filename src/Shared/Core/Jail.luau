--[[
	Shared/Core/Jail.luau
	Author: @orangecash

	This file holds the shared jail model naming and bounds margin used by the
	jail command, client flight prediction and bounds confinement.

	Jail.ModelName(int userId): string - Returns the jail model name for a user.
]]--

local Jail = {}

Jail.Prefix = "VRTX_Jail_"
Jail.Margin = 1

function Jail.ModelName(userId)
	return Jail.Prefix .. tostring(userId)
end

return Jail
