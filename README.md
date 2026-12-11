# DOORS: Schal's Subfloor

Ein Roblox-Luau-Fanprojekt und Browser-Prototyp.

## Browser-Demo

Die Datei `index.html` enthält eine kleine, eigenständige Browser-Demo mit zehn Räumen und interaktiven Türen. Sie benötigt keine externen Bibliotheken.

### GitHub Pages aktivieren

1. Öffne **Settings → Pages**.
2. Unter **Build and deployment** wähle **Deploy from a branch**.
3. Wähle den Branch **main** und den Ordner **/(root)**.
4. Speichere. Nach dem Veröffentlichen zeigt GitHub dort die Website-Adresse an.

**Hinweis zur Sichtbarkeit:** Bei einem privaten Repository hängt GitHub Pages davon ab, welchen GitHub-Plan du hast. Stelle das Repository nicht öffentlich, nur um die Demo zu testen, ohne vorher zu überlegen, ob du den Code öffentlich teilen möchtest.

## Seek-Chase-Browser-Test

Die Datei `seek-chase.html` enthält einen kleinen, spielbaren Seek-Chase-Test mit sechs Hindernissen, drei Versuchen und Moonlight-Hinweisen. Steuerung über die Bildschirmknöpfe oder Pfeiltasten/WASD. Öffne die Datei lokal im Browser oder hoste sie später über einen geeigneten statischen Webhost.

## Roblox-Luau-Prototyp

Die Dateien unter `src/` sind für Roblox Studio gedacht. Die Browser-Demo ist davon getrennt und bildet nur eine kleine Vorschau der Idee ab.

## Projektstruktur

```
index.html
src/
  ReplicatedStorage/
    Modules/
      Config.lua
      EntityConfig.lua
  ServerScriptService/
    RoomGenerator.server.lua
    DoorController.server.lua
docs/
  LORE.md
  ROADMAP.md
default.project.json
```

Fanprojekt; nicht offiziell mit LSPLASH oder Roblox verbunden. Verwende nur Assets, für die du die nötigen Rechte hast.
