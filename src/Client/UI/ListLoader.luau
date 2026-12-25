--[[
	Client/UI/ListLoader.luau
	Author: @orangecash

	This file implements the shared loading, refresh, and error state used by
	list-style windows.

	ListLoader.New(
		string requestName, string defaultError, table? requestPayload
	): table - Creates a loader state with Load(payload) and Reset() methods.
]]--

local Network = require(script.Parent.Parent:WaitForChild("Core"):WaitForChild("Network"))

local ListLoader = {}

function ListLoader.New(requestName, defaultError, requestPayload)
	local loader = {
		requestName = requestName,
		defaultError = defaultError or "failed to load",
		requestPayload = requestPayload,
		data = {},
		loading = false,
		loaded = false,
		errorMessage = nil,
		refreshRequested = false,
		requestSerial = 0,
	}

	function loader:Load(payload)
		self.requestSerial += 1
		local serial = self.requestSerial

		self.loading = true
		self.errorMessage = nil

		task.spawn(function()
			local ok, result = Network.Call(self.requestName, payload or self.requestPayload)

			if serial ~= self.requestSerial then
				return
			end

			self.loading = false
			self.loaded = true

			if ok and type(result) == "table" then
				self.data = result
			else
				self.data = {}
				self.errorMessage = tostring(result or self.defaultError)
			end
		end)
	end

	function loader:Reset()
		self.data = {}
		self.loading = false
		self.loaded = false
		self.errorMessage = nil
		self.refreshRequested = false
	end

	return loader
end

return ListLoader
