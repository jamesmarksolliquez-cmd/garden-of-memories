# Mission 1-40 Unlock Audit

## Overview
This document audits all 40 missions in Garden of Memories to identify the correct item unlock progression. The goal is to ensure that:
1. Mission completion unlocks items for purchase at the Village Market
2. Players must purchase unlocked items before owning/using them
3. No items are automatically granted upon mission reward claim (except explicitly defined direct rewards like coins/XP/seeds)

## Current Bug
In `claim_current_mission_reward()` (game_state.gd:846-852), tools in `unlock_tools` are automatically added to inventory:
- STARTER_EQUIPMENT tools (hand_trowel, watering_can, water_bucket, harvest_basket) from Mission 2
- garden_shovel from Mission 5

This violates the principle: **UNLOCKED ≠ OWNED**

---

## Mission-by-Mission Audit

### Chapter 0: Getting Started (Missions 1-5)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 1 | m01_first_carrots | A Small Helping Hand | Gather 3 leaf piles, turn in to Eli | 5 coins, 10 XP | None | 5 coins, 10 XP | None (carrot already unlocked) |
| 2 | m02_second_sowing | My First Purchase | Buy carrot seed, visit Market | 10 coins, 10 XP | hand_trowel, watering_can, water_bucket, harvest_basket | 10 coins, 10 XP | hand_trowel, watering_can, water_bucket, harvest_basket |
| 3 | m03_clean_garden | The First Garden | Plant 1 carrot, water 1 crop | 15 coins, 15 XP | None | 15 coins, 15 XP | None |
| 4 | m04_mixed_beds | Patience Pays Off | Harvest 1 carrot | 20 coins, 15 XP | None | 20 coins, 15 XP | None |
| 5 | m05_market_delivery | My First Customer | Sell 1 vegetable | 25 coins, 20 XP | garden_shovel, tomato, potato | 25 coins, 20 XP | garden_shovel, tomato_seed, potato_seed |

### Chapter 1: Growing Roots (Missions 6-10)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 6 | m06_cabbage_patch | Clear the Weeds | Clear 3 weeds | 30 coins, 25 XP | tomato, potato | 30 coins, 25 XP | tomato_seed, potato_seed (already from M5) |
| 7 | m07_flowers_bloom | Variety in the Soil | Plant 2 tomato, 2 potato, water 4 | 40 coins, 30 XP | None | 40 coins, 30 XP | None |
| 8 | m08_helpful_neighbor | Village Market Delivery | Harvest 4, visit Market, sell 3 vegetables | 50 coins, 35 XP | cabbage, sunflower, rose | 50 coins, 35 XP | cabbage_seed, sunflower_seed, rose_seed |
| 9 | m09_water_stream | The Cabbage Patch | Buy 4 cabbage seeds, plant 4, harvest 4 | 55 coins, 40 XP | garden_rake | 55 coins, 40 XP | garden_rake |
| 10 | m10_bigger_harvest | Flowers in Bloom | Plant 2 sunflowers, harvest 2 flowers, sell 2 | 60 coins, 45 XP | strawberry, decorations | 60 coins, 45 XP | strawberry_seed, decorations |

### Chapter 2: Blooming Community (Missions 11-15)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 11 | m11_weed_patrol | A Helpful Neighbor | Talk to 3 villagers, complete 1 request | 65 coins, 45 XP | None | 65 coins, 45 XP | None |
| 12 | m12_beautiful_garden | The Water Stream | Refill creek water, water 6 crops | 70 coins, 50 XP | lettuce, cucumber | 70 coins, 50 XP | lettuce_seed, cucumber_seed |
| 13 | m13_seed_investment | Pots & Beds | Grow 2 in pots, 2 in beds | 80 coins, 60 XP | eggplant, corn | 80 coins, 60 XP | eggplant_seed, corn_seed |
| 14 | m14_market_earnings | Market Pantry | Harvest 6 vegetables, sell 5 | 75 coins, 55 XP | None | 75 coins, 55 XP | None |
| 15 | m15_garden_expansion | Garden Upkeep | Clear 4 weeds, sell 4 crops | 80 coins, 55 XP | None | 80 coins, 55 XP | None |

