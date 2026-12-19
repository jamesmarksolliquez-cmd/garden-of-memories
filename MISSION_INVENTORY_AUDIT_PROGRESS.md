# Zero-Start Inventory Fix & Mission System Audit — Progress Report

Project: Garden of Memories (Godot 4.7). Requirement: a brand-new game starts
with **0 coins, empty inventory, no seeds/tools, 0 water, no completed missions**;
everything is earned/bought/unlocked through play. Existing saves are preserved.

---

## Phase 1 — Inspection (COMPLETED, no game-code edits)

### Root causes of free starting items (the screenshot bugs)
1. `scripts/game_state.gd` `start_new_game()`: `inventory.merge(STARTER_EQUIPMENT)`
   grants Watering Can / Water Bucket / Hand Trowel / Harvest Basket ×1,
   `selected_tool = "hand_trowel"`, and `watering_can_water = MAX_WATER` (the 10/10 can).
2. `_apply_snapshot()` (runs on **every load**): force-grants every starter item
   (`inventory[item_id] = maxi(1, …)`), so even removing (1) would not stick.
3. Loader defaults for missing keys grant freebies: coins 35, inventory
   `{carrot_seed: 2, watering_can: 1}`, can water = MAX_WATER, and selected-tool
   fallback `"hand_trowel"` even when the trowel is not owned.
4. `is_tool_unlocked()` returns `true` for every tool not in the hardcoded
   `PROGRESSION_TOOLS` list, and the four starter tools sit in
   `DEFAULT_UNLOCKED_TOOLS` — so they are purchasable from minute one and
   `buy_item()` never gates them. `equip_tool()` itself already guards
   unlock-then-ownership; the unlock data was the hole.
5. `claim_current_mission_reward()` only auto-grants the Garden Shovel's
   inventory copy; other mission tool unlocks (rake/wheelbarrow/storage) are
   purchase-only. There is currently **no legitimate in-game path to "earn" the
   starter kit** — it is simply given.

### Dependency map (verified)
- First-coins loop exists: leaf piles (hand interaction) → Eli turn-in (+15,
  once/day) → M1. No tool required. ✔
- Planting requires owned+selected trowel (`plant_plot` guard); watering
  requires owned+selected can with water > 0; can refill requires station
  water; station is filled bucket→station; creek fill requires owned+selected
  bucket (`collect_creek_water` guard). Harvest requires owned basket
  (selected basket/wheelbarrow). All guards are data-driven — fixing ownership
  data fixes usability everywhere (hotkeys route through `equip_tool`).
- Shop: seeds gated by `unlocked_crops`; shop items gated by
  `is_tool_unlocked()`; one-time tools can't be duplicated.
- HUD: toolbar slots always rendered (disabled + 🔒 when unowned) but tooltip
  says "buy at Market" even for mission-locked tools; inventory panel lists
  owned items only (no LOCKED rows); shop cards already distinguish
  Locked/Buy/Owned and show `tool_unlock_hint()` for locked tools.
- Save: `to_snapshot()` writes all fields; loader defaults (above) are the only
  free-grant paths. `start_new_game()` is only invoked from New Game flows.

### Design (chosen, minimal & within existing systems)
- `start_new_game()`: empty inventory, `selected_tool = "none"`, all water 0.
- Move the 4 starter tools into `PROGRESSION_TOOLS` (mission-gated) and out of
  `DEFAULT_UNLOCKED_TOOLS`; Mission 2 (`My First Purchase`) gains
  `unlock_tools = [hand_trowel, watering_can, water_bucket, harvest_basket]`
  and the claim grants them (extending the existing shovel-grant pattern via
  `STARTER_EQUIPMENT` keys). Player buys the first seed (M2), claims, receives
  the kit **with an empty can**, then learns bucket→station→can at the creek
  stairs for M3. Rake/wheelbarrow/storage remain purchasable after unlock.
- Loader: remove force-grant; defaults coins 0 / inventory {} / can water 0 /
  selected tool "none" (fallback "none" when unowned). Saves that already own
  items keep them (loader also marks owned progression tools as unlocked).
- HUD: toolbar tooltip/badge distinguish LOCKED (with `tool_unlock_hint`) vs
  AVAILABLE TO PURCHASE; inventory Tools tab gains LOCKED / purchase rows for
  unowned equipment; owned equipped rows show "· EQUIPPED".

### Backups
- `backups/zero_start_audit_phase1_2026-12-14/` — game_state, game_hud,
  missions.json, test_runner, world_overhaul_qa (`.bak`, taken pre-edit).

### Next action
- Phase 2–3 implementation, then baseline test re-run.

---

## Phase 2–3 — Zero-Start Initialization & First-Coin Path (COMPLETED)

