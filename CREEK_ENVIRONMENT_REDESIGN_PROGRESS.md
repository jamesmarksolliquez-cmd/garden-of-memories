# Creek Environment Redesign — Progress Report

Project: Garden of Memories (Godot 4.7, GDScript, flat vector SVG art style)
Started: 2026-12-14 — Phase 1 inspection; automatic execution per instructions.
Style note: the project identity is flat vector SVG (not true pixel art). All new
creek dressing therefore matches the existing palette/outlines (fence wood
`#cfa069`/`#b07a46`, stroke `#7b5330`, bridge wood `#5d3f2b`/`#b07a46`, dirt path
`#e8d8b4`/`#d3bb90`/`#c2a77a`) and uses filled shapes only (no thin AA strokes —
the historical Water Station wiggle root cause).

---

## Phase 1 — Inspection (COMPLETED, no game-code edits)

### Existing creek environment (verified in `scripts/garden/garden_game.gd`)
- **Creek**: sprite `(960,145)` z=-18, animated ripples z=-17; **full-width blocker** `1920x90` at `(960,148)` (y≈103–193) — water itself is already impossible to enter anywhere.
- **Collection**: single marker `(790,218)` (kind `creek`, reach `INTERACT_RADIUS = 74`), `CollectionPlatform` sprite (`bridge_wood.svg`, scale 0.6) at `(790,246)`, stepping stones + tufts. `_refill_at_creek()` (bucket-only, 2.5 s scoop → `GameState.collect_creek_water()`, capacity `MAX_WATER = 10`, full-bucket rejection) — no duplicate system.
- **Paths**: painted full-map texture `garden_paths.svg` (z=-20) includes river segment `(960,388)→(960,236)` and south-bank horizontal segment `(560,268)→(1170,268)` (also in `NO_SCATTER_PATHS`). The painted segment ends at the bank but does not visually "arrive" at the old (790,218) platform — the new design aligns the entrance, stairs, and collection point on x=960.
- **Water Station**: `(1085,330)`, blocker 72x22, interact radius 260, with the creek-closer exception in `_nearest_world_object` (creek wins only when the player is closer to the creek marker than to the station). Test press points: creek `(790,222)`, station `(1000,380)`.
- **Bank dressing**: reeds/pebbles on the `CreekDressing` node (y≈246–252) at x = 360, 430, 690, 1030, 1240, 1330, 1600. Bank rocks with colliders at `(340,220)`, `(675,222)`, `(1290,220)`, `(1620,225)`. Trees near bank: pear `(465,310)`, apple `(1140,290)` (trunk blocker x1127–1153, y276–296), greenhouse collision x1260–1460, y274–378.
- **Reusable assets**: `assets/environment/fences/fence_h.svg` (136×56; posts + two rails; already used for perimeter fences at scale 0.90 with 105×16 colliders), `bridge_wood.svg`, `tuft_tall/small`, `rock_small`, `garden_paths.svg` dirt palette `#e8d8b4/#d3bb90/#c2a77a`.
- **Layers**: paths z=-20, creek z=-18, ripples z=-17, vegetation (bank dressing) z=-12, props/buildings Y-sorted in `outdoor_world`.
- **Tests**: `world_overhaul_qa.gd` asserts exactly one creek point + `CollectionPlatform` present; `test_runner.gd` E-presses creek at `(790,222)` and station at `(1000,380)`.

### Implementation plan
- **Phase 2+3 (one static drawing node)**: new `scripts/creek_environment.gd` (`CreekEnvironment extends Node2D`, single `_draw()`, integer filled shapes, world coords, child of `vegetation_layer`): dirt pathway overlay on the x=960 route (bank junction → stairs top), wooden river stairs (4 wide steps, side stringers, posts + sloped rails) descending north to a plank landing at the water's edge (landing rect ≈ x902–1018, y196–230; creek blocker ends y193, so the landing is walkable), sparse rocks/tufts at the base.
- **Phase 4 (fences)**: reuse `FENCE_H_TEX` sprites (scale 0.90) along y≈246 from the west map edge to the entrance gap (x≈893) and from x≈1027 to the east edge — exactly one opening (x893–1027) aligned with stairs/path. Two long `_add_blocker` rects (18px tall) on the solid runs; the opening stays clear of blockers, landing, and the marker.
- **Phase 5 (interaction)**: move the sole creek marker `(790,218)` → `(960,218)` (on the landing), `CREEK_LABELS_HIDDEN` → `creek_960`, landmark `creek_bank` → `(960,262)`, hint text → "Fill Water Bucket at the River Stairs". `_refill_at_creek()` and all counters untouched. Update the two test press points/asserts deliberately.
- **Phase 6–7**: validate both suites after the build step and after the interaction step; grep for stale 790/CollectionPlatform refs in live code.
- **Phase 8–9**: final report + acceptance checklist in this file.