### Chapter 3: Seasonal Rhythms (Missions 16-20)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 16 | m16_the_greenhouse | A Beautiful Garden | Plant 4 flowers, place 2 lanterns | 85 coins, 60 XP | None | 85 coins, 60 XP | None |
| 17 | m17_enriched_soil | Seed Investment | Obtain 6 seeds, harvest 8 crops | 90 coins, 65 XP | blueberry, raspberry | 90 coins, 65 XP | blueberry_seed, raspberry_seed |
| 18 | m18_lost_memories | Merchant's Favor | Earn 80 coins from sales | 95 coins, 70 XP | bellpepper, broccoli | 95 coins, 70 XP | bellpepper_seed, broccoli_seed |
| 19 | m19_prepare_festival | Garden Expansion | Unlock 4 expanded beds | 100 coins, 75 XP | None | 100 coins, 75 XP | garden_expansion (service) |
| 20 | m20_grand_festival | The Greenhouse | Enter greenhouse, restore it | 120 coins, 85 XP | wheelbarrow, watermelon, grapes | 120 coins, 85 XP | wheelbarrow, watermelon_seed, grapes_seed |

### Chapter 4: Harvest Abundance (Missions 21-24)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 21 | m21_farmers_request | Enriched Soil | Fertilize 2, plant 6, harvest 6 | 120 coins, 85 XP | None | 120 coins, 85 XP | None |
| 22 | m22_vegetable_kingdom | Lost Memories | Find 3 memories | 130 coins, 90 XP | garden_storage_box, onion, garlic, radish | 130 coins, 90 XP | garden_storage_box, onion_seed, garlic_seed, radish_seed |
| 23 | m23_garden_diversity | Prepare for Festival | Harvest 10, complete 2 requests | 150 coins, 100 XP | None | 150 coins, 100 XP | None |
| 24 | m24_market_boom | Grand Garden Festival | Celebrate with Elder Rowan | 200 coins, 150 XP | festival | 200 coins, 150 XP, festival_arch | festival unlock |

### Chapter 5: Orchard & Beyond (Missions 25-29)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 25 | m25_farmers_request | Fruit Paradise | Harvest 6 fruits, sell 5 | 140 coins, 100 XP | pineapple, orange | 140 coins, 100 XP | pineapple_seed, orange_seed |
| 26 | m26_orchard_care | Vegetable Kingdom | Clear 5 weeds, harvest 10 vegetables | 150 coins, 110 XP | cauliflower, pumpkin | 150 coins, 110 XP | cauliflower_seed, pumpkin_seed |
| 27 | m27_flower_festival | Garden Diversity | Plant 8, water 8, sell 8 | 160 coins, 115 XP | apple, lemon | 160 coins, 115 XP | apple_seed, lemon_seed |
| 28 | m28_seed_mastery | Market Boom | Earn 180 coins from sales | 170 coins, 120 XP | peach, banana | 170 coins, 120 XP | peach_seed, banana_seed |
| 29 | m29_clean_harvest | Trusted Farmer | Complete 3 requests, harvest 12 | 180 coins, 130 XP | mango | 180 coins, 130 XP | mango_seed |

