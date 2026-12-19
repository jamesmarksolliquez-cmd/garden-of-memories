# Garden Progression Overhaul — Progress Report

Project: Garden of Memories (Godot 4.7, GDScript)
Started: 2026-12-14 — Phase 1 inspection completed; automatic execution per Phase 14 rules.
Rules: small stages, backup before editing, validate after each stage, never reset existing saves, never overwrite old backups.

---

## Phase 1 — Inspection (COMPLETED)

### Architecture findings (actual project, verified in code/data)
- **Missions**: `data/quests/missions.json` — 40 missions, multi-objective engine (`record_event`, `_target_matches`, `_sync_state_milestones_for_active_mission`), claim grants coins/XP + `unlock_crops`/`unlock_tools` (shovel also granted to inventory), chapter advance from next mission's `chapter` field. Story data `data/quests/story_chapters.json` has exactly **8 chapters** (0–7) with memories; current missions use chapter values 0–12 (values >7 reference no story chapter). Supported objective events: plant, water, harvest, sell, sell_coins, obtain_seed (any seed via `add_item`→`record_event`; sync special-cases carrot), clear_weeds, visit_building, talk (unique_villager), villager_request, refill_creek, fertilize, explore, collect_memory, place_decoration, expand_garden, restore_greenhouse, festival.
- **Economy**: coins in `GameState`; `SHOP_ITEMS` const (tools/supplies) + crop `seed_cost`/`sell_price` in `crops.json` (29 crops; carrot seed 5 / sell 11). `buy_item` gates seeds by `unlocked_crops` and tools by `is_tool_unlocked`; `sell_item` records sell + sell_coins events. Market is a physical interior (existing).
- **Start state today**: `STARTING_COINS = 25`, `start_new_game()` grants `carrot_seed x3` + STARTER_EQUIPMENT (watering_can, water_bucket, hand_trowel, harvest_basket), `unlocked_crops=["carrot"]`, can pre-filled. `DEFAULT_UNLOCKED_TOOLS` includes plant_pot/fertilizer access; `PROGRESSION_TOOLS = [garden_shovel, garden_rake, wheelbarrow, garden_storage_box]` gated by `unlocked_tools`.
- **Planting**: `plant_plot` requires hand_trowel + prepared bed + owned seed + unlocked crop; stores plot dict (crop/growth/watered/prepared/potted/growth_days). `place_plant_pot` consumes a plant_pot item, sets `potted=true` (requires prepared, empty). Potted currently has **no gameplay difference** (same growth/yield).
- **Harvest**: `harvest_plot` yields exactly 1 item, requires basket/wheelbarrow equipped + owned, ready check uses catalog `growth_days`. **No capacity limit exists.** Wheelbarrow (`_harvest_with_wheelbarrow`) gathers ripe crops in radius; wheelbarrow unlocks at old m16 + market purchase (140).
- **Tools**: toolbar slots, `equip_tool` checks ownership only (not unlock state directly; ownership is gatekept by purchase/grant). Selected tool is preserved after actions (fixed earlier session).
- **NPCs**: rowan, tessa, eli (1135,438), mara. `_talk_to_npc` has per-NPC request flows gated at `mission_index >= 7`. Eli (farmer) is the natural chore giver.
- **HUD**: quest box shows mission number/title/objective lines + claim button; coins/day top labels; inventory panel with status label; shop locked detail currently generic ("complete missions to unlock").
- **Saves**: single snapshot dict (`to_snapshot`/`_apply_snapshot`) with `.get` defaults per field — backward compatible pattern. Mission progress is **index-based** (`mission_index` + per-index progress arrays); `claimed_missions` stores ids. **Therefore mission ids/order per index must be preserved** to avoid corrupting existing progress; I will rewrite titles/objectives/rewards in place at the same indices with the same ids.

### Reuse plan (no duplicate systems)
- Zero-start: change `STARTING_COINS` → 0 and `start_new_game` inventory → starter equipment only (essential kit: trowel/can/bucket/basket; can pre-filled as tutorial access). Existing saves untouched (load path unchanged).
- First coins: daily leaf chore reusing world-object interaction + Eli talk: 3 fallen-leaf piles (existing `fallen_leaves.svg`) near the farmhouse lawn, collect by hand, turn in to Eli for 15 coins, once per day, saved state. New `village_chore` mission event recorded on turn-in (additive).
- Missions: rewrite in place (same ids/indices), 5 per chapter (chapter = index/5 → 0..7 matching story), new M1–M5 zero-start flow, pot mission at M13 using a new `plant_pot` event emitted by `plant_plot` when potted, wheelbarrow stays at M20, rewards retuned early.
- Pot vs ground: add `pot_suitable` + `weight_kg` fields to `crops.json`; potted beds reject unsuitable crops, grow 1 day slower (plot `growth_days` +1, ready checks switched to plot value), yield 1; ground beds accept all and yield 2 for large crops (weight ≥ 2kg).
- Basket: weight capacity from crop weights carried in inventory; tiers 10/16/24/34 kg purchasable sequentially at market (`basket_tier` saved); harvest rejected with notice when full (crop untouched); wheelbarrow ownership multiplies capacity ×2.5 (integrated, no second inventory).
- Tools: single-source unlock mapping derived from `missions.json` `unlock_tools`; equip guard + HUD hints show the unlock mission; fertilizer/pot remain market supplies.
- HUD: basket weight in quest box + inventory status; shop locked text shows unlock mission.
- Saves: new fields (`basket_tier`, leaf chore state) with `.get` defaults; pre-existing saves load unchanged and are never reset.

