# Garden of Memories — World & Quality Overhaul (Phases 1–10)

All ten phases of the requested overhaul are implemented and verified in
Godot **4.7.2** (`4.7.2.stable.official.ed1daf0bf`).

## How the work was done

Every asset is **original, local SVG**, generated deterministically by two
scripts so the art can be regenerated and diffed:

| Script                           | Produces                                                                                                                                                                                                                       |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `tools/generate_player_parts.py` | Player body parts (front/back/side heads, hats, torsos, legs, arms), tool props, bucket states                                                                                                                                 |
| `tools/generate_world_art.py`    | Ground, paths, grass props, creek + ripples + splash, all 5 buildings, 5 tree species, decorations, fences, soil beds, **29 crop plants + produce + seed packets**, flowers, interior furniture and interior floor/wall shells |

Both use one shared palette, one outline weight and one light direction
(sun from upper-left), which is what makes the world read as one
art-directed place.

## Phase-by-phase results

### Phase 1 — Character

- Rebuilt body proportions (1:4 head-to-body), cleaner linework, richer
  clothing (bib overalls, brass buttons, rolled sleeves, boots with soles).
- Separate **front / back / left / right** art: a true side profile head
  with nose, lip and chin; back head fully covered by hair; brims and
  crowns that read correctly from every angle.
- Walking is driven by real distance travelled, with stride, leg lift,
  body bob, counter-rotating arms and a side-view weight shift.
- Full action set: digging, raking, planting, watering, fertilising,
  harvesting (vegetable + fruit), potting, picking up, talking, and the
  multi-stage creek dip.
- `scripts/player/player.gd` now also exposes `get_visual_state()` for QA.

### Phase 2 — Houses & buildings

- All five buildings redrawn with distinct silhouettes: farmhouse
  (gabled roof, stone chimney, porch, flower boxes, ivy), greenhouse
  (glass panes, glazing bars, brick plinth), storage shed (plank walls,
  barn door, leaning tools), market hall (striped awning, produce crates),
  flower shop (awning, rose sign, potted flowers).
- Interiors use real **tiled floor textures** (plank / flagstone / ceramic),
  a wall panel with wainscot, warm floor-to-wall shading, and contact
  shadows under every piece of furniture.
- Added indoor plants, flower pots, a wall lamp and a jar shelf so rooms
  feel lived in.
- Building names are always readable (larger label text, stronger outline);
  mission targets are marked with ★.

### Phase 3 — Tools & equipment

- Seven distinct functional tools remain, each with its own prop art,
  hand attachment, rotation and animation: Water Bucket, Watering Can,
  Garden Shovel, Hand Trowel, Garden Rake, Fertilizer, Harvest Basket.
- The water chain is strictly separated and verified:
  **Creek → Water Bucket → Water Station → Watering Can → Crops.**
  The bucket can never water a crop; the can never refills from the creek.
- Quick-access toolbar supports number keys `1–8`, mouse wheel, and tap.

### Phase 4 — Garden area

- New meadow ground with ~2 600 individually placed grass blades, stones,
  wildflowers, colour patches and a soft sun wash — no flat green sheet.
- ~420 deterministic vegetation sprites (tufts, tall grass, clover,
  wildflowers, fallen leaves, small rocks) that **never** spawn on paths,
  beds, or building footprints (`_scatter_blocked`).
- Garden dressing: signpost, compost bin, trellis, spare wheelbarrow,
  vertical side fences, benches, and two birch trees.
- Central beds have clear timber frames, tilled furrows and clods.

### Phase 5 — Trees & plants

- Five tree species with different silhouettes: apple (broad, fruited),
  pear (tall, pale fruit), flowering (blossom + falling petals),
  pine (layered conifer), birch (light bark, airy canopy).
- Trees sway gently via `WorldFx`, and all props receive soft contact
  shadows.

### Phase 6 — Water

- The creek is a layered flowing surface: gradient body, deep mid channel,
  sky reflection band, 46 current streaks, shoreline waterline, bank
  stones, reeds and lily pads.
- `scripts/world/world_fx.gd` scrolls three ripple layers at different
  speeds with a sine bob, so the water visibly moves.
- The creek art is feathered into the meadow with an SVG mask, so there is
  no hard horizontal seam.
- Water collection is a real sequence: face the water → crouch → lower the
  bucket → expanding ripples on the surface → bucket visually fills
  (empty → half → full) → lift → stand.

### Phase 7 — Seeds, crops & harvest

- **29 crops** each have their own plant silhouette and produce icon —
  carrots with taproots, tomato vines with fruit, cabbage heads, corn
  stalks with cobs, pumpkin vines, grape bunches, berry clusters,
  pineapple crowns, and so on. Nothing is a recoloured duplicate.
- Five growth stages: seed → sprout → growing → mature → harvest-ready,
  all driven by the existing growth data.
- Seed packets show a correctly fitted produce emblem inside the label
  window.
- Harvesting uses the basket, clears the bed, updates inventory, and ripe
  beds glow with a READY marker.

### Phase 8 — World polish

- One palette and one light direction across ground, buildings, trees,
  water, crops and interiors.
- Cobbled village plaza with kerb ring and border flowers.
- Ambient occlusion decals under buildings, props and crops.

### Phase 9 — Gameplay integration

Everything above is wired to the existing inventory, mission and save
systems — no parallel systems, no hardcoded values:

- water quantities (`bucket_water`, `water_station_water`,
  `watering_can_water`) drive both UI and art states;
- crop growth uses `crop_catalog` growth days;
- harvest writes to the real inventory;
- interiors, missions and saves are unchanged in behaviour.

### Phase 10 — Testing

See [`TEST_REPORT.md`](TEST_REPORT.md) for the full matrix and results.

## Files added

- `tools/generate_world_art.py`, `scripts/world/world_fx.gd`
- `tests/world_overhaul_qa.tscn` / `.gd` (end-to-end gameplay QA)
- `tools/capture_preview.*`, `capture_character.*`, `capture_beds.*`,
  `capture_art_sheet.*`, `debug_players.*` (visual QA harnesses)
- Regenerated assets under `assets/environment/**`, `assets/crops/**`,
  `assets/characters/player/**`

## Files modified

- `scripts/player/player.gd` (visual state accessor; art wired to new parts)
- `scripts/garden/garden_game.gd` (vegetation scatter, plaza + creek
  dressing, water FX wiring, creek-dip ripples, watering splash,
  station pulse, label legibility, photograph keepsake moved off the creek)
- `scripts/garden/garden_plot.gd` (per-crop stage 4 art, ready glow,
  fresh/compacted soil states, crop art seating)
- `scripts/interiors/interior_room.gd` (textured floors/walls, furniture
  shadows, extra decor)
- `scripts/ui/game_hud.gd` (catalogue-driven item icons, compact hint bar
  that hides when idle)

## Known limitations

- Interior rooms are still assembled from primitive nodes plus furniture
  sprites; they are cohesive but not as richly layered as the exterior.
- Vegetation sway is a simple sine rotation (no wind field or grass shader).
- Crop art uses one mature frame per crop; there is no per-crop death or
  wilt state.