### Modified files (Phase 1)
- This report created. No game files modified.

### Backup locations
- `backups/creek_redesign_phase1_2026-12-14/` — `garden_game.gd.bak`, `world_overhaul_qa.gd.bak`, `test_runner.gd.bak` (taken before any Phase 2 edits).

### Errors discovered / fixed
- None new introduced. Pre-existing mismatch found: painted river path (x=960) does not lead to the current collection platform (x=790) — addressed by the plan above.

### Validation results
- Phase 1 is read-only; last known suite state (previous session): test_runner ALL PASSED, world_overhaul_qa failures=0.

### Remaining limitations / open questions
- Headless suites cannot judge pixels; in-game visual pass (fence line vs greenhouse roof sprite overlap, stairs readability) remains recommended at the end.
- East fence run passes north of the greenhouse (collision y274+); fence sprites sit on the vegetation layer, so the greenhouse draws over them where its art overlaps — accepted as natural layering.

### Exact next action
- Phase 2–4: create `scripts/creek_environment.gd`, instantiate it in `garden_game.gd`, add fence runs + blockers, remove the old platform dressing block; run QA suite.

---

## Phase 2 — Designated Creek Pathway (COMPLETED)
- Dirt pathway overlay drawn in `CreekEnvironment._draw_pathway()`: junction ellipse at the south-bank path (960,272) + hand-laid dirt ellipses (painted-path colours `#d3bb90`/`#e8d8b4`, edge stones `#c2a77a`) north from the garden road to the stair top. One route only, aligned with the existing painted segment; the painted texture itself was not edited (full-map repaint risk).

## Phase 3 — Wooden River Stairs (COMPLETED)
- `scripts/creek_environment.gd` (new): static single-`_draw()` node, filled shapes, integer world coords. Four wide steps (widening south), side stringers, tread highlights/shadow edges, plank seams, three railed posts per side with caps and sloped handrails, and a plank **landing** (x902–1018, y198–230) with outlined frame, water-edge beam, and corner posts. Sparse rock clusters + grass tufts at the base only. Landing is south of the creek blocker (ends y193) so it is walkable.
- Error found & fixed: Godot 4 `draw_ellipse(center, rx, ry, color, filled)` takes separate float radii (as in `water_station.gd`), not a `Vector2` — converted all 13 calls; suite then parsed clean.

## Phase 4 — Riverside Fences (COMPLETED)
- Reused existing `fence_h.svg` sprites (scale 0.90, same as perimeter fences) along y=246: west run x≈0–893, east run x≈1027–1920. **Exactly one opening** (x893–1027) centred on the stairs/path/landing.
- Collision: two `_add_blocker` rects `892x18` at y=250 (west x0–892, east x1028–1920) — solid runs impassable, opening clear. QA asserts both colliders exist by size.
- Scatter exclusions extended (stairs footprint rect + full bank strip rect) so vegetation never sprouts on the stairs/fences/landing.

## Phase 5 — Water Collection at the Landing (COMPLETED)
- Sole creek marker moved `(790,218)` → **`(960,218)`** on the landing; `CREEK_LABELS_HIDDEN` → `creek_960`; landmark `creek_bank` → `(960,262)`; hint → "E · Fill Water Bucket at the River Stairs". `_refill_at_creek()`, `collect_creek_water()`, capacities, and the station counter flow are **untouched** — same single system, full-bucket/non-bucket rejections intact (covered by suite).
- Old west platform sprite block removed (asset `bridge_wood.svg` itself preserved on disk; its preload const remains).
- Tests updated deliberately: `test_runner.gd` creek E-press `(790,222)` → `(960,224)`; `world_overhaul_qa.gd` now asserts marker position `(960,218)`, `CreekEnvironment` presence, and both fence colliders.

