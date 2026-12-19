# Smart Mission & Shop Guide — Progress Report

Project: Garden of Memories (Godot 4.7)
Date: 2026-12-18

Goal (from the request): make the 40 missions "smarter" —

- check every mission from Mission 1 to 40 and fix anything where a player can
  follow the task and still be short of coins to buy the required tools/seeds;
- make tool and seed prices fit the gameplay so no mission is blocked;
- unlock the right tools/seeds at the right mission without conflicts;
- add a full guide to the missions/guides telling the player which tools to buy.

---

## Audit findings (verified in code + data)

1. **Mission 2 → Mission 3 coin deadlock.**
   After M1 (leaf chore 15 + reward 5) and M2 (buy carrot seed −5, reward 10)
   the player had **25 coins**, but the 4 unlocked starter tools cost
   **20 + 10 + 15 + 25 = 70**. Mission 3 says "plant the carrot you bought…
   with your Hand Trowel, then water it with your Watering Can" — impossible.
2. **Mission 9 prepared-bed deadlock.**
   A harvested bed becomes _spent_ soil and only the **Garden Rake** can refresh it.
   The rake was unlocked by _claiming Mission 9_, but M9 needs **4 prepared beds**
   and after the M4/M7/M8 harvests only **3** prepared beds were left. The test
   suite hid this (it pre-granted a rake at the top of the test).
3. **Mission 22 impossible in the real game.**
   The objective asks for 3 memories, but the world only had 2 keepsakes
   (`photograph`, `pressed_rose`); the test cheated with `collect_memory("wooden_bird")`.
4. **No per-mission buying guidance.** Missions told you what to do but not
   what to buy, how much it costs, whether you can afford it, or how to earn
   the shortfall. The Gardening Guide did not list tool prices/unlocks.
5. **Stale hard-coded strings.** Flower shop "(Unlocks in Mission 5)" (real: M8),
   map "(+4 lower beds unlocked in Mission 15)" (real: M19), tool rack "Starter
   tools are already in your kit" (zero-start has no kit at the start).

## Changes applied

### Data — `data/quests/missions.json`

- Every one of the 40 missions now has a `guide` block:
  `steps` (how to do it), and optional `tools` / `items` / `seeds` / `coins`
  (what to buy, checked live by the engine).
- Rewards: **M1 5 → 20**, **M2 10 → 40**.
  Natural income after M2 = 15 + 20 − 5 + 40 = **70 coins** for a **50-coin**
  kit, leaving 20 (enough for the next seed).
- **Garden Rake unlock moved from M9 claim → M8 claim** (with Cabbage/Sunflower/
  Rose seeds). After M8 the player has ~200 coins, so the 30-coin rake is
  affordable before M9 — no bed deadlock.
- Descriptions / `unlock_text` updated for M1, M2, M5, M8, M9, M13, M16, M19,
  M20, M22 (prices, costs, rake warning, keepsake locations).

### Economy — `scripts/game_state.gd` (SHOP_ITEMS)

| Item                                               | Old       | New       |
| -------------------------------------------------- | --------- | --------- |
| Hand Trowel                                        | 20        | 15        |
| Watering Can                                       | 10        | 5         |
| Water Bucket                                       | 15        | 10        |
| Harvest Basket                                     | 25        | 20        |
| **Starter kit total**                              | **70**    | **50**    |
| Garden Shovel                                      | 40        | 30        |
| Garden Rake                                        | 35        | 30        |
| Wheelbarrow / Storage Box / seeds / other supplies | unchanged | unchanged |

### Smart guide API — `scripts/game_state.gd`

- `mission_guide(m)`, `mission_guide_steps(m)` — read the guide block.
- `item_buy_cost(id)` — seed cost or shop item cost.
- `guide_item_status(id)` — live `{owned, unlocked, unlocked_by_reward,
affordable, line}` with "✓ Owned / ● Buy at Market … (you have X ✓) /
  (need N more) / ● After claiming this reward — buy… / ✗ Locked".
- `guide_coin_status(m)` — flat coin requirement (M19 180, M20 220).
- `income_hint_lines(n)` — how to earn the shortfall (Eli's leaf chore +15/day,
  daily watering bonus +5, selling harvests).