### Chapter 6: Master Cultivator (Missions 30-35)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 30 | m30_great_harvest | Orchard Care | Fertilize 4, harvest 14 fruits | 190 coins, 135 XP | None | 190 coins, 135 XP | None |
| 31 | m31_fruit_exporter | Flower Festival | Harvest 10 flowers, sell 8 | 190 coins, 140 XP | None | 190 coins, 140 XP | None |
| 32 | m32_vegetable_exporter | Clean & Productive | Clear 6 weeds, sell 15 vegetables | 210 coins, 150 XP | None | 210 coins, 150 XP | None |
| 33 | m33_farming_expert | Great Harvest | Harvest 20, earn 250 coins from sales | 230 coins, 170 XP | None | 230 coins, 170 XP | None |
| 34 | m34_golden_ledger | Fruit Exporter | Plant 12, water 12, harvest 12 fruits | 240 coins, 180 XP | None | 240 coins, 180 XP | None |
| 35 | m35_abundant_beds | Village Supplier | Harvest 15 vegetables, sell 15 | 250 coins, 190 XP | None | 250 coins, 190 XP | None |

### Chapter 7: Legendary Gardener (Missions 36-40)

| Mission | ID | Title | Objectives | Rewards | Current Unlocks | Direct Rewards | Corrected Unlocks (Market) |
|---|---|---|---|---|---|---|---|
| 36 | m36_tri_harvest | Farming Expert | Fertilize 6, clear 6 weeds, harvest 18 | 270 coins, 200 XP | None | 270 coins, 200 XP | None |
| 37 | m37_perfect_garden | Golden Ledger | Earn 350 coins from sales | 280 coins, 210 XP | None | 280 coins, 210 XP | None |
| 38 | m38_ultimate_harvest | Abundant Beds | Plant 16, harvest 20 | 300 coins, 220 XP | None | 300 coins, 220 XP | None |
| 39 | m39_legendary_gardener | Threefold Harvest | Harvest 15 fruits, 15 vegetables, 10 flowers | 320 coins, 240 XP | None | 320 coins, 240 XP | None |
| 40 | m40_garden_of_memories | Garden of Memories | Harvest 50, earn 750 coins | 450 coins, 400 XP | complete_story | 450 coins, 400 XP | Free Gardening Mode |

---

## Item Unlock Summary

> **Updated 2026-12-18 (smart mission guide pass):** prices and the rake unlock
> changed — see `MISSION_SMART_GUIDE_PROGRESS.md`. M1 reward 20, M2 reward 40;
> rake unlocks at Mission 8 (not 9); starter kit total is 50 coins.

### Tools (Progression Tools - require mission unlock then purchase)
| Tool | Unlock Mission | Market Price | Notes |
|---|---|---|---|
| hand_trowel | Mission 2 | 15 coins | Planting tool |
| watering_can | Mission 2 | 5 coins | Watering tool |
| water_bucket | Mission 2 | 10 coins | Carries water from creek |
| harvest_basket | Mission 2 | 20 coins | Harvesting tool (10kg base) |
| garden_shovel | Mission 5 | 30 coins | Clears weeds, prepares new beds |
| garden_rake | Mission 8 | 30 coins | Refreshes soil after harvest (needed for M9) |
| wheelbarrow | Mission 20 | 140 coins | Auto-harvests nearby ripe crops (2.5x capacity) |
| garden_storage_box | Mission 22 | 85 coins | Access storage from inventory |

### Default Unlocked Tools (Available from Start)
| Tool | Market Price | Notes |
|---|---|---|
| plant_pot | 10 coins | Terracotta pot for small crops |
| fertilizer | 22 coins | Adds 1 growth day |
| memory_lantern | 45 coins | Decoration |
| garden_gloves | 25 coins | Cosmetic |