## Phase 6 — Polish (COMPLETED, verification pass)
- One palette everywhere (fence/bridge browns, path dirt tones, rock greys, grass greens sampled from existing assets); uniform fence scale; stairs/path/fences on the vegetation layer (z=-12, behind the player, above paths z=-20/creek z=-18 ripples); no per-frame animation added (existing creek ripples unchanged); no stretched textures (fence 0.9 uniform scale as already used at the perimeter).

## Phase 7 — Movement & Collision Verification (COMPLETED via suites)
- Real E-press at the landing `(960,224)` fills the bucket (2.5 s scoop); station pour at `(1000,380)` and can refill still pass (creek-closer exception intact); can-only and full-bucket rejections pass; beds/interiors/NPC flows unchanged.
- Geometry re-checked: opening (892–1028) contains stairs (890–1030 stringer feet at the path junction south of the fence line) and landing (902–1018); creek blocker still prevents entering water anywhere; fence blockers prevent crossing the bank except through the opening; no blocker sits on the stairs, landing, or marker.

## Phase 8 — Safety Audit (COMPLETED)
- Backups: `backups/creek_redesign_phase1_2026-12-14/` (garden_game, both tests) — taken before edits, nothing overwritten; earlier progression/riverside backups untouched.
- No scenes/assets deleted; no save-format changes; no duplicate water system; map texture untouched.
- Stale-reference sweep of live `scripts/` + `tests/`: no `790`/`CollectionPlatform`/`creek_790` functional references remain (only a historical comment and the preserved `bridge_wood` preload const).

## Phase 9 — Final Report (COMPLETED)

### Modified files
- `scripts/creek_environment.gd` (new), `scripts/garden/garden_game.gd`, `tests/test_runner.gd`, `tests/world_overhaul_qa.gd`, this report.

### Validation results
- `res://tests/test_runner.tscn` → **ALL GARDEN TESTS PASSED**.
- `res://tests/world_overhaul_qa.tscn` → **QA_DONE failures=0** (incl. new asserts: landing marker position, CreekEnvironment placed, 2 fence colliders).

### Final acceptance checklist
- [x] One designated creek access pathway exists (x=960 dirt route over the painted segment).
- [x] Path connects naturally to the main garden road/south-bank path junction.
- [x] Wooden River Stairs look professional (steps, stringers, posts, rails, landing).
- [x] Stairs connect to a functional landing platform at the water's edge.
- [x] Wooden fences follow the creek bank (straight south-bank line, existing fence asset).
- [x] Fence sections are naturally connected (overlapping 0.9-scale runs, matching perimeter style).
- [x] Exactly one intended entrance remains (x893–1027 opening; creek blocker + fence blockers elsewhere).
- [x] Entrance is not blocked by fences (blocker ends x892 / starts x1028; landing inside the gap).
- [x] Player can walk down and return safely (no blockers on stairs/landing/path; E-press suite pass).
- [x] Solid fences have proper collision (two 892×18 blockers, asserted).
- [x] Only the landing allows water collection (single marker at (960,218), asserted).
- [x] Existing water capacity is preserved (`MAX_WATER`, station capacity untouched).
- [x] Water counter updates correctly (station flow unchanged; QA counter asserts pass).
- [x] No duplicate water collection system (same `_refill_at_creek()` path).
- [x] Existing gameplay remains functional (both suites green).
- [x] No new critical errors (no SCRIPT ERROR in either run).

### Remaining limitations
- In-game visual pass still recommended: stair readability at walk speed, fence vs greenhouse-roof sprite overlap on the east run, and landing shadow over the creek's south edge. Headless suites assert structure/economy, not pixels.
- Art follows the project's flat SVG identity rather than literal pixel art, per the Phase 1 style finding.

### Exact next action
- Overhaul complete. Recommended: one in-game walk (garden road → dirt path → stairs → landing → back) to confirm the visuals.
