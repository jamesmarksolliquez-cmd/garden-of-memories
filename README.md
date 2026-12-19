# Garden of Memories

A cozy 2D top-down gardening adventure built with **Godot 4.7.2** and **GDScript**.

## Run the Game

1. Open `project.godot` in **Godot 4.7.2 standard (non-.NET)**.
2. Press **F5** to launch from the Main Menu.

Or from PowerShell:

```powershell
godot --path .
```

## Controls and Gameplay

- **WASD** or **Arrow keys**: walk through the garden and building interiors. The character turns to face all four directions (front, back, left, right).
- **E**: interact with garden beds, the northern creek, building doors, indoor furniture, keepsakes, weeds, lanterns, and villagers.
- **1–8** or **mouse wheel** or **tap**: cycle the quick-access tool bar.
- **Q**: cycle the selected seed packet.
- **Alt+Enter**: toggle between Windowed and Fullscreen.
- **Inventory**: select seed packets (`carrot_seed`, `tomato_seed`, `potato_seed`, `strawberry_seed`, `sunflower_seed`, `rose_seed`) to equip them for planting, or sell harvested crops and cooked dishes.
- **Market & Inventory Tabs**: use the pinned **Gardening Tools**, **Seeds & Supplies**, and **Sell Harvest / Harvest** categories to browse item cards, equip tools, select seeds, and sell a chosen quantity of produce.
- **Northern Creek**: equip the Water Bucket, stand at the bank and press **E**. The gardener kneels, dips the bucket, the surface ripples and the bucket fills (`10/10`). Pour it into a water barrel / water station, then draw from the station with the Watering Can. Water flows one way only: **Creek → Bucket → Station (50 capacity) → Watering Can (10 capacity) → Crops**.
- **Enterable Buildings**:
  - **Farmhouse**: Living room, Kitchen (cooking recipes), Bedroom (Sleep until next day, Wardrobe outfits, Storage Chest), and Memory Corner (Grandfather's Journal, Letters, Family Photographs).
  - **Glass Greenhouse**: Restore the indoor potting bench to unlock 4 fast-growing indoor beds and a water barrel.
  - **Storage Shed**: Tool rack, Grandpa's spare seed shelf, storage chest, water barrel, and compost fertilizer.
  - **Village Market Hall**: Buy seeds, lanterns, fertilizer, expand lower garden beds, and sell produce with Mara.
  - **Tessa's Flower Shop**: Flower seeds, lanterns, flower care guide, and Tessa's bouquet request.
- **40 Sequential Missions**: Complete objectives and click **CLAIM REWARD** to earn coins, XP, and unlocks. The Grand Garden Festival arrives at Mission 20; the story ends at Mission 40 and unlocks Free Gardening Mode.

## Display Options

Open **Settings** from the Main Menu or in-game HUD to configure **Windowed** (`1280x720`, `1366x768`, `1600x900`, `1920x1080`), **Fullscreen**, or **Borderless Fullscreen**, toggle **VSync**, and click **Apply display** or **Restore defaults**. Preferences persist across sessions.

## Save Data

Alternating two-slot atomic JSON saves (`SAVE_VERSION = 2`) are stored in Godot's `user://` directory (`garden_save_a.json`, `garden_save_b.json`) with automatic backup fallback and safe migration from v1 saves.

## Verification

```powershell
godot --headless --path . res://tests/test_runner.tscn
godot --headless --path . res://tests/world_overhaul_qa.tscn
godot --path . res://tests/test_runner.tscn
```

See [`documentation/OVERHAUL.md`](documentation/OVERHAUL.md) for the phase-by-phase world and quality overhaul, [`documentation/TEST_REPORT.md`](documentation/TEST_REPORT.md) for the QA results, [`documentation/PROGRESS.md`](documentation/PROGRESS.md), and [`documentation/ASSET_MANIFEST.md`](documentation/ASSET_MANIFEST.md).
