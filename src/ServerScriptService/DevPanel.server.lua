-- Studio-only developer commands for DOORS: Schal's Subfloor.
-- This panel is disabled in published servers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	return
end

local REMOTE_NAME = "SubfloorDevCommand"
local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = REMOTE_NAME
	remote.Parent = ReplicatedStorage
end

local function getContainers(player)
	local character = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	return backpack, character
end

local function hasTool(player, toolName)
	local backpack, character = getContainers(player)
	return (backpack and backpack:FindFirstChild(toolName))
		or (character and character:FindFirstChild(toolName))
end

local function giveCrucifix(player)
	if hasTool(player, "Crucifix") then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Crucifix"
	tool.ToolTip = "A mysterious protective artifact."
	tool.RequiresHandle = false
	tool.CanBeDropped = false
	tool.Parent = player:WaitForChild("Backpack")
end

local function giveFlashlight(player)
	if hasTool(player, "Flashlight") then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Flashlight"
	tool.ToolTip = "Click to toggle the light."
	tool.RequiresHandle = true
	tool.CanBeDropped = false

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 0.35, 1.1)
	handle.Color = Color3.fromRGB(55, 60, 70)
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	local light = Instance.new("PointLight")
	light.Name = "FlashlightLight"
	light.Brightness = 2
	light.Range = 24
	light.Enabled = false
	light.Parent = handle

	tool.Activated:Connect(function()
		light.Enabled = not light.Enabled
	end)

	tool.Parent = player:WaitForChild("Backpack")
end

local vitaminCooldown = {}

local function giveVitamins(player)
	if hasTool(player, "Vitamins") then
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Vitamins"
	tool.ToolTip = "Click for a short speed boost."
	tool.RequiresHandle = false
	tool.CanBeDropped = false

	tool.Activated:Connect(function()
		if vitaminCooldown[player] then
			return
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end

		vitaminCooldown[player] = true
		local oldSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = math.max(oldSpeed, 24)
		tool:Destroy()

		task.delay(5, function()
			if humanoid.Parent then
				humanoid.WalkSpeed = oldSpeed
			end
			vitaminCooldown[player] = nil
		end)
	end)

	tool.Parent = player:WaitForChild("Backpack")
end

remote.OnServerEvent:Connect(function(player, command)
	if not RunService:IsStudio() or typeof(command) ~= "string" then
		return
	end

	if command == "Crucifix" then
		giveCrucifix(player)
	elseif command == "Flashlight" then
		giveFlashlight(player)
	elseif command == "Vitamins" then
		giveVitamins(player)
	elseif command == "Heal" then
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = humanoid.MaxHealth
		end
	elseif command == "Reset" then
		player:LoadCharacter()
	elseif command == "TeleportSeek" then
		local spawnPart = workspace:FindFirstChild("SeekChaseSpawn", true)
		if not spawnPart or not spawnPart:IsA("BasePart") then
			warn("[DevPanel] Add a BasePart named 'SeekChaseSpawn' where the Seek chase should begin.")
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			character:PivotTo(spawnPart.CFrame + Vector3.new(0, 3, 0))
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	vitaminCooldown[player] = nil
end)
