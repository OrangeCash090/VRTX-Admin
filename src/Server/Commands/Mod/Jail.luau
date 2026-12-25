local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Shared = Root:WaitForChild("Shared")
local CategoryTypes = require(Shared:WaitForChild("Types"):WaitForChild("CategoryTypes"))
local RankTypes = require(Shared:WaitForChild("Types"):WaitForChild("RankTypes"))
local JailConfig = require(Shared:WaitForChild("Core"):WaitForChild("Jail"))
local JailModel = require(Root:WaitForChild("Library"):WaitForChild("Models"):WaitForChild("JailModel"))
local Character = require(Root:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("Player"):WaitForChild("Character"))

return {
	Name = "jail",
	Aliases = { "cage" },
	Category = CategoryTypes.Moderation,
	Description = "Puts the target players in a jail cell.",
	Level = RankTypes.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		local function buildCell(buildContext)
			local root = buildContext.root or Character.Root(buildContext.player)
			if not root then return nil end

			local model = JailModel:Clone()
			model.Name = JailConfig.ModelName(buildContext.player.UserId)
			model:PivotTo(CFrame.new(root.Position + Vector3.new(0, 1, 0)))
			model.Parent = workspace

			return model
		end

		for _, player in ipairs(params.targets) do
			context.services.FlyServer.Stop(player, true)
			context.services.Structures.Attach(player, "jail", buildCell, {
				KeepInside = true,
				Margin = JailConfig.Margin,
				RebuildOnRespawn = false,
			})
		end

		return true
	end,
}
