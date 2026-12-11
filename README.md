# DOORS: Schal's Subfloor

An original Roblox fan-game prototype built with **Luau**. This repository contains the code and setup documentation; Roblox models, animations, and sounds are added in Roblox Studio.

> Fan project, not affiliated with or endorsed by LSPLASH or Roblox. Do not use official game assets, music, or characters without permission.

## Current prototype

- Configurable room generation from templates in `ServerStorage`.
- Basic proximity-prompt doors that open when interacted with.
- A clean place to add original entities, Lights, and later areas such as the Mines and Castle.

## Roblox Studio setup

1. Create a new Roblox experience and open it in Roblox Studio.
2. In **ReplicatedStorage**, create a folder named `Modules`.
3. Put `Config.lua` and `EntityConfig.lua` from this repository into that folder as **ModuleScripts**.
4. In **ServerScriptService**, create a Script named `RoomGenerator` and paste in `src/ServerScriptService/RoomGenerator.server.lua`.
5. In **ServerScriptService**, create another Script named `DoorController` and paste in `src/ServerScriptService/DoorController.server.lua`.
6. In **ServerStorage**, create a folder named `RoomTemplates`.
7. Add three **Model** templates inside it:
   - `StartRoom`
   - `StandardRoom`
   - `EndRoom`
8. Each room model needs two anchored BaseParts named `Entrance` and `Exit`. These are alignment markers; make them transparent and non-collidable.
9. A room can also contain a BasePart named `Door`. The script adds a ProximityPrompt automatically.
10. Press **Play** to test the generated route.

### Room template tips

- Make sure `Entrance` and `Exit` are positioned at the points where rooms should connect.
- Keep the marker parts inside their room model.
- The first version uses a simple straight route. Branches, keys, locks, and room numbering can come later.

## Project structure

```
src/
  ReplicatedStorage/
    Modules/
      Config.lua
      EntityConfig.lua
  ServerScriptService/
    RoomGenerator.server.lua
    DoorController.server.lua
docs/
  ROADMAP.md
  LORE.md
default.project.json
```

## Lore direction

Schal is the Architect and a dark-blue healing Light. Moonlight is a motherly Light. The intended route is **Subfloor → Mines → Castle**. These are original fan-project concepts; the actual story, models, and names should be developed carefully and respectfully.

## Development

Start with the room-generation prototype, test it in Studio, then add one feature at a time. Keep scripts readable and test changes in a separate place before publishing.
