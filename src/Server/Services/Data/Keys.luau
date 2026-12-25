--[[
	Server/Services/Data/Keys.luau
	Author: @orangecash

	This file defines the DataStore keys used by persistent services.
]]--

local Keys = {
	Bans = "bans",
	Ranks = "ranks",
}

function Keys.User(userId)
	return "user_" .. tostring(userId)
end

return Keys
