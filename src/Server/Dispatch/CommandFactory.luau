--[[
	Server/Dispatch/CommandFactory.luau
	Author: @orangecash

	This file builds command definitions for commands that delegate to a
	service, show a window, or apply one service method to every target player.

	CommandFactory.TargetAction(table spec): table - Builds a command spec that
	calls a service method for each player in params.targets. spec supports Name,
	Aliases, Category, Description, Level, Params, Service (defaults to
	"Players"), Method, ArgName, StaticArg and Transform.

	CommandFactory.Window(table spec): table - Builds a command spec that shows
	a window. spec supports Name, Aliases, Category, Description, Level, Params,
	Window and Payload (a table or a function returning one).

	CommandFactory.ServiceCall(table spec): table - Builds a command spec that
	calls a service method with parameters listed in spec.Args.
]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("VRTXAdmin"):WaitForChild("Shared")
local Command = require(Shared:WaitForChild("Core"):WaitForChild("Command"))

local CommandFactory = {}

function CommandFactory.TargetAction(spec)
	local serviceName = spec.Service or "Players"
	local argName = spec.ArgName
	local staticArg = spec.StaticArg
	local transform = spec.Transform

	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = spec.Category,
		Description = spec.Description,
		Level = spec.Level,
		Params = spec.Params or {
			{ Name = "targets", Type = "players" },
		},
		Run = function(context, params)
			local service = context.services[serviceName]
			local method = service[spec.Method]
			local value = staticArg

			if argName then
				value = params[argName]

				if transform then
					value = transform(value)
				end
			end

			for _, player in ipairs(params.targets) do
				method(player, value)
			end

			return true
		end,
	})
end

function CommandFactory.Window(spec)
	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = spec.Category,
		Description = spec.Description,
		Level = spec.Level,
		Params = spec.Params or {},
		Run = function(context, params)
			local payload = if type(spec.Payload) == "function"
				then spec.Payload(params, context)
				else table.clone(spec.Payload or {})

			payload.window = spec.Window
			context.showWindow(payload)
			return true
		end,
	})
end

function CommandFactory.ServiceCall(spec)
	return Command.Define({
		Name = spec.Name,
		Aliases = spec.Aliases,
		Category = spec.Category,
		Description = spec.Description,
		Level = spec.Level,
		Params = spec.Params or {},
		Run = function(context, params)
			local service = context.services[spec.Service]
			local method = service[spec.Method]
			local args = {}

			for index, name in ipairs(spec.Args or {}) do
				args[index] = params[name]
			end

			local ok, err = method(table.unpack(args))

			if ok == false then
				return false, err
			end

			return true
		end,
	})
end

return CommandFactory
