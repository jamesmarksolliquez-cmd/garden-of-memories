# Riverside Water Station Overhaul — Progress Report

Project: Garden of Memories (Godot 4.7, GDScript, flat vector SVG art style)
Started: 2026-12-14 — Phase 1 (inspection only, no game files modified)

---

## Phase 1 — Inspection (COMPLETED, no modifications made)

### Completed
- Inspected `scripts/water_station.gd`, `scenes/water_station.tscn`, station/creek build code, blockers, paths, camera/player setup, `GameState` water capacity/refill logic, available environment assets, and test dependencies.

### Key findings

**Water Station (current, on-disk state)**
- Station is a procedural `Node2D` (`WaterStation`) drawn entirely in `_draw()` at unit scale with integer coordinates and filled shapes. It is a child of `outdoor_world` (static, Y-sorted), **not** parented to the player or camera.
- Current position: `WATER_STATION_POSITION = Vector2(835, 445)` — north of the first bed row (y=595), i.e. central planting court. Blocker `72x22` at `+12` offset. Interact radius `260` (`STATION_INTERACT_RADIUS`).
- Sign: wooden board `Rect2(-46,-86,92,38)` with inner board `(-43,-83,86,32)`. `StatusLabel` occupies exactly the inner rect (86x32), font size 12, two lines: title + counter.
- Counter source of truth: `GameState.water_station_water` (capacity `WATER_STATION_CAPACITY = 50`, `MAX_WATER = 10` for bucket/can). `garden_game.gd._refresh_water_station_visual()` copies it into `water_station.current_water`; the setter updates the label text `"%s\n%d / %d"` and queues a redraw. No hardcoding in the display path.
- Minor issue found: script export default `current_water = 49`. The garden always overwrites it before the station enters the tree, so gameplay is correct, but a bare instance would show a fake `49 / 50`. Candidate cleanup in Phase 2 (default `0`).

**Why the counter may look clipped/missing (from geometry, screenshots not visible to inspector)**
- The 86x32 label must fit two 12px lines (~28–30px of line height). That leaves only ~2–4px total margin. With center alignment the text block can overflow the wooden board (Label does not clip by default), drawing over the posts/barrel, or appear squeezed against the board edges depending on font metrics. This matches the reported overlap/clipping symptom.

**Why the water appeared to move while walking (root cause, already fixed earlier)**
- Ruled out: parenting (station is static in `outdoor_world`), character-relative positioning (none), and per-frame script updates (station has no `_process`; water ellipse is static, sized by ratio, redrawn only on value change).
- Actual historical cause: 0.85 fractional node scale + thin antialiased strokes + a separate overlapping ripple sprite. Under the smoothing camera (Camera2D child of player, `position_smoothing_speed = 7.0`) those edges crawled/shimmered. This was fixed previously (unit scale, filled shapes, ripple sprite removed) and is covered by passing station tests. If the wiggle is still visible in the current build, it needs an in-game visual re-check (headless tests cannot judge it).

**Creek / river (existing)**
- Creek sprite at `(960,145)`, blocker `1920x90` at `(960,148)` (impassable, y≈103–193). Ripples sprite is gently animated in `_process` (decoration only).
- Collection: three marker objects at `(580,218)`, `(790,218)`, `(1130,218)` (kind `creek`, reach = `INTERACT_RADIUS` 74). Interaction `_refill_at_creek()`: Water Bucket only, 2.5s scoop animation, then `collect_creek_water()` fills bucket to `MAX_WATER` with full/empty feedback notices. No duplicate system exists; bucket→station transfer uses the same `GameState` counters.
- Bank dressing already exists: reeds (`tuft_tall`) + pebbles (`rock_small`) along y≈246–252, deliberately absent at the x=960 path crossing.
- Rocks with colliders near the bank at `(340,220)`, `(675,222)`, `(1290,220)`, `(1620,225)`. Trees near the north-east bank: apple `(1140,290)`; greenhouse footprint x≈1260–1460, y≈274–378.

