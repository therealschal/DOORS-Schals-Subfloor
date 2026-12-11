-- Shared settings for DOORS: Schal's Subfloor.
-- Place this ModuleScript in ReplicatedStorage/Modules.

local Config = {
	ROOM_COUNT = 8,
	ROOM_TEMPLATES_FOLDER = "RoomTemplates",
	START_ROOM_NAME = "StartRoom",
	STANDARD_ROOM_NAME = "StandardRoom",
	END_ROOM_NAME = "EndRoom",
	GENERATED_FOLDER_NAME = "GeneratedRooms",

	-- The first room is placed at this world position.
	START_POSITION = Vector3.new(0, 0, 0),

	-- Set to true while building to get extra output in the Server console.
	DEBUG = true,
}

return Config