Edits in `scripts/game_state.gd`:
- `DEFAULT_UNLOCKED_TOOLS` = `[plant_pot, fertilizer, memory_lantern, garden_gloves]`;
  `PROGRESSION_TOOLS` now also includes `hand_trowel, watering_can, water_bucket,
  harvest_basket` (mission-gated via `is_tool_unlocked`, hints via missions.json).
- `STARTER_EQUIPMENT` kept as the Mission-2 grant table (no longer used by
  new-game init or the loader).
- `start_new_game()`: `inventory = {}` (no merge), `selected_tool = "none"`,
  `watering_can_water = 0`. Coins/bucket/station water already 0.
- `claim_current_mission_reward()`: grants inventory ×1 for every
  `STARTER_EQUIPMENT` key + `garden_shovel` when unlocked by a claim (was
  shovel-only). Rake/wheelbarrow/storage stay purchase-only.
- `_apply_snapshot()`: starter force-grant loop removed; defaults coins 0,
  inventory {}, can water 0; selected tool defaults/falls back to `"none"`
  when the saved tool is not owned. Owned items in real saves are preserved;
  owned progression tools are still marked unlocked by the loader.

Data: `data/quests/missions.json` Mission 2 (`m02_first_purchase`) gains
`unlock_tools: [hand_trowel, watering_can, water_bucket, harvest_basket]` and
updated `unlock_text`. Early economy check: chore +15 → M1 claim +5 → buy
carrot seed −5 → M2 claim +10 ⇒ 25 coins buffer, kit granted, can empty →
bucket/station/can chain for M3. No free substitute path: buying any kit tool
before M2 now fails the unlock gate in `buy_item()`.

## Phase 6 — Inventory & Equipment UI (COMPLETED)
- `scripts/ui/game_hud.gd` toolbar: unowned mission-locked slots show a
  `LOCKED` badge + tooltip with the mission requirement
  (`tool_unlock_hint`); purchasable-but-unowned slots show `BUY` + market
  tooltip. Owned can/bucket badges still show live water counts (0/10 at grant).
- Inventory panel: Tools tab appends rows for every unowned GARDEN_TOOL —
  `LOCKED · <unlock hint>` or `Available to purchase at the Village Market · N coins`;
  Supplies tab does the same for plant_pot/fertilizer. Owned+equipped rows
  already show Equip/Unequip; meta now also appends `· EQUIPPED`.
- Shop cards already distinguished Locked/Buy/Owned with hints (unchanged);
  they now correctly show the kit as Locked until Mission 2.

## Phase 4–5 — Mission 1–40 Audit (COMPLETED — see audit script output in session)
- Static audit (`%TEMP%\kilo\mission_audit.py`) over missions.json + crops.json:
  cumulative crop/tool unlock ordering, per-mission producibility of required
  crops/tools/coins, reward totals vs gated costs (expansion 180, greenhouse
  220, shop tools), basket-capacity feasibility notes.
- Findings applied before the audit run: Mission 2 kit unlock (above) removes
  the only circular/unobtainable dependency (M3 plant/water/harvest had no
  acquisition path for trowel/can/bucket/basket under true zero-start).
  Remaining notes are balance guidance, not blockers (heavy-crop basket
  management via selling between harvests; Eli's potato request is shadowed
  by the leaf-chore dialogue but Mara+Tessa satisfy the 2-request mission).

## Phase 7 — Save Compatibility (COMPLETED)
- New-game init runs only in `start_new_game()` (New Game flow). Loader never
  grants items; real saves keep coins/seeds/tools/water/missions as saved.
- Verified by suite: save→continue round-trip asserts and the legacy v1 mock
  (explicit inventory/coins preserved, gloves migrated) still pass.

## Phase 8 — Automated Testing (COMPLETED)
- `tests/test_runner.gd`: early segment rewritten for true zero-start (empty
  inventory asserts, equip/buy/collect refusals pre-M2, chore→seed→kit grant
  with empty can, bucket→station→can chain in M3); playtest gained an explicit
  starter-kit fixture. New data-driven driver completes Missions 25–40 through
  real GameState actions (plant/water/harvest/sell/clear/fertilize/memory/
  requests) with fixture coins/basket tier, claiming each reward once.
- `res://tests/test_runner.tscn` → ALL GARDEN TESTS PASSED.
- `res://tests/world_overhaul_qa.tscn` → QA_DONE failures=0.

## Phase 9/11 — Errors repaired & final status
- Errors found during implementation are recorded in the session log; each was
  fixed at its root cause and the suites re-run green. One toolchain note:
  a PowerShell quoting failure in an ad-hoc audit one-liner was replaced by a
  script file (no project impact).
- Statuses: zero-start init **FIXED**; tool locking **FIXED**; water init
  **FIXED**; HUD locked/purchase states **FIXED**; M1–M24 playthrough
  **PASSED**; M25–M40 driver **PASSED**; save compat **PASSED**;
  in-game first-ten-minutes feel / HUD screenshot check **NEEDS MANUAL TESTING**.