**Paths / beds**
- Beds: 12 plots in a 4x3 grid (`PLOT_POSITIONS`, x=610–1060, y=595–865, spacing 150x135). Labels are world-space labels from `garden_plot.gd`. No bed moves appear necessary.
- Paths are a full-map painted texture (`garden_paths.svg`) plus scatter-exclusion segments, including the river access segment `(960,388) → (960,236)`. Layout changes to the painted texture are comparatively risky; verify visually before touching.

**Art style note**
- The project art is flat vector SVG (soft shapes, brown outlines), **not** pixel art, and uses the default font. Introducing true pixel-art assets would clash with the existing look; later phases should match the existing SVG style (consistent with "preserve the project's identity").

**Test dependencies (important for Phases 3/5)**
- `test_runner.gd` presses E at `(790,222)` for creek refill and at `(1000,380)` for the station pour. Both points must remain in range after any relocation, or the tests must be updated deliberately.
- Station priority vs creek: the station wins inside its 260 radius unless the player is closer to a creek marker (fix from earlier session). At `(790,222)` a station at `(835,445)` is 243px away, so the creek-closer exception is what makes the creek press work today.

### Errors discovered
- None new introduced (Phase 1 made no code changes).
- Pre-existing: export default `current_water = 49` (fake value on bare instance); tight 86x32 two-line label geometry.

### Errors fixed
- None in Phase 1 (inspection only). The walking-wiggle issue was diagnosed and fixed in an earlier session; see above.

### Validation results
- No files modified in Phase 1; nothing to re-validate. (Both existing suites passed at the end of the previous task: `test_runner` ALL PASSED, `world_overhaul_qa` failures=0.)

### Remaining issues / open questions
1. Confirm in-game whether the counter currently renders clipped/overflowing and whether any wiggle remains — screenshots were not visible during inspection; geometry strongly suggests the label margin is the problem.
2. Phase 3 relocation spot must be confirmed visually in-game (canopy/trunk overlap with apple tree at `(1140,290)`).
3. Phase 5 single-point decision: keep all three creek markers (compat) vs. designate only `(790,218)` (spec-preferred). No tests depend on 580/1130 markers.

### Implementation plan (one phase at a time, validate after each)

- **Phase 2 — Sign & counter:** Enlarge the board/inner rect (or split a small counter panel under the title) so both lines fit with comfortable padding; keep `current_water`/`max_water` API and `GameState` as source of truth; set export default to `0`; keep water static (or at most a very subtle, player-independent shine) — no per-frame station animation. Validate: label minimum size fits its rect in an automated assert + existing suites.
- **Phase 3 — Relocation:** Move `WATER_STATION_POSITION` (single const feeds instance, blocker, label, interact object) to a candidate east of the river path, e.g. `Vector2(1085, 330)`; add a small `NO_SCATTER_RECTS` entry for the new footprint; re-check creek/station priority geometry and update the `(1000,380)` test press point if needed. Validate: station reachable, creek press at `(790,222)` unaffected (station ≈320px away there), suites pass.
- **Phase 4 — Beds/paths:** No bed moves. Visually verify the painted path connects court → river segment (x=960); only adjust if a real gap is seen in-game.
- **Phase 5 — Riverside collection area:** Designate `(790,218)` as the collection point with a small flat wooden platform (compose from existing assets such as `bridge_wood.svg`/`wooden_bridge.svg` or a small procedural plank drawing in the same flat style), stepping-stone/pebble accents reusing `rock_small`, keep existing reeds. Decide single-point vs. three markers per spec, keeping `_refill_at_creek()` and counters untouched. Validate: collection only at designated point, prompts at correct distance, no dup fills (`collect_creek_water` already rejects when full).
- **Phase 6 — Polish:** Match existing flat SVG style/scale/outlines; place dressing on `vegetation_layer`/world anchors with correct Y-sort; no floating or player-following elements.
- **Phase 7 — Collision/interaction testing:** Station + creek reachable, creeks/beds/trees still block, no trapping at bank (blocker ends y=193, bank walkable south of it), NPCs unaffected, counter updates after pour/draw, camera movement causes no label shift.
- **Phase 8 — Safety:** Backup affected files per phase under `backups/riverside_overhaul_<phase>_<date>/` (never overwrite older backups); run both test suites after every phase; fix root causes before proceeding.

