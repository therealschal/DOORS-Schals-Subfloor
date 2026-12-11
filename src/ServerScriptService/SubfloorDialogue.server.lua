-- Plays a short post-collapse banter scene when a player uses the scene trigger.
-- In Roblox Studio, place a BasePart named "SubfloorCollapseTrigger" at the scene location.
-- The script adds a ProximityPrompt automatically.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local REMOTE_NAME = "SubfloorDialogueEvent"
local TRIGGER_NAME = "SubfloorCollapseTrigger"

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = REMOTE_NAME
	remote.Parent = ReplicatedStorage
end

local playedFor = {}

local function setupTrigger(part)
	if not part:IsA("BasePart") or part.Name ~= TRIGGER_NAME then
		return
	end
	if part:GetAttribute("DialogueTriggerReady") then
		return
	end
	part:SetAttribute("DialogueTriggerReady", true)

	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Listen"
		prompt.ObjectText = "A strange quiet moment"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = part
	end

	prompt.Triggered:Connect(function(player)
		if playedFor[player] then
			return
		end
		playedFor[player] = true
		remote:FireClient(player, "PostCollapseBanter")
		prompt.Enabled = false
	end)
end

for _, item in Workspace:GetDescendants() do
	setupTrigger(item)
end
Workspace.DescendantAdded:Connect(setupTrigger)

Players.PlayerRemoving:Connect(function(player)
	playedFor[player] = nil
end)
