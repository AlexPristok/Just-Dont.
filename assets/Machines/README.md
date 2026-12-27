# Caution Works control pair

**CW 01 · interlock.** A spring-loaded red mushroom switch scaled for the size of an avatar's hand and the sight line from the entrance. A heavy bolted foot, luminous separator, finned motor, diagonal safety band and polished retaining ring make the control look expensive to press. Keep the crown clear of lettering. The existing server owns the change from red enamel to yellow light.

**CW 02 · recovery.** An upright service terminal with a rounded instrument case, recessed black screen, mint RESET legend, pilot lamp and a wide return key. Turn the face toward both the aisle and the interlock. Keep the operating instructions legible in emergency lighting.

Both machines use the same cream enamel, petrol steel, amber trim, rubber seals and machined metal fasteners. One Blender unit equals one stud. The Blender file displays the pair side by side for review. In the chamber they stand on Y = -3.5 at X/Z (0, -8) and (18, 10).

![Blender geometry review with simulated screen lettering](Geometry.png)

## Rebuild

Run from the project root using Blender in a new background process.

```powershell
& "C:\Program Files (x86)\Steam\steamapps\common\Blender\blender.exe" --background --factory-startup --python-exit-code 1 --python tools/blender_controls.py
```

Edit the generator to change the dimensions or palette. The command regenerates `assets/Machines/Controls.blend` and `src/server/ControlParts.lua`. Keep any manual studies in a separate file. The exporter reads transforms and material assignments from Blender objects. Roblox uses native cylinders and blocks, so the game needs no mesh IDs, UV textures, uploads or Blender installation. Screen typography is added in Studio by `ControlArt.Build(room, button, reset)` after prompt creation. Only the main solid shapes collide.

Append `-- --preview` to update the Blender render. Its review camera, lights and text stay outside the saved geometry and exported layout. Check the final SurfaceGui lettering and the button's yellow anomaly state in Studio.