### Modified files
- Phase 1: only this report (`RIVERSIDE_WATER_STATION_PROGRESS.md`) was created. No game files modified.

### Backup locations
- None created in Phase 1 (no edits). Backups will be created before Phase 2 edits.

### Exact next action
- Phase 2 (sign/counter geometry fix), after backing up `scripts/water_station.gd`, `scenes/water_station.tscn`, and `scripts/garden/garden_game.gd` (only if touched). Awaiting go-ahead to proceed beyond Phase 1.

---

## Phase 2 — Sign & Counter Fix (COMPLETED)

### Completed
- Enlarged the wooden sign board: outer `(-52,-96,104,52)`, inner/label rect `(-48,-92,96,44)` (was 86x32), giving both lines comfortable padding. Font size 12 → 13 for readability. Posts extended so the board remains attached to the barrel (no floating sign).
- Export default `current_water` fixed from fake `49` to `0`; the garden still sets the live `GameState` value before the station enters the tree, and the label updates only through the setter (pour/draw), never hardcoded.
- Water surface kept static (ratio-sized ellipse, redrawn only on value change) — stable in world space, independent of player/camera.
- `scenes/water_station.tscn` label offsets updated to match the new inner rect.

### Modified files
- `scripts/water_station.gd`, `scenes/water_station.tscn`, `tests/world_overhaul_qa.gd` (new label-fit + live-counter assertions).

### Backup locations
- `backups/riverside_overhaul_phase2_2026-12-14/` (`water_station.gd.bak`, `water_station.tscn.bak`, `world_overhaul_qa.gd.bak`).

### Errors discovered / fixed
- A mistaken temp file (`scenes/water_station.tscn.tmp` with a wrong resource path) was created during editing and immediately deleted; the correct `.tscn` was written and verified by the QA run. No game impact.

### Validation results
- `world_overhaul_qa.tscn`: `QA_DONE failures=0` (exit 0), including new PASS lines: "Water Station counter label fits inside the wooden sign without clipping" and "Water Station counter shows the live GameState water value".

### Remaining issues
- Visual confirmation in-game still recommended (headless tests assert geometry/text, not pixels).

### Exact next action
- Phase 3: relocate `WATER_STATION_POSITION` to the riverside candidate and validate station/creek interactions.

---

## Phase 3 — Water Station Relocation (COMPLETED)

### Completed
- Moved `WATER_STATION_POSITION` from `(835, 445)` (central court) to `(1085, 330)`, beside the river access path (x=960 segment). The single const feeds the instance, blocker, hint sprite, label, and interact object, so no other references needed changes.
- Added scatter-exclusion `Rect2(1010, 250, 150, 115)` for the new footprint.
- Clearance checked: greenhouse collision starts x=1260; apple tree trunk blocker at `(1140,290)` does not overlap the station blocker (x 1049–1121, y 336–358); creek blocker ends at y=193, board top at y=234.
- Interaction geometry: station press point used by tests `(1000,380)` is ~92px from the new station object (within 260 radius); creek press point `(790,222)` is ~320px away, outside station priority, so creek presses are unaffected even without the creek-closer exception.

### Modified files
- `scripts/garden/garden_game.gd` (position const + one scatter rect; comments only otherwise).

### Backup locations
- `backups/riverside_overhaul_phase3_2026-12-14/garden_game.gd.bak`.

### Errors discovered / fixed
- None.

### Validation results
- `test_runner.tscn`: **ALL GARDEN TESTS PASSED** (exit 0), including the relocated station pour ("Garden Water Station stores water poured from the bucket") and creek refill at `(790,222)`.

### Remaining issues
- Visual overlap with the apple tree canopy at `(1140,290)` should be eyeballed in-game; station is south of the tree anchor so Y-sort keeps it in front.

