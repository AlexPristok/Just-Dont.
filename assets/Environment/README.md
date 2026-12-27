# Caution Works · North basin

Design brief for the view from Chamber 01. Let players spot the facility's transport route and a second research station across a glacial lake. Keep the brightest orange on the suspended cabin. Cool slopes, pine silhouettes and a few broken strips of reflected sky should frame the button without competing with its warning.

| Asset | Art and scale | Source |
| --- | --- | --- |
| Basin and ice fields | Turquoise water at Y = −12. Stagger the three ridgelines so snow catches the light above the blue shaded slopes. | [AlpineVista](../../src/server/AlpineVista.lua) |
| Pine islands | Group evergreens by height. Keep the tallest crowns to the sides of the cable route. | Same module |
| Cable car | Suspended orange cabin with wraparound glazing, a cream roof and a yellow belt. Frame it in the left window from spawn. | Same module |
| Weather station | Drum-shaped instrument room and white radome on the island in the right window. | Same module |

The source is a fixed composition of native Roblox parts, in studs. Call `AlpineVista.Build(room)` once when constructing the room. The model belongs to the room and shares its lifetime. These static decorations use no external asset IDs, imported textures, physical constraints or per-frame updates.

For visual review, face north (−Z) from (0, 5, 24), then approach both side windows. Check the cable attachments, snow edges, waterline and skyline at low and high graphics quality. Check from the menu camera too. The scene relies on the room's lighting and atmosphere.
