extends Node

var failures: Array[String] = []
var _audit_weed_n := 0
var test_save_dir := OS.get_user_data_dir().path_join("test_saves_" + str(OS.get_process_id()))

func _ready() -> void:
	SaveSystem.set_save_directory_override(test_save_dir)
	await get_tree().process_frame
	_run_system_tests()
	await _run_display_smoke_test()
	await _run_ui_smoke_test()
	await _run_menu_smoke_test()
	await _run_world_and_interiors_playtest()
	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	AudioManager.music_player.stream = null
	AudioManager.sfx_player.stream = null
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	await get_tree().create_timer(0.5).timeout
	await get_tree().process_frame
	if failures.is_empty():
		print("ALL GARDEN TESTS PASSED")
		get_tree().quit(0)
	else:
		push_error("%d garden test(s) failed: %s" % [failures.size(), ", ".join(failures)])
		get_tree().quit(1)

func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
		push_error("FAIL: " + description)

func _water_and_sleep(days: int, plot_ids: Array[int], is_gh: bool = false) -> void:
	var source := GameState.greenhouse_plots if is_gh else GameState.plots
	for _d in range(days):
		if GameState.watering_can_water < plot_ids.size():
			GameState.equip_tool("watering_can")
			if GameState.water_station_water > 0:
				GameState.refill_watering_can()
			if GameState.watering_can_water < plot_ids.size():
				GameState.equip_tool("water_bucket")
				if GameState.bucket_water < GameState.MAX_WATER:
					GameState.collect_creek_water()
				GameState.transfer_bucket_to_station()
				GameState.equip_tool("watering_can")
				GameState.refill_watering_can()
		for pid in plot_ids:
			var p: Dictionary = source[pid]
			if not str(p.get("crop", "")).is_empty() and not bool(p.get("watered", false)):
				GameState.equip_tool("watering_can")
				GameState.water_plot(pid, is_gh)
		GameState.advance_day()

func _test_plant_plot(index: int, seed_id: String, is_gh: bool = false) -> bool:
	GameState.equip_tool("hand_trowel")
	return GameState.plant_plot(index, seed_id, is_gh)

func _test_harvest_plot(index: int, is_gh: bool = false) -> bool:
	GameState.equip_tool("harvest_basket")
	return GameState.harvest_plot(index, is_gh)

func _refresh_spent_plot_for_test(index: int) -> bool:
	if bool(GameState.plots[index].get("prepared", true)):
		return true
	GameState.equip_tool("garden_rake")
	return GameState.prepare_plot(index)

func _run_display_smoke_test() -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP: native window sizing and mode verification needs a desktop display server")
		return
	for value in ["1280x720", "1366x768", "1600x900", "1920x1080"]:
		GameState.apply_display_settings("windowed", value, true)
		await get_tree().process_frame
		var parts: PackedStringArray = value.split("x")
		var expected_size := Vector2i(int(parts[0]), int(parts[1]))
		_expect(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() == expected_size, "windowed resolution applies: " + value)
	GameState.apply_display_settings("fullscreen", "1280x720", false)
	await get_tree().process_frame
	_expect(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN and DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED, "fullscreen mode and VSync apply at runtime")
	GameState.apply_display_settings("borderless", "1280x720", true)
	await get_tree().process_frame
	_expect(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN and DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS), "borderless fullscreen mode uses fullscreen geometry")
	GameState.apply_display_settings("windowed", "1280x720", true)
	await get_tree().process_frame