### Modified files (planned)
- `scripts/game_state.gd`, `scripts/garden/garden_game.gd`, `scripts/garden/garden_plot.gd` (ready calc), `scripts/ui/game_hud.gd`, `data/quests/missions.json`, `data/crops/crops.json`, tests.

### Backup locations
- Baseline (pre-edit): `backups/progression_overhaul_baseline_2026-12-14/` — created before Stage A edits (see Phase 2 entry).

### Errors discovered
- None new; Phase 1 was read-only.

### Validation results
- Suites green at inspection end (from previous task): test_runner ALL PASSED, world_overhaul_qa failures=0.

### Remaining limitations / risks
- Index-based mission progress: rewriting objectives at same indices is safe; amounts are clamped in engine.
- Test suite encodes old start state and old M1–M5 flow; tests will be updated to the new spec in Stage F and re-validated.
- Headless tests cannot judge HUD readability; weight/unlock texts are asserted as strings where feasible.

### Exact next action
- Stage A: backups, then game_state zero-start + chore/basket data & functions + save fields; validate parse via QA suite adaptation.

---

## Stages A–F — Core Implementation (COMPLETED, prior session)

- Zero-start (`STARTING_COINS = 0`, starter equipment only, no starting seeds); leaf chore (3 piles/day → Eli → 15 coins, saved state); basket weight capacity (10/16/24/34 kg tiers, wheelbarrow ×2.5, harvest rejected when full with crop untouched); pot rules (pot-suitable crops only, +1 growth day, ground yield 2 for ≥2kg crops); tool-unlock hints derived from `missions.json`; `missions.json` rewritten in place (same ids per index, 40 missions, 8 chapters × 5, `chapter = index // 5`, shovel at Mission 5, pot mission at Mission 13, wheelbarrow at Mission 20, final mission retains `complete_story: true` — verified); `crops.json` gained `weight_kg` + `pot_suitable`. All new save fields use `.get` defaults — existing saves load unchanged.

## Stage F/G — Test Suite Rewrite + Festival Gate Fix (COMPLETED, this session)

### Diagnosis (validated by a failing run before any fix)
1. Test asserted old start (25 coins / 3 carrot seeds) → first failure cascaded through planting/watering/harvesting/claims.
2. Mission remap shifted content (shovel M2→M5, weeds→M6, mixed→M7, delivery→M8, cabbage→M9, … festival→M24 at index 23).
3. Basket capacity (10 kg) blocks naive multi-cabbage harvests (2 kg × yield 2).
4. Festival gate hardcoded `mission_index == 19` in both `scripts/game_state.gd` (`talk_to`) and `scripts/garden/garden_game.gd` (`_talk_to_npc` dialogue) — stale after remap.

### Fixes applied (minimal, targeted)
- **Festival gate**: both checks now compare the current mission id (`"m24_market_boom"`) instead of a brittle numeric index.
- **`tests/test_runner.gd` rewritten** to the new spec: zero-start asserts; M1 leaf chore → M2 first purchase → M3 plant/water (fertilizer + empty-can subtests preserved) → M4 harvest → M5 sell + shovel; all later segments renumbered M6–M24; new Mission 13 pot test (pot planting, +1-day growth stored value, ground comparison, large-crop-in-pot refusal without seed consumption, claim + eggplant/corn unlock); basket-capacity workarounds (sell cabbages between harvests, sell surplus before the 10-crop harvest); save asserts updated to mission index 24 / 24 claimed; world playtest gained a zero-start fixture (3 carrot seeds + 100 coins, i.e. what the chore loop earns); weed-coin assert dropped its upper bound (level-up +10 coin bonus legitimately exceeds 2–4/weed). Test-only pot flags are cleared after pot asserts (no un-pot action exists in-game).
- Backups: `backups/progression_testfix_2026-12-14/` (`game_state.gd.bak`, `garden_game.gd.bak`, `test_runner.gd.bak`) taken before edits; earlier baseline remains in `backups/progression_overhaul_baseline_2026-12-14/`.

### Validation results
- `res://tests/test_runner.tscn` → **ALL GARDEN TESTS PASSED** (exit 0).
- `res://tests/world_overhaul_qa.tscn` → **QA_DONE failures=0** (exit 0).
- Grep of live `scripts/` for `mission_index == 19` → no matches.

### Status
- **FIXED** (pending the manual in-game visual pass below).

### Remaining limitations / next action
- Manual in-game QA still recommended: zero-start first 10 minutes (chore piles → Eli → market → first plant), basket-full notice, pot label/growth, festival dialogue with Rowan at Mission 24, and an old-save load check.
- Riverside Water Station overhaul Phases 2–8 were already completed in a prior session (see `RIVERSIDE_WATER_STATION_PROGRESS.md`); only its in-game visual pass remains.
