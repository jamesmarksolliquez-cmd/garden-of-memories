# QA Report — World & Quality Overhaul

**Engine:** Godot 4.7.2 (`4.7.2.stable.official.ed1daf0bf`)
**Binary used:** `Godot_v4.7.2-stable_win64_console.exe`

## 1. Automated suites (executed)

### Existing gameplay suite

```
godot --headless --path . res://tests/test_runner.tscn
```

**Result: `ALL GARDEN TESTS PASSED`** (exit code 0)
Covers: new-game state, inventory rules, all 40 missions, festival
milestone, display modes, UI smoke, market/inventory tabs, tool buying and
equipping, save persistence, the full creek→bucket→barrel→can chain, crop
planting/watering/growth/harvest, and interiors.

### Overhaul end-to-end QA (new)

```
godot --headless --path . res://tests/world_overhaul_qa.tscn
```

**Result: `QA_DONE failures=0`** (exit code 0)

| Area            | Assertions verified                                                                                                                                                             |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Character       | facing down/up/left/right resolves to front/back/left/right; left-walk mirrors the whole rig (`rig_scale_x < 0`)                                                                |
| Water chain     | creek fills bucket to capacity; bucket pours into the station; station stores the full load; bucket empties; can draws only what it needs; watering consumes exactly one charge |
| Tool separation | Water Bucket cannot water a bed; Watering Can can                                                                                                                               |
| Crops           | seeds plant into a prepared bed; crop survives the day cycle; reaches harvest maturity; harvest adds to the real inventory exactly once; bed is cleared afterwards              |
| Buildings       | all 5 interiors load and expose interactive furniture; exiting returns to the garden                                                                                            |
| Vegetation      | scatter is blocked on paths and beds, still populates open meadow; vegetation layer has 100+ nodes                                                                              |
| Water FX        | animated surface exists with 3+ scrolling layers                                                                                                                                |

### Real game launch

```
godot --path . --quit-after 300
```

**Result: exit 0, zero `ERROR` / `SCRIPT ERROR` lines.** The game was run
with a window, not only headless.

## 2. Visual verification (screenshots reviewed)

Captured with the dev harnesses and inspected frame by frame:

- `documentation/screenshots_preview/garden_*` — meadow, beds close-up,
  farmhouse courtyard, creek, creek bank, plaza, south lane
- `documentation/screenshots_preview/char/` — front/back/left/right,
  walk poses, all nine action poses, all seven held tools
- `documentation/screenshots_preview/*_interior.png` — all five interiors
- `documentation/art_sheet/` — seeds, produce, stages, trees, buildings,
  interiors, grass, decorations
- `documentation/art_sheet/beds_ripe.png` / `beds_growing.png` —
  in-game crop stages

## 3. Defects found and fixed during QA

| #   | Defect                                                          | Fix                                                                    |
| --- | --------------------------------------------------------------- | ---------------------------------------------------------------------- |
| 1   | `plot` uses `str` / `const Dictionary` misuse → parser error    | corrected types and moved the cache to a `var`                         |
| 2   | Creek strip left hard horizontal seams on the meadow            | SVG mask feathers the strip into the grass                             |
| 3   | Path ring read as a hard rectangular circuit                    | softened path geometry, blurred grass transition, narrower centre wear |
| 4   | Sun vignette drew a dark arc across the meadow                  | vignette re-tuned to fade to transparent                               |
| 5   | Interior floors tiled as "brick" (per-tile vignette + row gaps) | seamless plank tile; dedicated flagstone and ceramic tiles             |
| 6   | Seed packets showed a cropped/offset emblem                     | emblem scaled and centred inside the label window                      |
| 7   | Crop art floated above the bed frame                            | crop seating offsets retuned per stage                                 |
| 8   | Empty interaction panel sat in the screen corner                | compact bottom hint bar that hides when idle                           |
| 9   | "Faded Photograph" keepsake spawned inside the creek            | moved to the north path bank                                           |
| 10  | Plaza dressing drew stray cobble lines over paths               | replaced with a single paved disc node at vegetation depth             |
| 11  | Stale `.import` textures masked new art                         | reimport of affected asset folders                                     |

## 4. Regression status

- Mission flow, saves (`SAVE_VERSION = 2`), inventory, shop, cook, wardrobe,
  storage and display settings behave exactly as before.
- No scene, script or asset was deleted; all new art is additive.

## 5. How to re-run everything

```powershell
python tools/generate_player_parts.py      # character + tool art
python tools/generate_world_art.py         # world, crops, interiors art
godot --headless --path . --import
godot --headless --path . res://tests/test_runner.tscn
godot --headless --path . res://tests/world_overhaul_qa.tscn
godot --path . res://tools/capture_preview.tscn      # screenshots
godot --path . res://tools/capture_art_sheet.tscn    # art sheets
```