- `mission_guide_headline(m)` — one-line "Buy first: … — N coins total …" for
  the quest card / missions panel.
- `mission_guide_lines()` — full guide (steps + shopping checklist + income
  hints + reward).
- `unlock_mission_number_for_crop(crop)`, `mission_number_for_expansion()` —
  data-driven numbers replacing hard-coded strings.
- `tool_unlock_hint(id)` now also states the Market price.

### HUD — `scripts/ui/game_hud.gd`

- Quest card: shows the live guide headline ("Buy first: …" or "✓ you have…").
- Missions panel: adds the full **MISSION GUIDE — how to complete & what to buy**
  card for the active mission.
- Mission complete modal: shows the next mission's **"NEXT: … — what to buy
  first"** checklist (covered-by-reward / need-N-more), and now sizes itself to
  the screen (`_fit_wide_modal`) so long text never overflows.
- Gardening Guide: new **WHAT TO BUY — Tool Shopping Guide** (every tool's
  price, unlock mission, description and live owned/buy status, plus starter-kit
  total). Updated the watering line to the real creek → station → can chain.
- Tool Rack: locked tools are now really locked in the rack too (were buyable
  there); text no longer says "starter tools are already in your kit".
- Flower shop / map strings are now data-driven (M8 / M19).

### Gameplay — `scripts/garden/garden_game.gd`

- Added the 3rd outdoor keepsake `wooden_bird` ("Carved Wooden Bird", east beside
  the Storage Shed) so Mission 22 is completable in the real world.
- The Farmhouse "Family Photograph" now also collects the memory
  `house_photo` (M22 says "in the garden and farmhouse").
- `memory_titles` gained `house_photo`.

### Tests

- `tests/test_runner.gd`
  - Mission 1–2 now run **without fake coins**: asserts the natural income
    covers the 50-coin starter kit and that ≥5 coins remain, then buys the kit
    with those real coins.
  - Mission 5 buys the shovel with real coins (no `coins = 40` shortcut).
  - Mission 7 plants in the 4 still-prepared beds (0 is spent after M4; the rake
    is not unlocked yet — that's the real game).
  - Mission 8 asserts the **Garden Rake unlocks at M8**, that fewer than 4
    prepared beds remain, then buys the rake and refreshes the spent beds
    before planting cabbages in Mission 9.
  - Early tool-buy fixture no longer leaks a rake into Missions 1–9.
  - New tests: every mission has guide steps + valid buy items; starter-kit
    price ≤ 50; tool unlock order (shovel M5, rake M8, wheelbarrow M20);
    data-driven numbers; M1/M2 guide lines; HUD mission guide card; Gardening
    Guide shopping list.
- `tests/world_overhaul_qa.gd`: asserts the garden contains the 3 memories
  (`photograph`, `pressed_rose`, `wooden_bird`).

### Tooling / screenshots

- `tools/capture_mission_guide.tscn` + `.gd` — captures the new guide UI:
  `documentation/screenshots/guide_m2_questcard.png`,
  `guide_m2_missions.png`, `guide_gardening_tips.png`, `guide_m8_complete.png`.

### Backups

- `backups/mission_smart_guide_2026-12-18/` — game_state.gd, game_hud.gd,
  garden_game.gd, missions.json, crops.json, test_runner.gd (pre-edit).

## Validation

- `res://tests/test_runner.tscn` → **ALL GARDEN TESTS PASSED** (exit 0).
- `res://tests/world_overhaul_qa.tscn` → **QA_DONE failures=0** (exit code 1 is
  the pre-existing "resources still in use at exit" teardown warning).
- Screenshots inspected: guide UI renders, text wraps inside the modal, the
  M8 completion preview reads "Garden Rake — 30 coins (covered by this reward ✓)".

## Remaining notes

- Existing saves are untouched; if an old save is mid-run, the new prices and
  guide just apply going forward.
- The guides are in English (matching the rest of the game's text).
- In-game feel pass (reading the guide at 1280×720) confirmed by screenshots;
  no other manual steps outstanding.
