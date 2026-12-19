# Asset Manifest

All artwork and audio assets in **Garden of Memories** are 100% original,
stored locally under `res://assets/`, and generated/authored specifically
for this project (no external URLs or third-party copyrighted assets).

## Generators

| Script | Produces |
|---|---|
| `tools/generate_world_art.py` | World overhaul art (Phases 2–8): ground, paths, grass props, creek, buildings, trees, decorations, fences, soil beds, 29 crop plants + produce + seed packets, flowers, interior furniture, interior floors and wall panels |
| `tools/generate_player_parts.py` | Player body parts (front/back/side heads, hats, torsos, legs, arms), tool props and bucket states |
| `tools/generate_game_art.py` | Original pre-overhaul pass (menu panorama, audio-free UI art, early buildings) |
| `tools/create_original_audio.py` | Music and SFX |

## Categories

| Category | Files | Purpose & Status |
|---|---|---|
| World Ground & Paths | `assets/backgrounds/garden_day.svg`, `assets/environment/paths/garden_paths.svg` | 1920×1280 meadow with ~2 600 grass blades and organic packed-earth paths |
| Menu Panorama | `assets/backgrounds/menu_village.svg` | Countryside morning valley backdrop |
| Creek & Water | `assets/environment/water/creek.svg`, `creek_ripples.svg`, `bucket_ripple.svg`, `splash.svg` | Feathered flowing stream with layered scrolling surface, bank stones, reeds, lily pads |
| Vegetation | `assets/environment/grass/tuft_small.svg`, `tuft_tall.svg`, `clover_patch.svg`, `wildflower_patch.svg`, `fallen_leaves.svg`, `weed_patch.svg`, `grass_roll.svg` | Scattered ground cover sprites |
| Buildings (5) | `assets/environment/buildings/farmhouse_v2.svg`, `greenhouse.svg`, `storage_shed.svg`, `market_stall.svg`, `flower_shop.svg` | Distinct enterable exteriors |
| Trees (5) | `assets/environment/trees/old_apple_tree.svg`, `pear_tree.svg`, `flowering_tree.svg`, `pine_tree.svg`, `birch_tree.svg` | Varied silhouettes, fruit and blossom |
| Decorations | `decorations/bush_green.svg`, `bush_flowering.svg`, `rock_mossy.svg`, `rock_small.svg`, `garden_bench.svg`, `garden_sign.svg`, `compost_bin.svg`, `water_station.svg`, `trellis.svg`, `wheelbarrow_prop.svg`, `festival_arch.svg`, `bridge_wood.svg`, `shadow_soft.svg` | Garden and village dressing, contact-shadow decal |
| Fences | `fences/fence_h.svg`, `fence_v.svg` | Perimeter and side fencing |
| Garden Beds | `environment/soil/soil_plot.svg`, `soil_plot_watered.svg`, `soil_plot_fresh.svg` | Tilled, watered and freshly opened raised timber beds |
| Crop Stages | `assets/crops/stages/stage_1_seed.svg`, `stage_2_sprout.svg`, `stage_3_growing.svg`, `stage_4_mature_veg.svg`, `<crop>_stage_4.svg` (per crop) | Five-stage growth progression with per-crop mature art |
| Seeds & Harvest | `assets/crops/seeds/<crop>_seed.svg` (29), `assets/crops/{carrots,tomatoes,potatoes,strawberries,flowers,fruits,vegetables}/<crop>.svg` | Seed packets with fitted emblems and distinct produce icons |
| Flowers | `assets/environment/flowers/daisy.svg`, `tulip.svg`, `lavender.svg`, `poppy.svg`, `bluebell.svg` | Decorative flower art |
| Player | `assets/characters/player/parts/*.svg` (`head_front/back/side`, `hat_*`, `torso_*`, `leg_*`, `arm_*`, `shadow`, `prop_*`, `prop_water_bucket_*`), `assets/characters/player/bucket_empty/half/full.svg` | Four-direction modular rig, tool props, bucket fill states |
| NPCs | `assets/characters/villagers/*.svg`, `assets/characters/grandfather/grandfather.svg` | Four villagers (idle + walk) and portrait |
| Interior Furniture | `assets/environment/interiors/*.svg` (`bed`, `wardrobe`, `chest`, `desk_journal`, `photo_frame`, `bookshelf`, `sofa`, `table_wood`, `fireplace`, `kitchen_counter`, `potting_bench`, `water_barrel`, `tool_rack`, `shop_counter`, `rug`, `indoor_plant`, `flower_pot`, `wall_lamp`, `shelf_jars`) | Interactive indoor props across 5 buildings |
| Interior Shells | `interiors/floor_wood.svg`, `floor_stone.svg`, `floor_tile.svg`, `wall_panel.svg` | Seamless tiled floor and wall textures |
| UI & Kitchen Icons | `assets/ui/icons/*.svg` | Tools, keepsakes, decorations, cooked recipes |
| Music & SFX | `assets/audio/music/*.wav` (4 themes), `assets/audio/sfx/*.wav` (13 effects) | Local looping music and gameplay/UI sound effects |

All SVG and WAV files are original work created for this project.