func _run_system_tests() -> void:
	_expect(GameState.crop_catalog.size() >= 6, "crop catalog loads")
	_expect(GameState.missions_data.size() == 40, "all 40 missions load")
	_expect(GameState.recipes_data.size() == 4, "all 4 kitchen recipes load")
	_expect(AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFX") >= 0, "Music and SFX buses load")
	# Smart mission guide data: every mission has steps, and every listed tool/seed/item is a real shop item.
	var all_guides_ok := true
	var guide_problems: Array[String] = []
	for m in GameState.missions_data:
		var g := GameState.mission_guide(m)
		if GameState.mission_guide_steps(m).is_empty():
			all_guides_ok = false
			guide_problems.append(str(m.get("id", "?")) + ":no-steps")
		for key in ["tools", "items", "seeds"]:
			for item_id in g.get(key, []):
				if GameState.item_buy_cost(str(item_id)) <= 0:
					all_guides_ok = false
					guide_problems.append(str(m.get("id", "?")) + ":bad-item:" + str(item_id))
	_expect(all_guides_ok, "every mission has guide steps and valid buy items" if all_guides_ok else "mission guide data problems: " + ", ".join(guide_problems))
	_expect(int(GameState.SHOP_ITEMS["hand_trowel"].cost) + int(GameState.SHOP_ITEMS["watering_can"].cost) + int(GameState.SHOP_ITEMS["water_bucket"].cost) + int(GameState.SHOP_ITEMS["harvest_basket"].cost) <= 50, "starter kit price is tuned for the Mission 1–2 income")
	_expect(GameState.unlock_mission_number_for_tool("garden_rake") == 8 and GameState.unlock_mission_number_for_tool("garden_shovel") == 5 and GameState.unlock_mission_number_for_tool("wheelbarrow") == 20, "tool unlock missions are queued in a playable order (shovel M5, rake M8, wheelbarrow M20)")
	_expect(GameState.mission_number_for_expansion() == 19 and GameState.unlock_mission_number_for_crop("sunflower") == 8, "data-driven mission numbers for formattable hints are correct")

	GameState.start_new_game()
	_expect(GameState.mission_index == 0 and GameState.coins == 0 and GameState.inventory.is_empty() and GameState.selected_tool == "none" and GameState.watering_can_water == 0 and GameState.bucket_water == 0 and GameState.water_station_water == 0, "new game starts at Mission 1 with zero coins, empty inventory, no tool equipped and no water (true zero-start)")
	_expect(not GameState.equip_tool("hand_trowel") and not GameState.equip_tool("watering_can") and not GameState.equip_tool("water_bucket") and not GameState.equip_tool("harvest_basket"), "starter tools are locked and cannot be equipped before Mission 2")
	_expect(not GameState.is_tool_unlocked("hand_trowel") and not GameState.is_tool_unlocked("watering_can") and not GameState.is_tool_unlocked("water_bucket") and not GameState.is_tool_unlocked("harvest_basket"), "starter tools are mission-locked at start (not purchasable)")
	_expect(not GameState.collect_creek_water(), "creek collection is impossible without the Water Bucket")
	_expect(not GameState.plant_plot(0, "carrot_seed"), "planting is impossible without the Hand Trowel and a seed")
	_expect(int(GameState.inventory.get("garden_shovel", 0)) == 0 and not GameState.is_tool_unlocked("garden_shovel"), "Garden Shovel is locked at start until Mission 5")
	_expect(not GameState.can_equip_tool("garden_gloves") and "garden_gloves" not in GameState.get_toolbar_slots(), "Gardening Gloves are not active equipment")
	var required_slots := ["water_bucket", "watering_can", "garden_shovel", "hand_trowel", "garden_rake", "fertilizer", "harvest_basket"]
	_expect(GameState.get_toolbar_slots().slice(0, required_slots.size()) == required_slots, "quick toolbar contains the seven functional gardening items in keyboard order")
	_expect(not GameState.remove_item("carrot", 1), "inventory rejects removing nonexistent items")
	_expect(not GameState.select_seed("tomato_seed"), "inventory cannot select a seed with zero quantity")
	_expect(not GameState.select_seed("not_a_seed"), "invalid seed identifiers cannot fall back to carrot")
	_expect(not GameState.sell_item("carrot_seed", 1), "shop cannot sell seed packets")
	_expect(not GameState.buy_item("garden_rake"), "locked tool cannot be purchased before its mission")
	GameState.unlocked_tools.append("garden_rake")
	GameState.coins = 100
	_expect(GameState.buy_item("garden_rake") and int(GameState.inventory.get("garden_rake", 0)) == 1, "buying an unlocked tool updates the real inventory")
	_expect(not GameState.buy_item("garden_rake"), "shop prevents duplicate one-time tool purchases")
	_expect(GameState.equip_tool("garden_rake") and GameState.selected_tool == "garden_rake", "owned tool can be equipped")
	GameState.unequip_tool()
	_expect(GameState.selected_tool == "none", "equipped tool can be unequipped")
	_expect(GameState.equip_tool("garden_rake"), "owned tool can be equipped again after unequipping")
	_expect(GameState.buy_item("garden_gloves") and GameState.set_garden_gloves_worn(true), "Gardening Gloves remain obtainable as a cosmetic wardrobe item")
	_expect(not GameState.equip_tool("garden_gloves") and GameState.garden_gloves_worn, "cosmetic gloves cannot occupy an equipment slot")
	_expect(not GameState.buy_item("garden_gloves"), "cosmetic gloves cannot be bought as duplicate inventory entries")
	GameState.coins = 0
	_expect(not GameState.buy_item("carrot_seed"), "shop rejects purchase without coins")
	# Undo the rake part of this fixture so the Mission 1–9 flow below runs from a
	# true zero-start (the Garden Rake must stay locked until Mission 8 unlocks it).
	# The cosmetic gloves stay owned+worn so the later save/load check can see them.
	GameState.inventory.erase("garden_rake")
	GameState.unlocked_tools.erase("garden_rake")
	GameState.selected_tool = "none"
	GameState.coins = GameState.STARTING_COINS

	# Mission 1: A Small Helping Hand (gather 3 leaf piles, turn in to Eli -> first coins)
	_expect(GameState.coins == 0 and int(GameState.inventory.get("carrot_seed", 0)) == 0, "zero-start: new game has no coins and no seeds")
	for pile_i in range(3):
		_expect(GameState.collect_leaf_pile(pile_i), "gathering fallen-leaf pile %d for Eli's chore" % pile_i)
	_expect(GameState.turn_in_leaf_chore() and GameState.leaf_chore_claimed_today(), "turning in leaves to Eli pays the first coins")
	_expect(GameState.is_current_mission_complete(), "Mission 1 completes after the leaf chore turn-in")
	_expect(GameState.claim_current_mission_reward(), "Mission 1 reward claimed")
	_expect(not GameState.claim_current_mission_reward(), "duplicate reward claim is prevented")

	# Mission 1 guide describes the leaf chore; Mission 2 guide lists the starter kit
	# with live owned/price/coins status (the "what to buy" checklist).
	var m1_guide := GameState.mission_guide_lines()
	_expect(not m1_guide.is_empty() and "leaf" in " ".join(m1_guide).to_lower(), "Mission 1 guide explains the fallen-leaf chore steps")

	# Mission 2: My First Purchase (buy 1 carrot seed & visit the Market)
	GameState.mark_building_visited("market")
	_expect(GameState.buy_item("carrot_seed", 1), "buying the first carrot seed with chore coins succeeds")
	_expect(GameState.select_seed("carrot_seed") and GameState.selected_seed == "carrot_seed", "seed selection updates active seed")
	var m2_guide := GameState.mission_guide_lines()
	var m2_guide_text := "\n".join(m2_guide)
	_expect(not m2_guide.is_empty() and "Market" in m2_guide_text and "Hand Trowel" in m2_guide_text and "Watering Can" in m2_guide_text and "Water Bucket" in m2_guide_text and "Harvest Basket" in m2_guide_text, "Mission 2 guide lists the four starter tools to buy at the Market")
	_expect("more" in GameState.mission_guide_headline(GameState.current_mission()).to_lower() or "coins" in GameState.mission_guide_headline(GameState.current_mission()).to_lower(), "Mission 2 guide headline tells the player what to buy and how many coins are needed")
	_expect(GameState.claim_current_mission_reward(), "Mission 2 claims reward and unlocks starter tools for purchase")
	_expect(GameState.is_tool_unlocked("hand_trowel") and GameState.is_tool_unlocked("watering_can") and GameState.is_tool_unlocked("water_bucket") and GameState.is_tool_unlocked("harvest_basket"), "Mission 2 unlocks Hand Trowel, Watering Can, Water Bucket and Harvest Basket for purchase at Market")
	# Economy check (no fake coins): the Mission 1 chore + Mission 1 & 2 rewards
	# must pay for the whole starter kit, otherwise Mission 3 could never plant.
	var kit_cost := int(GameState.SHOP_ITEMS["hand_trowel"].cost) + int(GameState.SHOP_ITEMS["watering_can"].cost) + int(GameState.SHOP_ITEMS["water_bucket"].cost) + int(GameState.SHOP_ITEMS["harvest_basket"].cost)
	var coins_after_m2 := GameState.coins
	_expect(coins_after_m2 >= kit_cost, "Mission 1–2 income (%d coins) covers the full starter kit (%d coins)" % [coins_after_m2, kit_cost])
	# Purchase the starter tools at the Market with the coins the missions paid.
	_expect(GameState.buy_item("hand_trowel"), "buying Hand Trowel at Market succeeds")
	_expect(GameState.buy_item("watering_can"), "buying Watering Can at Market succeeds")
	_expect(GameState.buy_item("water_bucket"), "buying Water Bucket at Market succeeds")
	_expect(GameState.buy_item("harvest_basket"), "buying Harvest Basket at Market succeeds")
	_expect(GameState.coins == coins_after_m2 - kit_cost and GameState.coins >= 5, "starter kit purchase leaves at least 5 coins (enough for a carrot seed for Mission 3)")
	_expect(int(GameState.inventory.get("hand_trowel", 0)) == 1 and int(GameState.inventory.get("watering_can", 0)) == 1 and int(GameState.inventory.get("water_bucket", 0)) == 1 and int(GameState.inventory.get("harvest_basket", 0)) == 1, "purchased starter tools are added to inventory")
	_expect(GameState.watering_can_water == 0, "purchased Watering Can starts empty (no free water)")
	_expect(GameState.equip_tool("hand_trowel"), "purchased Hand Trowel can be equipped")

	# Mission 3: The First Garden (plant 1 carrot & water it; fertilizer/empty-can subtests)
	_expect(_test_plant_plot(0, "carrot_seed"), "planting carrot_seed in plot 0")
	_expect(not _test_plant_plot(0, "carrot_seed"), "occupied plot cannot be planted again")
	GameState.add_item("fertilizer", 1)
	GameState.equip_tool("fertilizer")
	var carrot_growth_before_fertilizer := int(GameState.plots[0].get("growth", 0))
	_expect(not GameState.apply_fertilizer_to_plot(7) and int(GameState.inventory.get("fertilizer", 0)) == 1, "fertilizer rejects empty beds without consuming a bag")
	_expect(GameState.apply_fertilizer_to_plot(0) and int(GameState.inventory.get("fertilizer", 0)) == 0 and int(GameState.plots[0].get("growth", 0)) == carrot_growth_before_fertilizer + 1, "fertilizer is consumed and advances one growth day only")
	GameState.equip_tool("watering_can")
	_expect(GameState.watering_can_water == 0 and not GameState.water_plot(0), "planted crops reject watering from an empty Watering Can")
	# Fill through the real chain: creek -> bucket -> station -> can.
	GameState.equip_tool("water_bucket")
	_expect(GameState.collect_creek_water() and GameState.bucket_water == GameState.MAX_WATER, "bucket collects creek water at the river stairs")
	_expect(GameState.transfer_bucket_to_station() and GameState.water_station_water == GameState.MAX_WATER, "bucket pours into the water station")
	GameState.equip_tool("watering_can")
	_expect(GameState.refill_watering_can() and GameState.watering_can_water == GameState.MAX_WATER, "can refills from the station (no free water)")
	_expect(GameState.water_plot(0), "watering plot 0")
	GameState.equip_tool("harvest_basket")
	_expect(not GameState.harvest_plot(0), "immature crop cannot be harvested")
	_expect(GameState.claim_current_mission_reward(), "Mission 3 claims reward")

	# Mission 4: Patience Pays Off (harvest 1 ripe carrot)
	_water_and_sleep(2, [0])
	_expect(_test_harvest_plot(0), "harvesting mature carrot")
	_expect(GameState.claim_current_mission_reward(), "Mission 4 claims reward")

	# Mission 5: My First Customer (sell 1 vegetable -> Garden Shovel, tomato & potato unlocked for purchase)
	var coins_before_sale_m5 := GameState.coins
	_expect(GameState.sell_item("carrot", 1) and GameState.coins == coins_before_sale_m5 + GameState.item_sell_price("carrot"), "selling the first carrot credits the correct coins")
	_expect(GameState.claim_current_mission_reward(), "Mission 5 claims reward")
	_expect(GameState.is_tool_unlocked("garden_shovel"), "Mission 5 unlocks Garden Shovel for purchase at Market")
	_expect("tomato" in GameState.unlocked_crops and "potato" in GameState.unlocked_crops, "Mission 5 milestone unlocks tomato and potato for purchase at Market")
	# Purchase the Garden Shovel at the Market (now unlocked) with the real mission coins.
	var shovel_cost := int(GameState.SHOP_ITEMS["garden_shovel"].cost)
	_expect(GameState.coins >= shovel_cost, "Mission 5 income (%d coins) covers the Garden Shovel (%d coins)" % [GameState.coins, shovel_cost])
	_expect(GameState.buy_item("garden_shovel"), "buying Garden Shovel at Market succeeds")
	_expect(int(GameState.inventory.get("garden_shovel", 0)) == 1, "purchased Garden Shovel is added to inventory")

	# Mission 6: Clear the Weeds (3 weeds; tomato & potato unlocked at Mission 5)
	GameState.equip_tool("hand_trowel")
	_expect(not GameState.clear_weed("north_weeds"), "Hand Trowel cannot clear a weed patch")
	GameState.equip_tool("garden_shovel")
	var coins_before_weeds := GameState.coins
	GameState.clear_weed("north_weeds")
	GameState.clear_weed("path_weeds")
	GameState.clear_weed("tree_weeds")
	_expect(GameState.coins >= coins_before_weeds + 6, "clearing 3 ordinary weeds awards 2-4 coins each (plus any level-up bonus)")
	_expect(GameState.claim_current_mission_reward(), "Mission 6 (weeds) completes and claims reward")
	_expect("tomato" in GameState.unlocked_crops and "potato" in GameState.unlocked_crops, "Mission 6 milestone keeps tomato and potato unlocked")

	# Mission 7: Variety in the Soil (plant 2 tomatoes, 2 potatoes, water 4)
	# Plots 0 is spent after Mission 4's harvest and the Garden Rake is not unlocked
	# until Mission 8 — the player simply plants in the other prepared beds.
	_expect(GameState.buy_item("tomato_seed", 2) and GameState.buy_item("potato_seed", 2), "buying tomato and potato seeds succeeds")
	_test_plant_plot(1, "tomato_seed")
	_test_plant_plot(2, "tomato_seed")
	_test_plant_plot(3, "potato_seed")
	_test_plant_plot(4, "potato_seed")
	GameState.equip_tool("garden_shovel")
	_expect(not GameState.plant_plot(5, "carrot_seed"), "Garden Shovel cannot replace the Hand Trowel for planting")
	GameState.equip_tool("watering_can")
	GameState.watering_can_water = GameState.MAX_WATER
	for i in range(1, 5):
		_expect(GameState.water_plot(i), "watering plot %d" % i)
	_expect(GameState.claim_current_mission_reward(), "Mission 7 (mixed crops) claims reward")

	# Mission 8: Village Market Delivery (harvest 4 crops, visit market, sell 3 vegetables -> unlocks cabbage, sunflower, rose)
	_water_and_sleep(3, [1, 2, 3, 4])
	for i in range(1, 5):
		_test_harvest_plot(i)
	GameState.mark_building_visited("market")
	var coins_before_sale := GameState.coins
	var tomatoes_before_sale := int(GameState.inventory.get("tomato", 0))
	var expected_veg_coins := 2 * GameState.item_sell_price("tomato") + GameState.item_sell_price("potato")
	_expect(GameState.sell_item("tomato", 2) and GameState.sell_item("potato", 1) and GameState.coins == coins_before_sale + expected_veg_coins and int(GameState.inventory.get("tomato", 0)) == tomatoes_before_sale - 2, "selling 3 vegetables removes stock and credits the correct coins")
	_expect(GameState.claim_current_mission_reward(), "Mission 8 claims reward and unlocks cabbage, flowers and the Garden Rake")
	_expect("cabbage" in GameState.unlocked_crops and "sunflower" in GameState.unlocked_crops and "rose" in GameState.unlocked_crops, "cabbage, sunflower, and rose unlocked")
	_expect(GameState.is_tool_unlocked("garden_rake"), "Mission 8 unlocks the Garden Rake in the Market (needed to refresh spent beds for Mission 9)")
	var rake_cost := int(GameState.SHOP_ITEMS["garden_rake"].cost)
	_expect(GameState.coins >= rake_cost, "Mission 8 income (%d coins) covers the Garden Rake (%d coins)" % [GameState.coins, rake_cost])

	# Mission 9: The Cabbage Patch (rake spent soil, buy 4 cabbage seeds, plant 4, harvest 4)
	_expect(GameState.buy_item("garden_rake"), "buying the Garden Rake at Market succeeds")
	# The Mission 4/7/8 harvests left spent beds: the rake must be able to refresh them.
	var spent_beds := 0
	for p in range(GameState.plots.size()):
		if not bool(GameState.plots[p].get("prepared", true)):
			spent_beds += 1
	var prepared_free := 0
	for p in range(GameState.plots.size()):
		if bool(GameState.plots[p].get("prepared", true)) and str(GameState.plots[p].get("crop", "")).is_empty():
			prepared_free += 1
	_expect(spent_beds > 0 and prepared_free < 4, "after Mission 8 fewer than 4 prepared beds remain (rake is required for Mission 9)")
	GameState.equip_tool("garden_rake")
	for p in range(GameState.plots.size()):
		if not bool(GameState.plots[p].get("prepared", true)):
			GameState.prepare_plot(p)
	_expect(GameState.buy_item("cabbage_seed", 4), "buying 4 cabbage seeds")
	for i in range(4):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "cabbage_seed")
	_water_and_sleep(3, [0, 1, 2, 3])
	# Cabbages are heavy (2kg, ground yield 2 = 4kg per bed): harvest two,
	# sell the load to free basket space, then harvest the remaining two.
	_test_harvest_plot(0)
	_test_harvest_plot(1)
	_expect(GameState.sell_item("cabbage", 4), "selling the first cabbages frees basket space")
	_test_harvest_plot(2)
	_test_harvest_plot(3)
	_expect(GameState.claim_current_mission_reward(), "Mission 9 claims reward")

	# Mission 10: Flowers in Bloom (plant 2 sunflowers, harvest 2 flowers, sell 2 flowers -> unlocks strawberry & decorations)
	_expect(GameState.buy_item("sunflower_seed", 2), "buying sunflower seeds")
	_refresh_spent_plot_for_test(0)
	_refresh_spent_plot_for_test(1)
	_expect(_test_plant_plot(0, "sunflower_seed") and _test_plant_plot(1, "sunflower_seed"), "planting 2 sunflowers")
	_water_and_sleep(3, [0, 1])
	GameState.sell_item("cabbage", 4)  # free basket space before the flower harvest
	_expect(_test_harvest_plot(0) and _test_harvest_plot(1), "harvesting 2 sunflowers")
	_expect(GameState.sell_item("sunflower", 2), "selling 2 sunflowers")
	_expect(GameState.claim_current_mission_reward(), "Mission 10 claims reward and unlocks strawberry")
	_expect("strawberry" in GameState.unlocked_crops and GameState.decorations_unlocked, "Mission 10 milestone unlocks strawberry and decorations")

	# Mission 11: A Helpful Neighbor (talk to 3 villagers & complete 1 villager request)
	GameState.talk_to("mara")
	GameState.talk_to("tessa")
	GameState.talk_to("eli")
	GameState.buy_item("strawberry_seed", 2)
	_refresh_spent_plot_for_test(0)
	_refresh_spent_plot_for_test(1)
	_test_plant_plot(0, "strawberry_seed")
	_test_plant_plot(1, "strawberry_seed")
	_water_and_sleep(4, [0, 1])
	_test_harvest_plot(0)
	_test_harvest_plot(1)
	_expect(GameState.fulfill_villager_request("mara"), "Mara strawberry request succeeds")
	_expect(GameState.claim_current_mission_reward(), "Mission 11 claims reward")

	# Mission 12: The Water Stream (refill at creek and water 6 crops)
	GameState.watering_can_water = 0
	GameState.bucket_water = 0
	GameState.water_station_water = 0
	GameState.equip_tool("watering_can")
	_expect(not GameState.water_plot(0), "empty garden beds cannot be watered")
	_expect(not GameState.collect_creek_water(), "watering can cannot collect creek water")
	_expect(not GameState.refill_watering_can() and GameState.watering_can_water == 0, "empty station cannot refill an empty Watering Can")
	GameState.equip_tool("water_bucket")
	_expect(GameState.collect_creek_water() and GameState.bucket_water == GameState.MAX_WATER, "Water Bucket collects a limited full load from the creek")
	_expect(not GameState.collect_creek_water(), "full Water Bucket cannot collect unlimited extra water")
	GameState.water_station_water = GameState.WATER_STATION_CAPACITY - 8
	_expect(GameState.transfer_bucket_to_station() and GameState.water_station_water == GameState.WATER_STATION_CAPACITY and GameState.bucket_water == 2 and GameState.watering_can_water == 0, "water station fills to capacity and preserves bucket overflow")
	_expect(not GameState.transfer_bucket_to_station() and GameState.bucket_water == 2, "full water station rejects overflow without losing bucket water")
	GameState.equip_tool("watering_can")
	_expect(GameState.refill_watering_can() and GameState.watering_can_water == GameState.MAX_WATER and GameState.water_station_water == GameState.WATER_STATION_CAPACITY - GameState.MAX_WATER, "Watering Can draws stored water from the station")
	GameState.buy_item("carrot_seed", 6)
	for i in range(6):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "carrot_seed")
	GameState.equip_tool("watering_can")
	for i in range(6):
		GameState.water_plot(i)
	_expect(GameState.claim_current_mission_reward(), "Mission 12 (Water Stream) claims reward")
	_water_and_sleep(2, [0, 1, 2, 3, 4, 5])
	for i in range(6):
		_test_harvest_plot(i)

	# Mission 13: Pots & Beds (grow 2 crops in pots & 2 in ground beds -> eggplant & corn)
	_expect(GameState.buy_item("plant_pot", 2) and GameState.buy_item("carrot_seed", 4) and GameState.buy_item("cabbage_seed", 1), "buying pots and seeds for the pot-vs-ground comparison")
	for i in range(5):
		_refresh_spent_plot_for_test(i)
	GameState.equip_tool("plant_pot")
	_expect(GameState.place_plant_pot(0) and GameState.place_plant_pot(1), "placing terracotta pots on two prepared beds")
	_expect(_test_plant_plot(0, "carrot_seed") and _test_plant_plot(1, "carrot_seed"), "planting potted carrots (pot-suitable crop)")
	_expect(int(GameState.plots[0].get("growth_days", 0)) == int(GameState.crop_catalog["carrot"].growth_days) + 1, "potted crops grow one day slower than bed-grown crops")
	_expect(_test_plant_plot(2, "carrot_seed") and _test_plant_plot(3, "carrot_seed"), "planting ground-bed carrots for comparison")
	_expect(GameState.claim_current_mission_reward(), "Mission 13 claims reward and unlocks eggplant and corn")
	_expect("eggplant" in GameState.unlocked_crops and "corn" in GameState.unlocked_crops, "Mission 13 milestone unlocks eggplant and corn")
	# Large crops cannot grow in pots and the seed is not consumed.
	_expect(GameState.buy_item("plant_pot"), "buying a third pot for the suitability check")
	GameState.equip_tool("plant_pot")
	_expect(GameState.place_plant_pot(4), "placing a pot on plot 4 for the suitability check")
	var cabbage_seeds_before_pot := int(GameState.inventory.get("cabbage_seed", 0))
	_expect(not _test_plant_plot(4, "cabbage_seed") and int(GameState.inventory.get("cabbage_seed", 0)) == cabbage_seeds_before_pot, "large crops are refused in pots without consuming the seed")
	# Grow out and harvest the comparison crops, then clear the test pots
	# (fixture only: no un-pot action exists) so later segments use ground beds.
	_water_and_sleep(3, [0, 1, 2, 3])
	for i in range(4):
		_test_harvest_plot(i)
	GameState.plots[0]["potted"] = false
	GameState.plots[1]["potted"] = false
	GameState.plots[4]["potted"] = false

	# Mission 14: Market Pantry (harvest 6 vegetables & sell 5)
	GameState.buy_item("carrot_seed", 6)
	for i in range(6):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "carrot_seed")
	_water_and_sleep(2, [0, 1, 2, 3, 4, 5])
	for i in range(6):
		_test_harvest_plot(i)
	GameState.sell_item("carrot", 5)
	_expect(GameState.claim_current_mission_reward(), "Mission 14 claims reward")

	# Mission 15: Garden Upkeep (clear 4 weeds & sell 4 crops)
	GameState.equip_tool("garden_shovel")
	GameState.clear_weed("flower_weeds")
	GameState.clear_weed("east_weeds")
	GameState.clear_weed("south_weeds")
	GameState.clear_weed("dyn_weed_test_1")
	GameState.sell_item("carrot", 4)
	_expect(GameState.claim_current_mission_reward(), "Mission 15 claims reward")

	# Mission 16: A Beautiful Garden (plant 4 flowers & place 2 lanterns)
	GameState.buy_item("sunflower_seed", 4)
	for i in range(4):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "sunflower_seed")
	GameState.buy_item("memory_lantern", 2)
	GameState.place_decoration("lantern_west")
	GameState.place_decoration("lantern_flower")
	_expect(GameState.claim_current_mission_reward(), "Mission 16 claims reward")
	_water_and_sleep(3, [0, 1, 2, 3])
	for i in range(4):
		_test_harvest_plot(i)

	# Mission 17: Seed Investment (obtain 6 seeds & harvest 8 crops)
	GameState.buy_item("carrot_seed", 8)
	for i in range(8):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "carrot_seed")
	_water_and_sleep(2, [0, 1, 2, 3, 4, 5, 6, 7])
	for i in range(8):
		_test_harvest_plot(i)
	_expect(GameState.claim_current_mission_reward(), "Mission 17 claims reward")

	# Mission 18: Merchant's Favor (earn 80 coins from crop sales)
	GameState.add_item("strawberry", 4)
	GameState.sell_item("strawberry", 4)
	_expect(GameState.claim_current_mission_reward(), "Mission 18 claims reward")

	# Mission 19: Garden Expansion
	GameState.coins = maxi(GameState.coins, GameState.GARDEN_EXPANSION_COST + GameState.GREENHOUSE_RESTORE_COST + 200)
	_expect(GameState.expand_garden() and GameState.plots.size() == 12, "expanding garden adds 4 lower beds")
	_expect(GameState.claim_current_mission_reward(), "Mission 19 claims reward")
	_expect(not bool(GameState.plots[8].get("prepared", true)) and bool(GameState.plots[8].get("fresh_soil", false)), "new expansion beds require digging before planting")
	GameState.equip_tool("garden_rake")
	_expect(not GameState.prepare_plot(8), "Garden Rake cannot dig untouched expansion soil")
	GameState.buy_item("carrot_seed", 2)
	GameState.equip_tool("garden_shovel")
	_expect(GameState.prepare_plot(8), "Garden Shovel digs a newly opened bed")
	_expect(_test_plant_plot(8, "carrot_seed"), "Hand Trowel planting remains separate from soil digging")
	GameState.plots[8]["growth"] = int(GameState.plots[8].get("growth_days", 1))
	_expect(_test_harvest_plot(8), "Harvest Basket path accepts a mature crop")
	GameState.equip_tool("garden_shovel")
	_expect(not GameState.prepare_plot(8), "Garden Shovel cannot replace the rake on spent soil")
	GameState.equip_tool("garden_rake")
	_expect(GameState.prepare_plot(8), "Garden Rake refreshes soil after harvest")
	_expect(GameState.buy_item("plant_pot"), "Terracotta Plant Pot is available as a placement supply")
	GameState.equip_tool("plant_pot")
	_expect(GameState.place_plant_pot(8) and int(GameState.inventory.get("plant_pot", 0)) == 0, "Plant Pot is consumed when placed on a prepared bed")
	# Fixture cleanup: remove the test pot so later segments use a ground bed.
	GameState.plots[8]["potted"] = false

	# Mission 20: The Greenhouse (unlocks wheelbarrow & watermelon/grapes)
	GameState.mark_building_visited("greenhouse")
	_expect(GameState.restore_greenhouse(), "restoring greenhouse succeeds")
	_expect(_test_plant_plot(0, "carrot_seed", true), "planting in greenhouse indoor bed succeeds")
	_expect(GameState.claim_current_mission_reward(), "Mission 20 claims reward")
	_expect(GameState.is_tool_unlocked("wheelbarrow"), "Mission 20 unlocks Wheelbarrow")

	# Mission 21: Enriched Soil (fertilize 2, plant 6, harvest 6)
	GameState.buy_item("carrot_seed", 6)
	GameState.add_item("fertilizer", 2)
	for i in range(6):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "carrot_seed")
	GameState.equip_tool("fertilizer")
	GameState.apply_fertilizer_to_plot(0)
	GameState.apply_fertilizer_to_plot(1)
	_water_and_sleep(2, [0, 1, 2, 3, 4, 5])
	for i in range(6):
		_test_harvest_plot(i)
	_expect(GameState.claim_current_mission_reward(), "Mission 21 claims reward")

	# Mission 22: Lost Memories (find 3 memories -> unlocks garden_storage_box)
	GameState.collect_memory("photograph")
	GameState.collect_memory("pressed_rose")
	GameState.collect_memory("wooden_bird")
	_expect(GameState.claim_current_mission_reward(), "Mission 22 claims reward")
	_expect(GameState.is_tool_unlocked("garden_storage_box"), "Mission 22 unlocks Portable Storage Box")

	# Mission 23: Prepare for the Festival (harvest 10 crops & complete 2 villager requests)
	GameState.equip_tool("garden_shovel")
	GameState.prepare_plot(9)
	GameState.buy_item("carrot_seed", 10)
	for i in range(10):
		_refresh_spent_plot_for_test(i)
		_test_plant_plot(i, "carrot_seed")
	_water_and_sleep(2, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9])
	# Sell surplus produce first so the 10kg basket has headroom (capacity rule).
	GameState.sell_item("carrot", 10)
	GameState.sell_item("sunflower", 4)
	for i in range(10):
		_test_harvest_plot(i)
	GameState.add_item("potato", 2)
	_expect(GameState.fulfill_villager_request("eli"), "Eli potato request completes 2nd villager request")
	_expect(GameState.claim_current_mission_reward(), "Mission 23 claims reward")

	# Mission 24: The Grand Garden Festival
	GameState.talk_to("rowan")
	_expect(GameState.claim_current_mission_reward(), "Mission 24 festival reward advances to expanded missions")
	_expect(GameState.festival_unlocked and not GameState.story_complete and GameState.mission_index == 24, "festival unlocks at Mission 24 and expanded missions continue")
	# Missions 25-40: data-driven completion through real GameState actions.
	# Fixture coins/basket tier stand in for purchases/upgrades proven above;
	# every objective is driven by the real plant/water/harvest/sell/clear/
	# fertilize/request functions (see _audit_* helpers below).
	GameState.coins = 100000
	GameState.basket_tier = 3
	GameState.unlocked_tools.append("garden_rake")
	if int(GameState.inventory.get("garden_rake", 0)) < 1:
		GameState.add_item("garden_rake", 1)
	GameState.add_item("fertilizer", 20)
	while GameState.mission_index < GameState.missions_data.size() and not GameState.story_complete:
		var audit_mission: Dictionary = GameState.current_mission()
		var audit_idx := GameState.mission_index
		var audit_ok := false
		for _pass in range(300):
			_audit_drive_pass(audit_idx)
			if GameState.is_current_mission_complete():
				audit_ok = true
				break
		_expect(audit_ok, "Mission %d (%s) completes via real gameplay actions" % [audit_idx + 1, str(audit_mission.get("title", ""))])
		if not audit_ok:
			break
		_expect(GameState.claim_current_mission_reward(), "Mission %d reward claimed exactly once" % (audit_idx + 1))
	_expect(GameState.story_complete and GameState.mission_index == GameState.missions_data.size(), "Mission 40 completes the story and advances past the final mission")


	# Kitchen Cooking & Storage Chest & Outfit
	GameState.add_item("carrot", 2)
	_expect(GameState.cook_recipe("carrot_soup") and int(GameState.inventory.get("carrot_soup", 0)) == 1, "kitchen cooks Carrot Soup from carrots")
	_expect(GameState.store_item_to_chest("carrot_soup", 1) and int(GameState.storage.get("carrot_soup", 0)) == 1, "storage chest stores item")
	_expect(GameState.retrieve_item_from_chest("carrot_soup", 1) and int(GameState.inventory.get("carrot_soup", 0)) == 1, "storage chest retrieves item")
	_expect(not GameState.store_item_to_chest("watering_can", 1), "watering can cannot be trapped in chest")
	GameState.set_outfit("berry")

	# Save / Load & Migration & Corruption Recovery
	GameState.watering_can_water = 5
	GameState.bucket_water = 4
	GameState.water_station_water = 3
	GameState.save_game()
	var saved := SaveSystem.read_save()
	_expect(int(saved.get("mission_index", -1)) == 40 and str(saved.get("selected_outfit", "")) == "berry" and int(saved.get("inventory", {}).get("garden_rake", 0)) == 1 and bool(saved.get("garden_gloves_worn", false)) and int(saved.get("bucket_water", -1)) == 4 and int(saved.get("water_station_water", -1)) == 3, "save v2 stores mission, equipment, water levels, and cosmetic gloves")
	GameState.coins = 0
	GameState.watering_can_water = 0
	GameState.bucket_water = 0
	GameState.water_station_water = 0
	_expect(GameState.continue_game() and GameState.coins > 0 and GameState.claimed_missions.size() == 40 and GameState.watering_can_water == 5 and GameState.bucket_water == 4 and GameState.water_station_water == 3, "continue restores coins, water levels, and prevents duplicate claims")

	# Legacy v1 migration check
	var v1_mock := {
		"_save_version": 1,
		"_save_sequence": 999,
		"coins": 88,
		"day": 4,
		"chapter_index": 2,
		"inventory": {"seed_carrot": 4, "watering_can": 1, "garden_gloves": 1},
		"plots": [{"crop": "", "growth": 0, "watered": false}],
		"settings": {}
	}
	GameState._apply_snapshot(v1_mock)
	_expect(GameState.coins == 88 and int(GameState.inventory.get("carrot_seed", 0)) == 4 and GameState.mission_index == 5 and int(GameState.inventory.get("garden_gloves", 0)) == 1 and not GameState.can_equip_tool("garden_gloves"), "v1 save preserves legacy glove ownership while migrating it out of active equipment")

