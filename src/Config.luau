--[[
	Config.luau
	Author: @orangecash

	This file is the central configuration table for VRTX Admin, covering the
	chat prefix, rank tiers, permission settings, rate limits, log limits, 
	and DataStore settings.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RankTypes = require(ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared"):WaitForChild("Types"):WaitForChild("RankTypes"))

local Config = {}

Config.Prefix = ";"

Config.Levels = {
	{ Level = RankTypes.Owner, Users = {} },
	{ Level = RankTypes.Admin, Users = {} },
}

Config.DefaultLevel = RankTypes.Player
Config.TargetOthersMinLevel = RankTypes.Mod
Config.MassTargetMinLevel = RankTypes.Mod

Config.RateLimit = {
	Count = 10,
	Window = 1,
}

Config.LogLimit = 200

Config.DataStore = {
	Enabled = true,
	Name = "VRTXAdmin",
	Scope = "global",
	Retries = 3,
	RetryDelay = 1,
}

return Config
