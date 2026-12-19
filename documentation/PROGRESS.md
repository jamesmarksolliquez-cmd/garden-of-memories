# Garden of Memories — Development Progress

## Completed gameplay and world systems

- [x] Expanded countryside garden with planting areas, natural vegetation,
  orchard, flower court, northern creek, cobbled village plaza and paths.
- [x] Animated flowing creek with a real multi-stage water-collection
  sequence, watering charges, ripples, splash effects and empty-can handling.
- [x] Player rebuilt with four-direction art, distance-driven walk cycle and
  nine action animations; four named villagers with proximity labels,
  collision and Y sorting.
- [x] Crop growth visuals for 29 crops with per-crop plant and produce art
  and five growth stages, plus indoor greenhouse beds.
- [x] Five enterable buildings with redesigned exteriors, textured
  interiors, furniture, storage, wardrobe, journal and greenhouse
  restoration.
- [x] Garden preparation, seven functional tools, quick-access toolbar,
  wheelbarrow harvest, portable storage and shed tool rack.
- [x] Forty sequential missions with claimable rewards, crop and festival
  unlocks, and a final Garden of Memories ending.
- [x] Display settings, audio controls, save migration and gameplay/UI
  automation harness.

## World & quality overhaul

Phases 1–10 of the coziness/quality overhaul are complete: character,
houses, tools, garden, trees and plants, water, seeds and crops,
environment polish, gameplay integration and full verification.
See [`OVERHAUL.md`](OVERHAUL.md) for the phase-by-phase breakdown.

## Mission progression

Missions 1–20 lead to the Grand Garden Festival. The festival unlocks at
Mission 20 and the player continues through Missions 21–40. Mission 40
completes the story and unlocks Free Gardening Mode. Seed objectives count
seed packets bought across all crop types.

## Verification status

Both suites pass on Godot 4.7.2 with the game running in a real window:
`ALL GARDEN TESTS PASSED` and `QA_DONE failures=0`, plus a clean
`--quit-after 300` launch with no errors. See [`TEST_REPORT.md`](TEST_REPORT.md).
## Garden Bed Label Improvement
- scripts/garden/garden_plot.gd: unified bed labels - Crop Name: <Crop>, Water: WATERED/Water: NEEDS WATER, Harvest: READY TO HARVEST when mature.
- Repositioned the water status label above the crop name label so nearby beds no longer overlap.
- Verified no other files changed for this phase.

## Water Capacity Update
- MAX_WATER and WATER_STATION_CAPACITY set to 50 (scripts/game_state.gd).
- Water Bucket shop description and HUD water label updated to 50/50.
- The outdoor Garden Water Station interactable is now hidden via _refresh_world unless GameState.water_station_water > 0.

## Water System Correction
- MAX_WATER := 10 (Watering Can & Water Bucket); WATER_STATION_CAPACITY := 50 (main garden Water Station).
- Removed duplicate in-house water barrels from farmhouse, greenhouse, shed, and flower shop interiors; only the garden-side Water Station remains.
