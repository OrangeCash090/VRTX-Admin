--[[
	Server/Services/Player/Respawn.luau
	Author: @orangecash

	This file queues and runs batched respawns using the shared RespawnTime
	workaround and restores each player's position when their character
	respawns.

	Respawn.RespawnMany(table players): void - Queues a batch respawn and
	blocks until the batch finishes.
]]--

local Players = game:GetService("Players")
local Character = require(script.Parent:WaitForChild("Character"))
local Lifecycle = require(script.Parent.Parent:WaitForChild("Lifecycle"))

local Respawn = {}

local respawnHooks = {}
local respawnIds = {}

local respawnQueue = {}
local respawnWorkerActive = false

local function nextRespawnId(player)
	local id = (respawnIds[player] or 0) + 1
	respawnIds[player] = id
	return id
end

local function disconnectRespawnRecord(record)
	if record and record.connection then
		record.connection:Disconnect()
		record.connection = nil
	end
end

local function clearRespawnHook(player)
	nextRespawnId(player)

	local record = respawnHooks[player]
	respawnHooks[player] = nil

	disconnectRespawnRecord(record)
end

local function installRespawnHook(player, originalCFrame)
	clearRespawnHook(player)

	local id = nextRespawnId(player)
	local record = {}

	record.connection = player.CharacterAdded:Connect(function(newCharacter)
		if respawnHooks[player] ~= record then
			return
		end

		respawnHooks[player] = nil
		disconnectRespawnRecord(record)

		if respawnIds[player] ~= id or not originalCFrame then
			return
		end

		local newRoot = newCharacter:WaitForChild("HumanoidRootPart", 5)

		if newRoot and respawnIds[player] == id then
			newRoot.CFrame = originalCFrame
		end
	end)

	respawnHooks[player] = record

	task.delay(5, function()
		if respawnHooks[player] == record then
			respawnHooks[player] = nil
			disconnectRespawnRecord(record)

			if respawnIds[player] == id then
				nextRespawnId(player)
			end
		end
	end)
end

local function runRespawnWindow(players)
	local entries = {}

	for _, player in ipairs(players) do
		local humanoid = Character.Humanoid(player)
		local root = Character.Root(player)

		if humanoid then
			table.insert(entries, {
				player = player,
				humanoid = humanoid,
				originalCFrame = root and root.CFrame,
				ok = false,
			})
		end
	end

	if #entries == 0 then
		return
	end

	for _, entry in ipairs(entries) do
		installRespawnHook(entry.player, entry.originalCFrame)
	end

	-- thanks kindtracker
	local oldRespawnTime = Players.RespawnTime
	Players.RespawnTime = 0

	task.wait(0.1)

	for _, entry in ipairs(entries) do
		entry.ok = pcall(function()
			local humanoid = entry.humanoid
			local character = humanoid.Parent

			if character then
				for _, descendant in ipairs(character:GetDescendants()) do
					if descendant:IsA("ForceField") then
						descendant:Destroy()
					end
				end
			end

			humanoid.Health = 0
		end)
	end

	task.wait(0.1)

	Players.RespawnTime = oldRespawnTime

	for _, entry in ipairs(entries) do
		if not entry.ok then
			clearRespawnHook(entry.player)
		end
	end
end

local function processRespawnQueue()
	while true do
		local request = table.remove(respawnQueue, 1)

		if not request then
			respawnWorkerActive = false
			return
		end

		runRespawnWindow(request.players)
		request.done = true
	end
end

function Respawn.RespawnMany(players)
	local request = {
		players = players,
		done = false,
	}

	table.insert(respawnQueue, request)

	if not respawnWorkerActive then
		respawnWorkerActive = true
		task.spawn(processRespawnQueue)
	end

	while not request.done do
		task.wait()
	end
end

Lifecycle.Track({
	onLeave = function(player)
		clearRespawnHook(player)
		respawnIds[player] = nil
	end,
})

return Respawn