### Seeds (Unlock Mission → Purchase at Market)
| Seed | Unlock Mission | Seed Cost (Market) |
|---|---|---|
| carrot | Start (default) | 5 |
| tomato | Mission 5 | 8 |
| potato | Mission 5 | 10 |
| cabbage | Mission 8 | 12 |
| sunflower | Mission 8 | 15 |
| rose | Mission 8 | 18 |
| strawberry | Mission 10 | 20 |
| lettuce | Mission 12 | 10 |
| cucumber | Mission 12 | 12 |
| eggplant | Mission 13 | 15 |
| corn | Mission 13 | 18 |
| blueberry | Mission 17 | 25 |
| raspberry | Mission 17 | 25 |
| bellpepper | Mission 18 | 18 |
| broccoli | Mission 18 | 20 |
| watermelon | Mission 20 | 30 |
| grapes | Mission 20 | 30 |
| pineapple | Mission 25 | 35 |
| orange | Mission 25 | 30 |
| cauliflower | Mission 26 | 22 |
| pumpkin | Mission 26 | 25 |
| apple | Mission 27 | 35 |
| lemon | Mission 27 | 30 |
| peach | Mission 28 | 35 |
| banana | Mission 28 | 30 |
| mango | Mission 29 | 40 |
| onion | Mission 22 | 12 |
| garlic | Mission 22 | 12 |
| radish | Mission 22 | 8 |

### Equipment/Upgrades
| Item | Unlock Mission | Market Price | Notes |
|---|---|---|---|
| basket_upgrade_1 (Reinforced) | After basket owned | 80 | 16kg capacity |
| basket_upgrade_2 (Large) | After upgrade 1 | 180 | 24kg capacity |
| basket_upgrade_3 (Professional) | After upgrade 2 | 350 | 34kg capacity |
| garden_expansion | Mission 19 | 180 | Unlocks 4 lower beds |
| greenhouse_restore | Mission 20 | 220 | Unlocks greenhouse |

---

## Required Code Changes

### 1. Fix `claim_current_mission_reward()` (game_state.gd:846-852)
**Current bug:** Auto-grants STARTER_EQUIPMENT tools and garden_shovel to inventory
**Fix:** Only add to `unlocked_tools`, never to `inventory`

```gdscript
# REMOVE THIS BLOCK:
if tid == "garden_shovel" or STARTER_EQUIPMENT.has(tid):
    if int(inventory.get(tid, 0)) < 1:
        inventory[tid] = 1

# KEEP ONLY:
for tool_id in m.get("unlock_tools", []):
    var tid := str(tool_id)
    if tid not in unlocked_tools:
        unlocked_tools.append(tid)
```

### 2. Fix `_migrate_inventory()` (game_state.gd:348-350)
**Current bug:** Auto-adds watering_can to inventory on load
**Fix:** Remove auto-grant

```gdscript
# REMOVE:
if not result.has("watering_can"):
    result["watering_can"] = 1
```

### 3. Fix Load Logic (game_state.gd:413-415)
**Current issue:** Tools in inventory auto-unlock (this is actually OK for backward compat)
**Keep:** This ensures existing saves don't break

### 4. Update Mission Definitions
- Mission 2: Keep `unlock_tools` but they now only unlock for purchase
- Mission 5: Keep `unlock_tools` for garden_shovel (now unlock for purchase)
- Update `unlock_text` to clarify "available at Market"

### 5. Ensure Market Purchase Validation
The `buy_item()` function already correctly:
- Checks `is_tool_unlocked()` before allowing purchase
- Checks inventory for duplicates (line 1089)
- Deducts coins and calls `add_item()`

### 6. Backward Compatibility for Existing Saves
- Players who already have tools in inventory keep them
- Migration should NOT remove legitimately purchased items
- Only prevent FUTURE auto-grants

---

## Testing Checklist

For each mission 1-40:
- [ ] Complete objectives
- [ ] Claim reward
- [ ] Verify coins/XP granted correctly
- [ ] Verify NO tools/seeds auto-added to inventory (except explicit seed rewards)
- [ ] Verify unlocked items appear in Market as purchasable
- [ ] Purchase unlocked items at Market
- [ ] Verify coins deducted, items added to inventory
- [ ] Equip purchased tools
- [ ] Use tools for gameplay actions
- [ ] Save and reload
- [ ] Verify ownership persists
- [ ] Verify mission progress persists
- [ ] Next mission unlocks correctly