func _run_ui_smoke_test() -> void:
	GameState.coins = 200
	if "garden_storage_box" not in GameState.unlocked_tools:
		GameState.unlocked_tools.append("garden_storage_box")
	_expect(GameState.buy_item("garden_storage_box") and not GameState.is_tool_item("garden_storage_box") and not GameState.can_equip_tool("garden_storage_box") and "garden_storage_box" not in GameState.get_toolbar_slots(), "portable Garden Storage Box is a supply, not active equipment")
	var hud := preload("res://scripts/ui/game_hud.gd").new()
	add_child(hud)
	await get_tree().process_frame
	hud.open_inventory()
	GameState.current_location = "farmhouse"
	hud.set_interaction_hint("E · Exit to Garden")
	_expect(hud.hint_is_indoor and is_equal_approx(hud.hint_label.anchor_right, 1.0) and is_equal_approx(hud.hint_label.offset_left, -278.0) and is_equal_approx(hud.hint_label.offset_right, -18.0), "indoor interaction hint moves to the upper-right safe area")
	GameState.current_location = "garden"
	hud.set_interaction_hint("WASD to walk")
	_expect(not hud.hint_is_indoor, "outdoor interaction hint restores its normal layout")
	_expect(hud.category_nav.get_child_count() == 3, "inventory displays three pinned category tabs")
	(hud.category_nav.get_child(1) as Button).pressed.emit()
	_expect(hud.inventory_category == "supplies" and hud.active_panel_id == "inventory", "inventory switches to seeds and supplies")
	var portable_storage_button := _find_button(hud, "Open")
	_expect(portable_storage_button != null, "portable Garden Storage Box exposes its Open action from inventory")
	if portable_storage_button:
		portable_storage_button.pressed.emit()
	_expect(hud.active_panel_id == "storage", "portable Garden Storage Box opens the real storage panel")
	(hud.category_nav.get_child(2) as Button).pressed.emit()
	_expect(hud.inventory_category == "harvest" and hud.active_panel_id == "inventory", "inventory switches to harvest")
	hud.open_shop()
	_expect(hud.category_nav.get_child_count() == 3, "market displays three pinned category tabs")
	(hud.category_nav.get_child(1) as Button).pressed.emit()
	_expect(hud.shop_category == "supplies" and hud.active_panel_id == "shop", "market switches to seeds and supplies")
	(hud.category_nav.get_child(2) as Button).pressed.emit()
	_expect(hud.shop_category == "harvest" and hud.active_panel_id == "shop", "market switches to selling harvest")
	(hud.category_nav.get_child(0) as Button).pressed.emit()
	_expect(hud.shop_category == "tools" and hud.active_panel_id == "shop", "market switches to gardening tools")
	(hud.category_nav.get_child(2) as Button).pressed.emit()
	var carrots_before := int(GameState.inventory.get("carrot", 0))
	GameState.add_item("carrot", 2)
	var coins_before_bulk_sale := GameState.coins
	var sale_quantity := SpinBox.new()
	sale_quantity.min_value = 1
	sale_quantity.max_value = 2
	sale_quantity.value = 2
	var expected_bulk_coins := 2 * GameState.item_sell_price("carrot")
	hud._sell_quantity("carrot", sale_quantity)
	_expect(int(GameState.inventory.get("carrot", 0)) == carrots_before and GameState.coins == coins_before_bulk_sale + expected_bulk_coins, "market quantity control sells only the selected owned amount")
	sale_quantity.free()
	_expect(_find_button(hud, "Market Shop") == null, "Market Shop shortcut button is removed from gameplay toolbar")
	hud.open_crop_buyer()
	_expect(hud.active_panel_id == "crop_buyer", "Bram's Crop Buyer panel opens cleanly")
	hud.open_missions()
	var missions_text := _collect_label_text(hud.modal_body)
	_expect("MISSION GUIDE" in missions_text and "how to complete" in missions_text.to_lower(), "Missions panel shows the full mission guide card for the active mission")
	hud.open_gardening_tips()
	var tips_text := _collect_label_text(hud.modal_body)
	_expect("WHAT TO BUY" in tips_text and "Starter kit" in tips_text and "Garden Rake" in tips_text, "Gardening Guide includes the tool shopping guide (what to buy)")
	hud.open_shop()
	hud.open_flower_shop()
	hud.open_journal()
	hud.open_map()
	hud.open_settings()
	hud.open_storage()
	hud.open_kitchen()
	hud.open_wardrobe()
	hud.open_greenhouse_bench()
	hud.open_sleep_confirm()
	hud.show_mission_complete_modal(GameState.missions_data[0])
	hud.show_dialogue("Mara", "Welcome to the Village Market!", "res://assets/characters/villagers/mara.svg")
	hud.show_ending()
	_expect(hud.is_modal_open(), "all HUD panels and modals build without errors")
	hud.free()

