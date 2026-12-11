-- Adds a ProximityPrompt to every BasePart named Door.
-- Interacting makes the door passable. This is a simple prototype.

local Workspace = game:GetService("Workspace")

local connectedDoors = {}

local function setupDoor(door)
	if not door:IsA("BasePart") or door.Name ~= "Door" or connectedDoors[door] then
		return
	end

	connectedDoors[door] = true
	door:SetAttribute("IsOpen", false)

	local prompt = door:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Open"
		prompt.ObjectText = "Door"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = door
	end

	prompt.Triggered:Connect(function()
		if door:GetAttribute("IsOpen") then
			return
		end

		door:SetAttribute("IsOpen", true)
		door.CanCollide = false
		door.Transparency = math.max(door.Transparency, 0.5)
		prompt.Enabled = false
	end)
end

-- Connect existing doors and doors added later by the room generator.
for _, descendant in Workspace:GetDescendants() do
	setupDoor(descendant)
end

Workspace.DescendantAdded:Connect(setupDoor)
