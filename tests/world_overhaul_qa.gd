extends Node
## End-to-end gameplay verification for the overhauled world.
## Drives the REAL scene: character facing, tool workflows, water chain,
## plant -> grow -> harvest, interiors, and mission progress.

var failures: Array[String] = []

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("qa_" + str(OS.get_process_id())))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	# Zero-start fixture: earn the starter kit through the real M1->M2 path
	# (leaf-chore coins -> first seed purchase -> Mission 2 claim unlocks -> Market purchase)
	GameState.collect_leaf_pile(0)
	GameState.collect_leaf_pile(1)
	GameState.collect_leaf_pile(2)
	GameState.turn_in_leaf_chore()
	GameState.claim_current_mission_reward()
	GameState.mark_building_visited("market")
	GameState.buy_item("carrot_seed", 1)
	GameState.claim_current_mission_reward()
	# Purchase the starter tools at the Market (now unlocked by Mission 2)
	GameState.coins = 105  # 20+45+15+25 = 105 for all four tools
	GameState.buy_item("hand_trowel")
	GameState.buy_item("watering_can")
	GameState.buy_item("water_bucket")
	GameState.buy_item("harvest_basket")
	_expect(int(GameState.inventory.get("hand_trowel", 0)) == 1 and int(GameState.inventory.get("watering_can", 0)) == 1 and int(GameState.inventory.get("water_bucket", 0)) == 1 and int(GameState.inventory.get("harvest_basket", 0)) == 1 and GameState.watering_can_water == 0, "zero-start QA fixture purchased the Mission 2 starter kit with an empty can")
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().create_timer(0.4).timeout
	var player = game.player

	# ---- Phase 1: character facing in all four directions ----------------
	for entry in [[Vector2.DOWN, "front"], [Vector2.UP, "back"], [Vector2.LEFT, "left"], [Vector2.RIGHT, "right"]]:
		var dir: Vector2 = entry[0]
		var expected: String = entry[1]
		player.walk_direction = dir
		player._resolve_facing_name(true)
		_expect(player.facing_name == expected, "facing %s -> %s" % [str(dir), expected])
	var left_state: Dictionary = _facing_state(player, Vector2.LEFT)
	_expect(float(left_state.rig_scale_x) < 0.0, "walking left mirrors the whole body")
	_expect(str(left_state.facing) == "left", "left facing uses the side rig")

	# ---- Phase 3: tools and the water chain ------------------------------
	var bed_index := GameState.plots.size() - 1
	_expect(bed_index >= 0, "garden exposes at least one bed")
	GameState.prepare_plot(bed_index)
	if not bool(GameState.plots[bed_index].get("prepared", true)):
		GameState.equip_tool("garden_rake")
		GameState.prepare_plot(bed_index)
	GameState.equip_tool("water_bucket")
	GameState.bucket_water = 0
	_expect(GameState.collect_creek_water(), "creek fills the Water Bucket")
	_expect(GameState.bucket_water == GameState.MAX_WATER, "bucket reaches full capacity")
	_expect(GameState.transfer_bucket_to_station(), "bucket pours into the water station")
	_expect(GameState.water_station_water == GameState.MAX_WATER, "station stores the bucket load")
	_expect(GameState.bucket_water == 0, "bucket empties into the station")
	GameState.equip_tool("watering_can")
	GameState.watering_can_water = 0
	_expect(GameState.refill_watering_can(), "watering can draws from the station")
	_expect(GameState.watering_can_water > 0, "watering can is refilled")
	_expect(GameState.water_station_water == 0, "drawing the last station units empties the reservoir")
	await get_tree().process_frame
	var bucket_before := GameState.watering_can_water
	GameState.equip_tool("water_bucket")
	GameState.coins = 500
	GameState.equip_tool("hand_trowel")
	GameState.inventory["carrot_seed"] = 5
	_expect(GameState.plant_plot(bed_index, "carrot_seed"), "seeds plant into a prepared bed")
	GameState.equip_tool("water_bucket")
	GameState.water_plot(bed_index, false)
	_expect(not bool(GameState.plots[bed_index].get("watered", false)), "bucket alone cannot water crops")
	GameState.equip_tool("watering_can")
	_expect(GameState.water_plot(bed_index, false), "watering can waters the crop")
	_expect(GameState.watering_can_water == bucket_before - 1, "watering consumes exactly one charge")

	# ---- Phase 7: growth, harvest, inventory ----------------------------
	var growth_days := int(GameState.crop_catalog["carrot"].growth_days)
	for i in range(growth_days):
		GameState.advance_day()
		if i < growth_days - 1:
			GameState.equip_tool("watering_can")
			GameState.water_plot(bed_index, false)
	_expect(str(GameState.plots[bed_index].get("crop", "")) == "carrot", "crop survives growth cycles")
	_expect(int(GameState.plots[bed_index].get("growth", 0)) >= growth_days, "crop reaches harvest maturity")
	var carrots_before := int(GameState.inventory.get("carrot", 0))
	GameState.equip_tool("harvest_basket")
	_expect(GameState.harvest_plot(bed_index, false), "harvest basket collects the ripe crop")
	_expect(int(GameState.inventory.get("carrot", 0)) == carrots_before + 1, "harvest updates real inventory")
	_expect(str(GameState.plots[bed_index].get("crop", "")) == "", "harvested bed is cleared (no duplicate harvest)")

	# ---- Phase 2: interiors, exit, furniture colliders ------------------
	# The outdoor Water Station prop was removed by request: the water chain
	# stays intact (GameState), but no water_barrel object may exist in the world.
	var outdoor_stations := 0
	for object in game.world_objects:
		if str(object.get("kind", "")) == "water_barrel":
			outdoor_stations += 1
	_expect(outdoor_stations == 0, "the outdoor Water Station prop is removed")
	var creek_points := 0
	var creek_point_pos := Vector2.ZERO
	for object in game.world_objects:
		if str(object.get("kind", "")) == "creek":
			creek_points += 1
			creek_point_pos = object.get("position", Vector2.ZERO)
	_expect(creek_points == 1, "exactly one designated creek collection point exists")
	# Mission 22 asks for 3 memories; the world must actually contain 3 outdoor keepsakes.
	var memory_ids: Array[String] = []
	for object in game.world_objects:
		if str(object.get("kind", "")) == "memory":
			memory_ids.append(str(object.get("id", "")))
	_expect(memory_ids.size() >= 3 and "wooden_bird" in memory_ids and "photograph" in memory_ids and "pressed_rose" in memory_ids, "garden contains 3 collectable memories for Mission 22 (photograph, pressed_rose, wooden_bird)")
	_expect(creek_point_pos == Vector2(960, 218), "creek collection point is on the wooden river-stairs landing")
	_expect(is_instance_valid(game.vegetation_layer.find_child("CreekEnvironment", true, false)), "river stairs and pathway environment is placed at the creek entrance")
	var fence_colliders := 0
	for child in game.outdoor_world.get_children():
		if child is StaticBody2D:
			for shape_node in child.get_children():
				if shape_node is CollisionShape2D and shape_node.shape is RectangleShape2D and (shape_node.shape as RectangleShape2D).size == Vector2(892, 18):
					fence_colliders += 1
	_expect(fence_colliders == 2, "both solid riverside fence runs have collision (west and east of the one opening)")
	for b_id in ["farmhouse", "greenhouse", "shed", "market", "flower_shop"]:
		game._enter_building_immediate(b_id, Vector2.ZERO)
		await get_tree().process_frame
		_expect(is_instance_valid(game.active_interior), "%s interior loads" % b_id)
		_expect(game.active_interior.interactables.size() > 0, "%s has interactive furniture" % b_id)
		var indoor_stations := 0
		for item in game.active_interior.interactables:
			if str(item.get("kind", "")) == "water_barrel":
				indoor_stations += 1
		_expect(indoor_stations == 0, "%s has no duplicate Water Station" % b_id)
	game._exit_to_garden_immediate()
	await get_tree().process_frame
	_expect(GameState.current_location == "garden", "exit returns to the garden")

	# ---- Phase 4: vegetation respects paths/buildings -------------------
	var blocked: bool = game._scatter_blocked(Vector2(960, 300))
	_expect(blocked, "vegetation avoids the creekside path")
	var blocked_bed: bool = game._scatter_blocked(Vector2(820, 655))
	_expect(blocked_bed, "vegetation avoids the garden beds")
	var free_spot: bool = game._scatter_blocked(Vector2(1500, 1150))
	_expect(not free_spot, "open meadow still receives vegetation")
	var veg := game.get_node_or_null("OutdoorWorld/Vegetation")
	_expect(is_instance_valid(veg) and veg.get_child_count() > 100, "vegetation layer is populated")

	# ---- Phase 6: water fx layers ---------------------------------------
	_expect(is_instance_valid(game.world_fx), "animated water surface exists")
	_expect(game.world_fx.get_child_count() >= 3, "water surface has multiple scrolling layers")

	print("QA_DONE failures=%d" % failures.size())
	for f in failures:
		printerr("FAIL " + str(f))
	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0 if failures.is_empty() else 1)

func _facing_state(player, dir: Vector2) -> Dictionary:
	player.walk_direction = dir
	player._resolve_facing_name(true)
	player._apply_view_pose()
	return player.get_visual_state()

func _expect(cond: bool, desc: String) -> void:
	if cond:
		print("PASS " + desc)
	else:
		failures.append(desc)
		printerr("FAIL " + desc)