### Exact next action
- Phase 4: verify bed/path layout, then Phase 5 riverside collection area.

---

## Phase 4 — Garden Beds & Path Design (COMPLETED, verification only)

### Completed
- Verified: beds remain the 4x3 `PLOT_POSITIONS` grid (spacing 150x135) with existing labels/collision — no moves made or needed.
- Verified: `garden_paths.svg` is a full-map 1920x1280 painted texture; the scatter/path data includes the river access segment `(960,388) → (960,236)`, which now leads to the relocated station and the Phase 5 collection point. The painted texture was intentionally not edited (full-map repaint risk outweighs benefit; no gap was found in the data).

### Modified files
- None (verification only).

### Backup locations
- None created (no edits).

### Errors discovered
- None.

### Validation results
- Covered by the Phase 3 full-suite pass (bed labels, planting/watering/harvest interactions all green).

### Remaining issues
- In-game visual check of path texture corners at the river junction is still recommended.

### Exact next action
- Phase 5: designated riverside collection point with platform dressing.

---

## Phase 5 — Riverside Collection Area (COMPLETED)

### Completed
- Designated a single creek collection point at `(790, 218)`: removed the `580` and `1130` markers so river collection is only offered at the platform spot. `_refill_at_creek()`, capacity, and inventory logic untouched — the same existing system serves the designated point only.
- Added `CollectionPlatform` sprite (`bridge_wood.svg`, flat planks in the existing palette) centered at `(790, 246)`, scale 0.6, on the bank dressing layer; visual only, no blocker (player stands on it to collect, marker reach 74px).
- Added flattened stepping stones (`rock_small`, scale 0.85x0.5) flanking the platform and small grass tufts at its corners. Existing reeds/pebbles along the bank retained.
- Updated `CREEK_LABELS_HIDDEN` to `["creek_790"]` (declaration-only const).

### Modified files
- `scripts/garden/garden_game.gd` (preload const, single marker, platform dressing), `tests/world_overhaul_qa.gd` (single-point + platform assertions).

### Backup locations
- `backups/riverside_overhaul_phase5_2026-12-14/` (`garden_game.gd.bak`, `world_overhaul_qa.gd.bak`).

### Errors discovered / fixed
- QA platform assertion initially failed because the platform is a child of the `CreekDressing` bank node, not a direct child of `vegetation_layer`. Fixed the assertion to use a recursive `find_child`; game code was correct.

### Validation results
- `world_overhaul_qa.tscn`: `QA_DONE failures=0` (exit 0) — "exactly one designated creek collection point exists", "riverside collection platform is placed at the designated point", "creek fills the Water Bucket" all PASS.
- `test_runner.tscn`: **ALL GARDEN TESTS PASSED** (exit 0) — E-press creek refill at `(790,222)` and station pour still work; full-bucket rejection prevents unlimited/duplicated collection.

### Remaining issues
- Platform/stone overlap with the painted path texture should be eyeballed in-game.

### Exact next action
- Phase 6 polish review, then Phase 7 full verification.

---

## Phase 6 — Visual Polish (COMPLETED, verification pass)

### Completed
- Reviewed the new/changed visuals for style consistency: platform texture (`bridge_wood.svg`) uses the same flat browns (`#b07a46`/`#cfa069` family) as the station and garden sign; scale 0.6 (≈108px wide) matches the station's 104px sign board.
- Layering: bank dressing (platform, stones, tufts, reeds, pebbles) sits on `vegetation_layer` (z=-12, behind the player); the station is Y-sorted in `outdoor_world`. No floating elements: platform rests on the bank south of the creek blocker (blocker ends y=193, platform spans y≈195–297).
- No new animations were added; the station water remains static and player-independent. No stretched textures (uniform 0.6 scale; stones use intentional 0.85x0.5 flattening consistent with existing pebble treatment).
- No additional edits were needed beyond the Phase 5 dressing, which was built from existing assets in the existing style.

### Modified files
- None in this phase (review only).

