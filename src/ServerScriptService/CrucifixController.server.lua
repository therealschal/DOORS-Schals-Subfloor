-- Gives every player a Crucifix and activates its outer hitbox while equipped.
-- Tag an Entity Model with CollectionService tag "Entity", or set its IsEntity
-- attribute to true, so the Crucifix can detect it.
--
-- Creates a visible-to-the-engine (but invisible in-game) KillHitbox part.
-- When the Crucifix is equipped, the KillHitbox becomes very narrow while
-- the separate Crucifix detection box surrounds the player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local TOOL_NAME = "Crucifix"
local ENTITY_TAG = "Entity"
local CHECK_INTERVAL = 0.1

-- Approximate dimensions of the player's normal kill-hitbox area.
local KILL_HITBOX_SIZE = Vector3.new(8, 7, 8)

-- The equipped Crucifix detection area surrounds the player.
-- Roblox world distances are measured in studs, not pixels.
local NARROW_KILL_HITBOX_SIZE = Vector3.new(1, 7, 1)
local CRUCIFIX_PADDING = 1.5
local CRUCIFIX_HITBOX_SIZE = KILL_HITBOX_SIZE + Vector3.new(
	CRUCIFIX_PADDING * 2,
	CRUCIFIX_PADDING * 2,
	CRUCIFIX_PADDING * 2
)

local remote = ReplicatedStorage:FindFirstChild("MoonlightCrucifixEvent")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "MoonlightCrucifixEvent"
	remote.Parent = ReplicatedStorage
end

local function findEntityModel(part)
	local current = part
	while current and current ~= Workspace do
		if current:IsA("Model") then
			if CollectionService:HasTag(current, ENTITY_TAG)
				or current:GetAttribute("IsEntity") == true then
				return current
			end
		end
		current = current.Parent
	end

	if CollectionService:HasTag(part, ENTITY_TAG)
		or part:GetAttribute("IsEntity") == true then
		return part
	end

	return nil
end

local function giveCrucifix(player)
	local starterGear = player:WaitForChild("StarterGear")
	local backpack = player:WaitForChild("Backpack")

	local tool = starterGear:FindFirstChild(TOOL_NAME)
	if not tool then
		tool = Instance.new("Tool")
		tool.Name = TOOL_NAME
		tool.ToolTip = "Hold this to protect yourself from nearby entities."
		tool.RequiresHandle = false
		tool.CanBeDropped = false
		tool.Parent = starterGear
	end

	if not backpack:FindFirstChild(TOOL_NAME) then
		local backpackTool = tool:Clone()
		backpackTool.Parent = backpack
	end
end

local function createKillHitbox(character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return nil
	end

	local hitbox = character:FindFirstChild("KillHitbox")
	if not hitbox then
		hitbox = Instance.new("Part")
		hitbox.Name = "KillHitbox"
		hitbox.Size = KILL_HITBOX_SIZE
		hitbox.Transparency = 1
		hitbox.Anchored = false
		hitbox.CanCollide = false
		hitbox.CanTouch = true
		hitbox.CanQuery = true
		hitbox.Massless = true
		hitbox.CFrame = root.CFrame
		hitbox.Parent = character

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = hitbox
		weld.Parent = hitbox
	end

	return hitbox
end

local function setupPlayer(player)
	giveCrucifix(player)

	local function onCharacterAdded(character)
		task.defer(function()
			giveCrucifix(player)
			createKillHitbox(character)
		end)
	end

	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
end

local function setupTool(tool, player)
	if tool:GetAttribute("CrucifixSetup") then
		return
	end
	tool:SetAttribute("CrucifixSetup", true)

	local equipped = false
	local lastCheck = 0
	local hitboxConnection
	local currentKillHitbox

	local function setKillHitboxSize(size)
		local character = player.Character
		currentKillHitbox = character and character:FindFirstChild("KillHitbox")
		if currentKillHitbox then
			currentKillHitbox.Size = size
		end
	end

	local function stopHitbox()
		equipped = false
		setKillHitboxSize(KILL_HITBOX_SIZE)
		if hitboxConnection then
			hitboxConnection:Disconnect()
			hitboxConnection = nil
		end
	end

	tool.Equipped:Connect(function()
		if equipped then
			return
		end

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end

		equipped = true
		setKillHitboxSize(NARROW_KILL_HITBOX_SIZE)
		lastCheck = 0

		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = { character }
		overlapParams.MaxParts = 100

		hitboxConnection = RunService.Heartbeat:Connect(function()
			if not equipped or not tool:IsDescendantOf(player.Character or Workspace) then
				stopHitbox()
				return
			end

			local now = os.clock()
			if now - lastCheck < CHECK_INTERVAL then
				return
			end
			lastCheck = now

			character = player.Character
			root = character and character:FindFirstChild("HumanoidRootPart")
			if not root then
				stopHitbox()
				return
			end

			-- This separate query is the Crucifix hitbox. It surrounds
			-- the player while the normal KillHitbox is narrowed.
			local nearbyParts = Workspace:GetPartBoundsInBox(
				root.CFrame,
				CRUCIFIX_HITBOX_SIZE,
				overlapParams
			)

			for _, part in nearbyParts do
				local entity = findEntityModel(part)
				if entity and entity.Parent and not entity:GetAttribute("CrucifixTriggered") then
					entity:SetAttribute("CrucifixTriggered", true)
					entity:SetAttribute("CrucifixOwnerUserId", player.UserId)

					-- Other client-side effects (Moonlight appearing, the
					-- Subfloor collapse, etc.) can listen for this event.
					remote:FireAllClients(entity, player)

					print(("[Crucifix] %s triggered Moonlight's Crucifix on %s"):format(
						player.Name,
						entity.Name
					))
					return
				end
			end
		end)
	end)

	tool.Unequipped:Connect(stopHitbox)
	tool.Destroying:Connect(stopHitbox)
end

local function watchPlayerTools(player)
	local function watchContainer(container)
		for _, child in container:GetChildren() do
			if child:IsA("Tool") and child.Name == TOOL_NAME then
				setupTool(child, player)
			end
		end

		container.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and child.Name == TOOL_NAME then
				setupTool(child, player)
			end
		end)
	end

	watchContainer(player:WaitForChild("Backpack"))

	player.CharacterAdded:Connect(function(character)
		watchContainer(character)
	end)

	if player.Character then
		watchContainer(player.Character)
	end
end

Players.PlayerAdded:Connect(function(player)
	setupPlayer(player)
	watchPlayerTools(player)
end)

for _, player in Players:GetPlayers() do
	setupPlayer(player)
	watchPlayerTools(player)
end
