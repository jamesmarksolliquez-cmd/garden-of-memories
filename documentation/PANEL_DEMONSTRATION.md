# Garden of Memories — Panel Demonstration Guide

Follow this step-by-step live walkthrough to demonstrate every major system during panel evaluation.

## 1. Launch & Main Menu
1. Run the game (`F5` in Godot or `godot --path "C:\Users\ASUS\Desktop\My Gardening Games"`).
2. Highlight the animated countryside valley panorama and clean UI (`New Game`, `Continue`, `Settings`, `Credits`, `Exit`).

## 2. Display Options
1. Click **Settings** on the Main Menu.
2. Demonstrate **Display mode** (`Windowed`, `Fullscreen`, `Borderless fullscreen`), **Window resolution** (`1280x720` to `1920x1080`), **Vertical sync**, and **Alt+Enter** instant fullscreen toggle.

## 3. Start Story & Explore the Redesigned Garden
1. Click **New Game** (or **Continue** if showcasing saved progress) and read **Grandpa's Letter**.
2. Walk along the natural sandstone paths around the **Farmhouse**, **Central Planting Beds**, **Flower Court**, **Gathering Plaza**, and **Bottom Pathway** (completely visible and unobstructed).
3. Show **Mission 1 (Welcome Home)** completing as you explore 3 landmarks, then click **CLAIM REWARD** on the **MISSION COMPLETE!** screen to show coins and XP updating.

## 4. Collision & Y-Sorting
1. Walk up to a **Planting Bed** to show solid collision prevents walking inside beds, while still allowing planting from any accessible edge.
2. Walk behind and in front of **Trees**, **Fences**, and **NPCs** to show smooth Y-sorting depth.

## 5. Inventory Seed Selection, Planting, Creek Refill & Harvesting
1. Clear 3 weeds (**Mission 2**) and obtain carrot seeds (**Mission 3**).
2. Open **Inventory**, click **Select Seed** on **Carrot Seeds** (`carrot_seed`), point out the `SELECTED ✓` highlight and HUD seed indicator.
3. Approach an empty bed, see `E · Plant Carrot`, press **E** to plant (seed count decreases, `"Carrot planted!"` toast, planting pose & particles).
4. Water planted crops (`E · Water Crop`), then walk north to the **Creek** and press **E** along its southern bank to trigger `"Watering can refilled!"` (`10/10`).

## 6. Enterable Farmhouse & Functional Interiors
1. Walk to the **Farmhouse** door and press **E** (`E · Enter Farmhouse`) to smoothly fade inside.
2. Demonstrate indoor furniture:
   - **Grandfather's Desk**: read Journal & unlocked memories.
   - **Family Photograph**: inspect keepsake memory.
   - **Wardrobe**: switch gardener outfit live.
   - **Storage Chest**: store and retrieve an item safely.
   - **Kitchen Counter**: view/cook recipes from harvested crops.
   - **Bed**: press **E** and confirm `"Sleep until the next day?"` to advance the day and watch crops progress through distinct growth stages.
3. Walk to the **Exit Door** and press **E** — show the player spawns back at the exact Farmhouse porch outdoor position.

## 7. Greenhouse, Storage Shed, Market & Flower Shop
1. Enter the **Storage Shed** to inspect tools, collect Grandpa's spare seed shelf, or buy Compost Fertilizer.
2. Enter the **Glass Greenhouse**, restore the Potting Bench, refill at the water barrel, and plant in the fast-growing indoor beds.
3. Enter **Village Market Hall** (Mara) and **Tessa's Flower Shop** to buy flower seeds, sell crops/cooked goods, and accept villager requests.

## 8. Save, Reload & Ending
1. Click **Save**, return to **Main Menu**, and click **Continue** to verify exact location, coins, inventory, crops, and claimed missions persist without duplicating rewards.
2. Open **Missions** to review the 20-mission progression through **The Grand Garden Festival** and **Free Gardening Mode**.