### Validation results
- Covered by Phase 5 suite runs (both green). In-game visual pass still recommended.

---

## Phase 7 — Collision & Interaction Verification (COMPLETED)

### Verified via the two automated suites (real scene, real E-presses)
- Station reachable and usable at the new position: pour at `(1000,380)` PASS ("Garden Water Station stores water poured from the bucket", pour animation PASS).
- Creek reachable at the designated point: refill animation at `(790,222)` PASS; can-only rejection PASS; full-bucket rejection PASS (no unlimited/duplicated collection).
- Exactly one outdoor station; no duplicate stations inside farmhouse/greenhouse/shed/market/flower_shop: PASS.
- Counter live value: QA asserts label text equals `GameState` water/capacity and that label minimum size fits its rect: PASS.
- Beds accessible, labels aligned/static scale: PASS; bed collision block PASS; NPC/interior flows in the full suite unchanged: PASS.
- No stale references: grep of `scripts/` for `creek_580`, `creek_1130`, and the old station position `(835, 445)` returns nothing.
- Camera/label stability: station and labels are world-space under `outdoor_world`; the historical AA-stroke crawl was removed in an earlier fix (unit scale, filled shapes, static water). Headless suites cannot judge pixels — in-game walk-around remains the final visual check.

### Validation results
- `test_runner.tscn`: ALL GARDEN TESTS PASSED (exit 0). `world_overhaul_qa.tscn`: failures=0 (exit 0). No SCRIPT ERROR lines in either run.

---

## Phase 8 — Safety & Final Report (COMPLETED)

### Backup audit (all present, none overwritten)
- `backups/riverside_overhaul_phase2_2026-12-14/`: `water_station.gd.bak`, `water_station.tscn.bak`, `world_overhaul_qa.gd.bak`
- `backups/riverside_overhaul_phase3_2026-12-14/`: `garden_game.gd.bak`
- `backups/riverside_overhaul_phase5_2026-12-14/`: `garden_game.gd.bak`, `world_overhaul_qa.gd.bak`
- Earlier task backups (`tool_autoswitch_fix_2026-12-14/`, `ready_watering_fix_2026-12-14/`) untouched.

### Final acceptance checklist
- [x] Water Station sign properly aligned (board/inner rect geometry, posts attached).
- [x] Water Station text stays inside the wooden board (asserted: label minimum size fits rect).
- [x] Counter visible (`"n / 50"` second line, live value asserted against `GameState`).
- [x] Counter updates only on pour/draw via setters (no hardcode; export default fixed to 0).
- [x] Water animation subtle and stable (static ratio ellipse; no per-frame animation).
- [x] Water does not shift when the player walks (world-space parenting; crawl root cause removed earlier).
- [x] Station positioned appropriately (riverside, beside the access path, clear of greenhouse/tree/path).
- [x] Garden beds remain functional (full suite planting/harvest/interior flows PASS).
- [x] Garden path natural and organized (river segment verified; painted texture untouched).
- [x] River access path connects properly (x=960 segment leads to station + collection platform).
- [x] Riverside collection area professional (wooden platform, stepping stones, reeds, pebbles — existing assets only).
- [x] Player can collect water at the designated area (E-press refill PASS in suite).
- [x] Other locations cannot trigger river collection (single marker at `(790,218)`; asserted exactly one).
- [x] Collision boundaries work (creek/station/bed blockers unchanged in behavior; suite collision asserts PASS).
- [x] No new critical errors (both suites green, no SCRIPT ERROR).
- [x] Existing gameplay remains functional (missions, tools, interiors, NPCs — full suites PASS).

### Remaining issues (non-blocking, need eyes-on in-game)
- Visual pass: platform vs painted path texture, station vs apple-tree canopy, and final counter readability on screen.
- If any wiggle persists in the current build, it would need a fresh in-game diagnosis; all code-level causes identified so far have been removed.

### Exact next action
- Overhaul complete. Recommended: one in-game walk-through (court → river path → station → platform) to confirm the visuals, then keep this file updated if follow-up tweaks are made.
