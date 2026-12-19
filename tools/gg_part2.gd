
func _talk_to_npc(npc_id: String) -> void:
	# Check villager requests first when eligible
	if npc_id == "mara" and GameState.mission_index >= 11 and "mara" not in GameState.completed_requests:
		if GameState.fulfill_villager_request("mara"):
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Mara", "Fresh strawberries! Thank you so much — here is 30 coins for your trouble. The festival baskets will be wonderful!", "res://assets/characters/villagers/mara.svg")
			return
		elif GameState.mission_index >= 11:
			GameState.talk_to("mara")
			hud.show_dialogue("Mara", "Could you bring me 2 strawberries when you harvest some? I'll gladly pay 30 coins and prepare festival baskets!", "res://assets/characters/villagers/mara.svg")
			return

	if npc_id == "tessa" and GameState.mission_index >= 11 and "tessa" not in GameState.completed_requests:
		if GameState.fulfill_villager_request("tessa"):
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Tessa", "What a gorgeous red rose! Here is 35 coins — it will be the centerpiece of the flower display.", "res://assets/characters/villagers/tessa_flower_seller.svg")
			return
		elif GameState.mission_index >= 11:
			GameState.talk_to("tessa")
			hud.show_dialogue("Tessa", "I'm looking for 1 fresh rose for a village bouquet. Bring one by whenever you grow it and I'll reward you with 35 coins!", "res://assets/characters/villagers/tessa_flower_seller.svg")
			return

	if npc_id == "eli" and GameState.mission_index >= 11 and "eli" not in GameState.completed_requests:
		if GameState.fulfill_villager_request("eli"):
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Eli", "Hearty potatoes! Just what I needed for the harvest stew. Take these 30 coins!", "res://assets/characters/villagers/farmer_eli.svg")
			return
		elif GameState.mission_index >= 11:
			GameState.talk_to("eli")
			hud.show_dialogue("Eli", "If you grow 2 potatoes, bring them over — I'm making stew for the village and will gladly pay 30 coins!", "res://assets/characters/villagers/farmer_eli.svg")
			return

	GameState.talk_to(npc_id)
	var texts := {
		"mara": "Welcome! Step inside the Village Market anytime to buy seeds or sell your fresh harvest and cooked dishes.",
		"rowan": "The garden keeps our finest memories. Take your time exploring the creek, greenhouse, and farmhouse.",
		"eli": "Collect creek water in your bucket, then pour it into the Water Station beside the garden. Draw from the station with your Watering Can. Watered crops grow overnight when you sleep.",
		"tessa": "Come visit my Flower Shop in the southwest courtyard! Sunflowers and roses bring warmth to every corner."
	}
	if GameState.mission_index == 19 and npc_id == "rowan":
		texts["rowan"] = "Look at the glowing lanterns and flowers! The Grand Garden Festival has begun — claim your final mission reward!"
	var portraits := {
		"mara": "res://assets/characters/villagers/mara.svg",
		"rowan": "res://assets/characters/villagers/elder_rowan.svg",
		"eli": "res://assets/characters/villagers/farmer_eli.svg",
		"tessa": "res://assets/characters/villagers/tessa_flower_seller.svg"
	}
	hud.show_dialogue(str(npc_id).capitalize(), str(texts.get(npc_id, "The villager smiles warmly.")), str(portraits.get(npc_id, "")))

# --- Building Enter / Exit Transitions ---

func _on_location_change_requested(target_location: String) -> void:
	if target_location == "garden":
		exit_to_garden()
	elif INTERIOR_SCENES.has(target_location):
		enter_building(target_location)

func enter_building(building_id: String) -> void:
	if is_transitioning or not INTERIOR_SCENES.has(building_id):
		return
	if GameState.current_location == "garden":
		GameState.outdoor_position = player.global_position
	is_transitioning = true
	AudioManager.play_sfx("door")
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.18)
	await tween.finished
	_enter_building_immediate(building_id, Vector2.ZERO)
	var tween_in := create_tween()
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.18)
	await tween_in.finished
	is_transitioning = false

func _enter_building_immediate(building_id: String, override_pos: Vector2) -> void:
	if player.get_parent() == outdoor_world:
		player.reparent(self)
	if outdoor_world.get_parent() == self:
		remove_child(outdoor_world)
	if is_instance_valid(active_interior):
		active_interior.queue_free()
		active_interior = null

	var scene := load(INTERIOR_SCENES[building_id]) as PackedScene
	active_interior = scene.instantiate() as InteriorRoom
	add_child(active_interior)
	move_child(active_interior, 0)
	player.reparent(active_interior)

	GameState.current_location = building_id
	var target_pos := override_pos if override_pos != Vector2.ZERO else active_interior.spawn_position
	player.global_position = target_pos
	GameState.player_position = target_pos
	_apply_room_camera_bounds(active_interior.room_size)
	GameState.mark_building_visited(building_id)
	AudioManager.play_music("interior")
	GameState.save_game()
	_refresh_world()

func exit_to_garden() -> void:
	if is_transitioning or GameState.current_location == "garden":
		return
	is_transitioning = true
	AudioManager.play_sfx("door")
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.18)
	await tween.finished
	_exit_to_garden_immediate()
	var tween_in := create_tween()
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.18)
	await tween_in.finished
	is_transitioning = false

func _exit_to_garden_immediate() -> void:
	if is_instance_valid(active_interior):
		if player.get_parent() == active_interior:
			player.reparent(self)
		active_interior.queue_free()
		active_interior = null
	if outdoor_world.get_parent() != self:
		add_child(outdoor_world)
		move_child(outdoor_world, 0)
	if player.get_parent() != outdoor_world:
		player.reparent(outdoor_world)
	GameState.current_location = "garden"
	player.global_position = GameState.outdoor_position
	GameState.player_position = GameState.outdoor_position
	player.set_camera_bounds(Rect2i(0, 0, 1920, 1280))
	AudioManager.play_music("festival" if GameState.chapter_index >= 7 else "garden")
	GameState.save_game()
	_refresh_world()

func _apply_room_camera_bounds(room_size: Vector2) -> void:
	var left := mini(0, int((room_size.x - 1280.0) * 0.5))
	var right := maxi(int(room_size.x), int((room_size.x + 1280.0) * 0.5))
	var top := mini(0, int((room_size.y - 720.0) * 0.5))
	var bottom := maxi(int(room_size.y), int((room_size.y + 720.0) * 0.5))
	player.set_camera_bounds(Rect2i(left, top, right - left, bottom - top))

func _sleep() -> void:
	GameState.advance_day()
	GameState.save_game()

func _on_chapter_changed(index: int) -> void:
	if GameState.current_location == "garden":
		AudioManager.play_music("festival" if index >= 7 else "garden")

func _return_to_menu() -> void:
	GameState.set_player_position(player.global_position)
	GameState.save_game()
	get_tree().change_scene_to_file(MENU_SCENE)

func _exit_tree() -> void:
	if is_instance_valid(outdoor_world) and outdoor_world.get_parent() == null:
		outdoor_world.free()
