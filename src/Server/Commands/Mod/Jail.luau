local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Root = ReplicatedStorage:WaitForChild("VRTXAdmin")
local Category = require(Root:WaitForChild("Shared"):WaitForChild("Category"))
local Rank = require(Root:WaitForChild("Shared"):WaitForChild("Rank"))
local JailModel = require(Root:WaitForChild("Library"):WaitForChild("Models"):WaitForChild("JailModel"))

return {
	Name = "jail",
	Aliases = { "cage" },
	Category = Category.Moderation,
	Description = "Puts the target players in a jail cell.",
	Level = Rank.Mod,
	Params = {
		{ Name = "targets", Type = "players" },
	},
	Run = function(context, params)
		local function buildCell(buildContext)
			local root = buildContext.root or (buildContext.character and buildContext.character:WaitForChild("HumanoidRootPart", 5))
			if not root then return nil end

			local model = JailModel:Clone()
			model.Name = "VRTX_Jail_" .. tostring(buildContext.player.UserId)
			model:PivotTo(CFrame.new(root.Position + Vector3.new(0, 1, 0)))
			model.Parent = workspace

			return model
		end

		for _, player in ipairs(params.targets) do
			context.services.FlyServer.Stop(player, true)
			context.services.Structures.Attach(player, "jail", buildCell, {
				KeepInside = true,
				RebuildOnRespawn = false,
			})
		end

		return true
	end,
}
