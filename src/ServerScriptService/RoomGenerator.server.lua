-- Generates a straight route from room models stored in ServerStorage.
-- Each template Model must contain BaseParts named Entrance and Exit.

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Config"))

local templates = ServerStorage:WaitForChild(Config.ROOM_TEMPLATES_FOLDER)
local generated = Workspace:FindFirstChild(Config.GENERATED_FOLDER_NAME)

if generated then
	generated:Destroy()
end

generated = Instance.new("Folder")
generated.Name = Config.GENERATED_FOLDER_NAME
generated.Parent = Workspace

local function getMarker(room, markerName)
	local marker = room:FindFirstChild(markerName, true)
	if not marker or not marker:IsA("BasePart") then
		error(("Room template %q needs a BasePart named %q"):format(room.Name, markerName))
	end
	return marker
end

local function cloneTemplate(templateName)
	local template = templates:FindFirstChild(templateName)
	if not template or not template:IsA("Model") then
		error(("Missing room Model %q in ServerStorage/%s"):format(
			templateName,
			Config.ROOM_TEMPLATES_FOLDER
		))
	end

	local room = template:Clone()
	room.Parent = generated
	return room
end

local function alignEntrance(room, targetCFrame)
	local entrance = getMarker(room, "Entrance")
	-- Move the whole model so its Entrance marker matches the previous Exit.
	local modelPivot = room:GetPivot()
	local transform = targetCFrame * entrance.CFrame:Inverse()
	room:PivotTo(transform * modelPivot)
end

local startRoom = cloneTemplate(Config.START_ROOM_NAME)
startRoom:PivotTo(CFrame.new(Config.START_POSITION))

local previousExit = getMarker(startRoom, "Exit")

for roomNumber = 1, Config.ROOM_COUNT do
	local room = cloneTemplate(Config.STANDARD_ROOM_NAME)
	alignEntrance(room, previousExit.CFrame)
	previousExit = getMarker(room, "Exit")

	if Config.DEBUG then
		print(("[Subfloor] Generated room %d: %s"):format(roomNumber, room.Name))
	end
end

local endRoom = cloneTemplate(Config.END_ROOM_NAME)
alignEntrance(endRoom, previousExit.CFrame)

print(("[Subfloor] Route ready: start + %d rooms + end."):format(Config.ROOM_COUNT))