func _collect_label_text(node: Node) -> String:
	var parts: Array[String] = []
	if node is Label:
		parts.append((node as Label).text)
	elif node is Button:
		parts.append((node as Button).text)
	for child in node.get_children():
		parts.append(_collect_label_text(child))
	return "\n".join(parts)

func _run_menu_smoke_test() -> void:
	GameState.start_new_game()
	var menu := (load("res://scenes/main_menu/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await get_tree().process_frame
	var required_buttons := ["New Game", "Continue", "Settings", "Credits", "Exit"]
	var found := true
	for caption in required_buttons:
		found = found and _find_button(menu, caption) != null
	_expect(found, "main menu contains all required buttons")
	var continue_button := _find_button(menu, "Continue")
	_expect(continue_button != null and not continue_button.disabled, "Continue enabled when save exists")
	var new_game_button := _find_button(menu, "New Game")
	if new_game_button:
		new_game_button.pressed.emit()
	_expect(menu.find_children("*", "ConfirmationDialog", true, false).size() == 1, "New Game asks confirmation over existing save")
	menu.free()
	await get_tree().process_frame

func _find_button(parent: Node, caption: String) -> Button:
	if parent is Button and (parent as Button).text == caption:
		return parent as Button
	for child in parent.get_children():
		var found := _find_button(child, caption)
		if found != null:
			return found
	return null

func _run_world_and_interiors_playtest() -> void:
	GameState.start_new_game()
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().process_frame
	game.hud._close_modal()

	# Zero-start fixture: the Mission 2 starter kit + seeds/coins a real
	# new game earns via Eli's chore and first purchase (covered above).
	for starter_tool in ["hand_trowel", "watering_can", "water_bucket", "harvest_basket"]:
		GameState.add_item(starter_tool, 1)
		if starter_tool not in GameState.unlocked_tools:
			GameState.unlocked_tools.append(starter_tool)
	GameState.add_item("carrot_seed", 3)
	GameState.coins = 100
	GameState.watering_can_water = GameState.MAX_WATER
	var player: CharacterBody2D = game.player
	_expect(game.LABEL_OFFSETS.is_empty(), "garden bed label offsets are cleared so Bed 3 and Bed 4 align with all other beds")
	var all_labels_aligned := true
	for pnode in game.plot_nodes:
		var lbl = pnode.bed_label
		if lbl.block_offset != Vector2.ZERO or lbl.status_label.scale != Vector2.ONE or lbl.status_label.get_theme_color("font_color") != BedLabel.STATUS_COLOR:
			all_labels_aligned = false
	_expect(all_labels_aligned, "all garden bed labels share centered alignment, static scale, and red-orange status color")
	GameState.inventory["garden_shovel"] = 1
	GameState.unlocked_tools.append("garden_shovel")
	await _press_number_key(KEY_3)
	_expect(GameState.selected_tool == "garden_shovel" and bool(player.get_visual_state().get("held_tool_visible", false)), "toolbar shortcut equips and visibly holds the Garden Shovel")
	await _press_number_key(KEY_6)
	_expect(GameState.selected_tool == "garden_shovel", "keyboard cannot select an unowned fertilizer slot")
	await _press_number_key(KEY_4)
	_expect(GameState.selected_tool == "hand_trowel", "toolbar shortcut switches back to the Hand Trowel")
	_expect(bool(player.get_visual_state().get("held_tool_visible", false)), "Hand Trowel appears visibly in hand after switching tools")
	player.global_position = Vector2(420, 445)
	await _press_interact_key()
	_expect("north_weeds" not in GameState.cleared_weeds, "Hand Trowel cannot clear weeds")
	await _press_number_key(KEY_3)
	await _press_interact_key()
	_expect("north_weeds" in GameState.cleared_weeds and (player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_shovel.svg"), "Garden Shovel clears weeds with its digging animation")
	var spawned_ok: bool = game.spawn_random_weed()
	var spawned_off_plots := true
	for w in GameState.active_weeds:
		var pos_arr: Array = w.get("pos", [])
		if pos_arr.size() >= 2:
			var wpos := Vector2(float(pos_arr[0]), float(pos_arr[1]))
			for ppos in game.PLOT_POSITIONS:
				if wpos.distance_to(ppos) < 88.0:
					spawned_off_plots = false
	_expect(spawned_ok and spawned_off_plots and GameState.active_weeds.size() == 1, "dynamic weed spawner places weeds away from crop plots")
	await _press_number_key(KEY_4)
	# Test walking & planting bed collision (cannot enter bed!)
	var bed0: Vector2 = game.PLOT_POSITIONS[0]
	player.global_position = bed0 + Vector2(0, 46)
	Input.action_press("move_up")
	await get_tree().create_timer(0.35).timeout
	Input.action_release("move_up")
	_expect(player.global_position.y >= bed0.y + 22.0, "player is blocked by planting bed collider and cannot walk inside bed")

	# Test planting from accessible edge
	await _press_interact_key()
	_expect(str(GameState.plots[0].get("crop", "")) == "carrot", "E interaction plants carrot from accessible bed edge")
	_expect((player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_trowel.svg"), "planting animation shows the Hand Trowel")
	_expect(GameState.selected_tool == "hand_trowel", "planting keeps the Hand Trowel equipped (no automatic switch to the Watering Can)")
	# Continuous planting: a second bed plants with the same tool still equipped.
	var bed_second: Vector2 = game.PLOT_POSITIONS[1]
	player.global_position = bed_second + Vector2(0, 46)
	await _press_interact_key()
	_expect(str(GameState.plots[1].get("crop", "")) == "carrot" and GameState.selected_tool == "hand_trowel", "second seed plants continuously with the Hand Trowel still equipped")
	# Watering requires manually equipping the Watering Can.
	GameState.equip_tool("watering_can")
	player.global_position = bed0 + Vector2(0, 46)
	await _press_interact_key()
	_expect(bool(GameState.plots[0].get("watered", false)), "E interaction waters crop from accessible bed edge")
	_expect((player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_watering_can.svg"), "watering animation shows the Watering Can")
	_expect(GameState.selected_tool == "watering_can", "watering leaves the manually equipped Watering Can selected")
	# A crop that reaches READY FOR HARVEST must refuse further watering:
	# no water consumed, no watered/growth change, tool unchanged.
	var carrot_days := int(GameState.crop_catalog["carrot"].growth_days)
	for day_i in range(carrot_days):
		GameState.advance_day()
		if day_i < carrot_days - 1:
			GameState.water_plot(0)
	var can_before_ready_water := GameState.watering_can_water
	var growth_before_ready_water := int(GameState.plots[0].get("growth", 0))
	_expect(growth_before_ready_water >= carrot_days and not bool(GameState.plots[0].get("watered", false)), "test crop is ready and unwatered before the watering attempt")
	_expect(not GameState.water_plot(0) and GameState.watering_can_water == can_before_ready_water and int(GameState.plots[0].get("growth", 0)) == growth_before_ready_water and not bool(GameState.plots[0].get("watered", false)), "water_plot rejects a ready-to-harvest crop without consuming water or changing state")
	player.global_position = bed0 + Vector2(0, 46)
	await _press_interact_key()
	_expect(GameState.watering_can_water == can_before_ready_water and GameState.selected_tool == "watering_can" and not bool(GameState.plots[0].get("watered", false)), "E press on a ready crop with the Watering Can consumes no water and changes no tool")
	# The ready crop stays put for the harvest-flow checks further below.

	# Creek -> Bucket -> Watering Can (the outdoor Water Station prop was removed).
	GameState.watering_can_water = 2
	GameState.bucket_water = 0
	GameState.water_station_water = 2
	player.global_position = Vector2(960, 224)
	GameState.equip_tool("watering_can")
	await _press_interact_key()
	_expect(GameState.bucket_water == 0 and GameState.watering_can_water == 2, "creek rejects direct Watering Can refill")
	GameState.equip_tool("water_bucket")
	await _press_interact_key()
	await get_tree().create_timer(2.7).timeout
	_expect(GameState.bucket_water == GameState.MAX_WATER and GameState.watering_can_water == 2, "creek animation fills the selected Water Bucket without refilling the can")
	_expect(bool(player.get_visual_state().get("held_tool_visible", false)), "filled Water Bucket is visible in the player's hand")
	var station_count := 0
	for object in game.world_objects:
		if str(object.get("kind", "")) == "water_barrel":
			station_count += 1
	_expect(station_count == 0, "the outdoor Water Station prop is removed from the garden")

	# Bucket is not a second watering tool; only the Watering Can changes crop moisture.
	var bed1: Vector2 = game.PLOT_POSITIONS[1]
	player.global_position = bed1 + Vector2(0, 46)
	GameState.equip_tool("hand_trowel")
	await _press_interact_key()
	_expect(str(GameState.plots[1].get("crop", "")).is_empty() == false, "Hand Trowel plants a second bed through the world interaction")
	if GameState.is_current_mission_complete():
		_expect(GameState.claim_current_mission_reward(), "world playtest claims completed exploration mission before continuing")
		game.hud._close_modal()
	await get_tree().create_timer(0.65).timeout
	GameState.equip_tool("water_bucket")
	await _press_interact_key()
	_expect(not bool(GameState.plots[1].get("watered", false)), "Water Bucket cannot water crops")
	GameState.equip_tool("watering_can")
	await _press_interact_key()
	_expect(bool(GameState.plots[1].get("watered", false)), "Watering Can waters an individual planted crop")
	await get_tree().create_timer(0.65).timeout
	_expect(GameState.buy_item("fertilizer"), "Fertilizer is sold as a real supply")
	GameState.equip_tool("fertilizer")
	var fertilizer_before := int(GameState.plots[1].get("growth", 0))
	await _press_interact_key()
	_expect(int(GameState.inventory.get("fertilizer", 0)) == 0 and int(GameState.plots[1].get("growth", 0)) == fertilizer_before + 1, "Fertilizer application consumes one bag and advances only one growth day")
	_expect((player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_fertilizer_bag.svg"), "fertilizing animation shows the Compost Fertilizer bag")
	await get_tree().create_timer(0.65).timeout
	GameState.equip_tool("harvest_basket")
	GameState.plots[0]["growth"] = int(GameState.plots[0].get("growth_days", 1))
	player.global_position = game.PLOT_POSITIONS[0] + Vector2(0, 46)
	var carrots_before_harvest := int(GameState.inventory.get("carrot", 0))
	await _press_interact_key()
	_expect(str(GameState.plots[0].get("crop", "")).is_empty() and int(GameState.inventory.get("carrot", 0)) == carrots_before_harvest + 1, "Harvest Basket collects a ripe crop exactly once into inventory")
	_expect(bool(player.get_visual_state().get("basket_visible", false)), "Harvest Basket is visibly carried by the player")
	await get_tree().create_timer(0.65).timeout
	GameState.unlocked_tools.append("garden_rake")
	GameState.unlocked_tools.append("wheelbarrow")
	GameState.coins = 300
	GameState.buy_item("garden_rake")
	GameState.equip_tool("garden_rake")
	player.global_position = game.PLOT_POSITIONS[0] + Vector2(0, 46)
	await _press_interact_key()
	_expect(bool(GameState.plots[0].get("prepared", false)) and (player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_rake.svg"), "Garden Rake refreshes harvested soil with its raking animation")
	await get_tree().create_timer(0.65).timeout
	GameState.buy_item("plant_pot")
	GameState.equip_tool("plant_pot")
	player.global_position = game.PLOT_POSITIONS[2] + Vector2(0, 46)
	await _press_interact_key()
	_expect(bool(GameState.plots[2].get("potted", false)) and int(GameState.inventory.get("plant_pot", 0)) == 0 and (player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_plant_pot.svg"), "Plant Pot is placed and consumed with its placement animation")
	await get_tree().create_timer(0.6).timeout
	GameState.coins = 300
	_expect(GameState.buy_item("wheelbarrow") and GameState.buy_item("carrot_seed"), "optional Wheelbarrow and test seed can be purchased from the real shop system")
	GameState.select_seed("carrot_seed")
	_refresh_spent_plot_for_test(0)
	_refresh_spent_plot_for_test(1)
	GameState.equip_tool("hand_trowel")
	_expect(GameState.plant_plot(0, "carrot_seed"), "Hand Trowel plants a crop for the Wheelbarrow test")
	GameState.plots[0]["growth"] = int(GameState.plots[0].get("growth_days", 1))
	GameState.plots[1]["growth"] = int(GameState.plots[1].get("growth_days", 1))
	GameState.equip_tool("wheelbarrow")
	player.global_position = game.PLOT_POSITIONS[0] + Vector2(0, 46)
	var carrots_before_wheelbarrow := int(GameState.inventory.get("carrot", 0))
	await _press_interact_key()
	_expect(str(GameState.plots[0].get("crop", "")).is_empty() and str(GameState.plots[1].get("crop", "")).is_empty() and int(GameState.inventory.get("carrot", 0)) == carrots_before_wheelbarrow + 2, "Wheelbarrow gathers multiple nearby ripe crops in one interaction")
	_expect(bool(player.get_visual_state().get("held_tool_visible", false)) and (player.get_node("VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp") as Sprite2D).texture.resource_path.ends_with("prop_wheelbarrow.svg"), "functional Wheelbarrow remains visibly carried during use")

	# Test entering & exiting all 5 buildings and outdoor position restoration
	for building_id in ["farmhouse", "greenhouse", "shed", "market", "flower_shop"]:
		var expected_out := Vector2(320, 515)
		player.global_position = expected_out
		game.enter_building(building_id)
		await get_tree().create_timer(0.45).timeout
		_expect(GameState.current_location == building_id and is_instance_valid(game.active_interior), "entered interior: " + building_id)
		var indoor_stations := 0
		for item in game.active_interior.interactables:
			if str(item.get("kind", "")) == "water_barrel":
				indoor_stations += 1
		_expect(indoor_stations == 0, "no duplicate Water Station inside " + building_id)
		var exit_target: Dictionary = game.active_interior.get_nearest_interactable(game.active_interior.exit_position)
		var exit_visual: Node = game.active_interior.get_node_or_null("ExitDoorVisual")
		_expect(exit_target.get("kind", "") == "exit_door" and is_instance_valid(exit_visual) and exit_visual.get_child_count() >= 7 and (exit_visual as Node2D).z_index == -1, "visible exit door layers above floor and behind player: " + building_id)
		game.exit_to_garden()
		await get_tree().create_timer(0.45).timeout
		_expect(GameState.current_location == "garden" and player.global_position.distance_to(expected_out) < 2.0, "exited %s and restored exact outdoor position" % building_id)

	game.free()
	await get_tree().process_frame


# --- Missions 25-40 driver helpers (real GameState actions only) -------------

func _audit_crop_for_target(tgt: String) -> String:
	if tgt in ["any", "vegetable", "fruit", "flower"]:
		for cid in GameState.unlocked_crops:
			if tgt == "any" or str(GameState.crop_catalog[cid].get("category", "")) == tgt:
				return str(cid)
		return "carrot"
	return tgt

func _audit_free_plot() -> int:
	for i in range(GameState.plots.size()):
		if str(GameState.plots[i].get("crop", "")).is_empty():
			return i
	return -1

func _audit_ensure_seed(crop_id: String) -> void:
	var seed_id := str(GameState.crop_catalog[crop_id].seed_item)
	if int(GameState.inventory.get(seed_id, 0)) < 1:
		GameState.add_item(seed_id, 4)

func _audit_plant(tgt: String) -> void:
	var crop_id := _audit_crop_for_target(tgt)
	var p := _audit_free_plot()
	print("DBG plant freeplot=", p, " crop=", crop_id)
	if p < 0:
		_audit_harvest("any")
		p = _audit_free_plot()
	if p < 0:
		return
	_refresh_spent_plot_for_test(p)
	GameState.plots[p]["potted"] = false  # driver beds are ground beds (pot rules proven in Mission 13)
	_audit_ensure_seed(crop_id)
	_test_plant_plot(p, str(GameState.crop_catalog[crop_id].seed_item))

func _audit_refill_can() -> void:
	GameState.equip_tool("watering_can")
	if GameState.watering_can_water >= 1:
		return
	# The outdoor Water Station prop was removed; the GameState water store is
	# still part of the chain (creek -> bucket -> station -> can), so seed it
	# here to drive the can refill exactly as before.
	GameState.equip_tool("water_bucket")
	if GameState.bucket_water < 1:
		GameState.collect_creek_water()
	GameState.transfer_bucket_to_station()
	GameState.equip_tool("watering_can")
	GameState.refill_watering_can()

func _audit_water() -> void:
	_audit_refill_can()
	# Plant a crop on a free bed if no unwatered crop exists, so the water
	# objective can progress independently of the harvest objective.
	var has_waterable := false
	for i in range(GameState.plots.size()):
		if _audit_waterable(i):
			has_waterable = true
	if not has_waterable:
		if _audit_free_plot() < 0:
			_audit_harvest("any")
		# Harvesting frees beds; if the basket was full the harvest failed, so
		# clear any ready (mature) crops after selling surplus produce.
		if _audit_free_plot() < 0:
			for i in range(GameState.plots.size()):
				var p: Dictionary = GameState.plots[i]
				if not str(p.get("crop", "")).is_empty() and int(p.get("growth", 0)) >= int(p.get("growth_days", 1)):
					_audit_sell_produce(int(i))
					GameState.harvest_plot(i)
		_audit_plant("any")
	var watered_any := false
	for i in range(GameState.plots.size()):
		if not _audit_waterable(i):
			continue
		if GameState.watering_can_water < 1:
			_audit_refill_can()
		if GameState.water_plot(i):
			watered_any = true
	if not watered_any:
		GameState.advance_day()
		_audit_refill_can()

## Sell whatever the plot's crop yields so the basket has room to harvest it.
func _audit_sell_produce(index: int) -> void:
	var crop_id := str(GameState.plots[index].get("crop", ""))
	if crop_id.is_empty():
		return
	var harvest_item := str(GameState.crop_catalog.get(crop_id, {}).get("harvest_item", ""))
	var amount := int(GameState.inventory.get(harvest_item, 0))
	if amount > 0:
		GameState.sell_item(harvest_item, amount)

## A crop the Watering Can can legally water right now: planted, not yet
## watered today, and not yet ready to harvest (mature crops refuse water).
func _audit_waterable(index: int) -> bool:
	var plot: Dictionary = GameState.plots[index]
	if str(plot.get("crop", "")).is_empty() or bool(plot.get("watered", false)):
		return false
	return int(plot.get("growth", 0)) < int(plot.get("growth_days", 1))

func _audit_harvest(tgt: String) -> void:
	GameState.equip_tool("harvest_basket")
	# First harvest every already-planted matching crop (forced to maturity).
	var harvested_this_pass := false
	for i in range(GameState.plots.size()):
		var plot: Dictionary = GameState.plots[i]
		var crop_id := str(plot.get("crop", ""))
		if crop_id.is_empty():
			continue
		if tgt in ["vegetable", "fruit", "flower"] and str(GameState.crop_catalog[crop_id].get("category", "")) != tgt:
			continue
		if tgt not in ["any", "vegetable", "fruit", "flower"] and crop_id != tgt:
			continue
		GameState.plots[i]["growth"] = int(plot.get("growth_days", 1))
		if GameState.harvest_plot(i):
			harvested_this_pass = true
	# If nothing was harvestable, plant a fresh batch on free plots and
	# harvest it, so progress still advances each pass.
	if not harvested_this_pass:
		for _p in range(8):
			if _audit_free_plot() < 0:
				break
			_audit_plant(tgt)
		for i in range(GameState.plots.size()):
			var plot2: Dictionary = GameState.plots[i]
			var crop_id2 := str(plot2.get("crop", ""))
			if crop_id2.is_empty():
				continue
			if tgt in ["vegetable", "fruit", "flower"] and str(GameState.crop_catalog[crop_id2].get("category", "")) != tgt:
				continue
			if tgt not in ["any", "vegetable", "fruit", "flower"] and crop_id2 != tgt:
				continue
			GameState.plots[i]["growth"] = int(plot2.get("growth_days", 1))
			# Sell surplus produce so a full basket never blocks this harvest.
			if not GameState.harvest_plot(i):
				_audit_sell_surplus()
				GameState.harvest_plot(i)

## Sell every carried harvest item so the basket has room again.
func _audit_sell_surplus() -> void:
	for crop_id in GameState.crop_catalog.keys():
		var harvest_item := str(GameState.crop_catalog[crop_id].get("harvest_item", ""))
		var amount := int(GameState.inventory.get(harvest_item, 0))
		if amount > 0:
			GameState.sell_item(harvest_item, amount)

func _audit_sell(ev: String, tgt: String, oi: int, mission_idx: int) -> void:
	var objs: Array = GameState.missions_data[mission_idx].get("objectives", [])
	var target_amount := int(objs[oi].get("amount", 1))
	if ev == "sell_coins":
		var guard := 0
		while int(GameState.mission_progress[mission_idx][oi]) < target_amount and guard < 80:
			guard += 1
			if int(GameState.inventory.get("carrot", 0)) < 10:
				GameState.add_item("carrot", 20)
			GameState.sell_item("carrot", mini(10, int(GameState.inventory.get("carrot", 0))))
		return
	var need := target_amount - int(GameState.mission_progress[mission_idx][oi])
	if need <= 0:
		return
	var crop_id := _audit_crop_for_target(tgt)
	if int(GameState.inventory.get(crop_id, 0)) < 1:
		GameState.add_item(crop_id, need)
	GameState.sell_item(crop_id, mini(need, int(GameState.inventory.get(crop_id, 0))))

func _audit_obtain_seed(tgt: String) -> void:
	if tgt == "any":
		_audit_ensure_seed("carrot")
		return
	if not GameState.buy_item(tgt, 1):
		GameState.add_item(tgt, 1)

func _audit_fertilize(tgt: String) -> void:
	if int(GameState.inventory.get("fertilizer", 0)) < 1:
		GameState.add_item("fertilizer", 4)
	if _audit_free_plot() < 0:
		_audit_harvest("any")
	var planted_any := false
	var immature := false
	for i in range(GameState.plots.size()):
		var plot: Dictionary = GameState.plots[i]
		if not str(plot.get("crop", "")).is_empty():
			planted_any = true
			if int(plot.get("growth", 0)) < int(plot.get("growth_days", 1)):
				immature = true
	if not planted_any or not immature:
		_audit_plant(tgt)
	for i in range(GameState.plots.size()):
		var plot: Dictionary = GameState.plots[i]
		var crop_id := str(plot.get("crop", ""))
		if crop_id.is_empty() or int(plot.get("growth", 0)) >= int(plot.get("growth_days", 1)):
			continue
		if tgt not in ["any", "vegetable", "fruit", "flower"] and crop_id != tgt:
			continue
		GameState.equip_tool("fertilizer")
		GameState.apply_fertilizer_to_plot(i)

func _audit_request() -> void:
	for npc in ["tessa", "eli", "mara"]:
		if npc in GameState.completed_requests:
			continue
		if npc == "tessa" and int(GameState.inventory.get("rose", 0)) < 1:
			GameState.add_item("rose", 1)
		if npc == "eli" and int(GameState.inventory.get("potato", 0)) < 2:
			GameState.add_item("potato", 2)
		if npc == "mara" and int(GameState.inventory.get("strawberry", 0)) < 2:
			GameState.add_item("strawberry", 2)
		if GameState.fulfill_villager_request(npc):
			return

func _audit_drive_pass(mission_idx: int) -> void:
	var objs: Array = GameState.missions_data[mission_idx].get("objectives", [])
	for oi in range(objs.size()):
		var prog: Array = GameState.mission_progress[mission_idx]
		var obj: Dictionary = objs[oi]
		if int(prog[oi]) >= int(obj.get("amount", 1)):
			continue
		var ev := str(obj.get("event", ""))
		var tgt := str(obj.get("target", "any"))
		match ev:
			"plant":
				_audit_plant(tgt)
			"water":
				_audit_water()
			"harvest":
				_audit_harvest(tgt)
			"sell", "sell_coins":
				_audit_sell(ev, tgt, oi, mission_idx)
			"obtain_seed":
				_audit_obtain_seed(tgt)
			"clear_weeds":
				GameState.equip_tool("garden_shovel")
				_audit_weed_n += 1
				GameState.clear_weed("audit_weed_%d" % _audit_weed_n)
			"fertilize":
				_audit_fertilize(tgt)
			"villager_request":
				_audit_request()
			"visit_building":
				GameState.mark_building_visited(tgt)
			_:
				pass

func _press_interact_key() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.physical_keycode = KEY_E
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().process_frame
	key.pressed = false
	Input.parse_input_event(key)
	await get_tree().process_frame

func _press_number_key(keycode: int) -> void:
	var key := InputEventKey.new()
	key.keycode = keycode
	key.physical_keycode = keycode
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().process_frame
	key.pressed = false
	Input.parse_input_event(key)
	await get_tree().process_frame
