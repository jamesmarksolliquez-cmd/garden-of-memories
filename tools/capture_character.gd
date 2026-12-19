extends Node
## Developer-only close-up capture of the character in every facing + action.
## Renders into documentation/screenshots_preview/char/

const OUT_DIR := "res://documentation/screenshots_preview/char/"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	SaveSystem.set_save_directory_override("user://preview_saves")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await _wait_frames(3)

	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.current_location = "garden"
	GameState.player_position = Vector2(820, 640)
	GameState.outdoor_position = Vector2(820, 640)
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await _wait_frames(6)
	_clear(game)

	var p: CharacterBody2D = game.player
	p.global_position = Vector2(1180, 742)
	p.camera.reset_smoothing()
	p.camera.zoom = Vector2(3.4, 3.4)
	for combo in [
		{"name": "01_front", "dir": Vector2.DOWN, "action": ""},
		{"name": "02_back", "dir": Vector2.UP, "action": ""},
		{"name": "03_left", "dir": Vector2.LEFT, "action": ""},
		{"name": "04_right", "dir": Vector2.RIGHT, "action": ""},
		{"name": "05_walk_front", "dir": Vector2.DOWN, "action": "walk"},
		{"name": "06_walk_side", "dir": Vector2.RIGHT, "action": "walk"},
	]:
		p.walk_direction = combo.dir
		p._resolve_facing_name(true)
		p._apply_view_pose()
		if combo.action == "walk":
			p.step_clock = 1.2
			p.walk_blend = 1.0
		else:
			p.walk_blend = 0.0
		await _wait_frames(3)
		_clear(game)
		await _wait_frames(2)
		await _snap(str(combo.name) + ".png")
		p.walk_blend = 0.0

	for action in ["shovel", "rake", "plant", "water", "fertilize", "harvest_veg", "harvest_fruit", "talk", "pickup"]:
		p.walk_direction = Vector2.RIGHT
		p._resolve_facing_name(true)
		p.walk_blend = 0.0
		p.step_clock = 0.0
		p.active_action = action
		p.action_duration = 1.2
		p.action_elapsed = 0.55
		p.action_timer = 1.0
		await _wait_frames(3)
		_clear(game)
		await _wait_frames(2)
		await _snap("10_" + action + ".png")

	# held tools idle
	for tool in ["watering_can", "garden_shovel", "hand_trowel", "garden_rake", "water_bucket", "harvest_basket", "fertilizer"]:
		GameState.inventory[ tool ] = maxi(int(GameState.inventory.get(tool , 0)), 1)
		GameState.selected_tool = tool
		GameState.state_changed.emit()
		p.active_action = ""
		p.action_timer = 0.0
		p.action_elapsed = 0.0
		p.walk_direction = Vector2.DOWN
		p._resolve_facing_name(true)
		p._apply_view_pose()
		await _wait_frames(3)
		_clear(game)
		await _wait_frames(2)
		await _snap("20_hold_" + tool +".png")

	game.free()
	await _wait_frames(2)
	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	AudioManager.music_player.stream = null
	AudioManager.sfx_player.stream = null
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)

func _clear(game: Node) -> void:
	if is_instance_valid(game.hud):
		if game.hud.is_modal_open():
			game.hud._close_modal()
		game.hud.toast_time = 0.0
		if game.hud.get("toast_label") != null:
			game.hud.toast_label.hide()

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(OUT_DIR + filename)
	if err == OK:
		print("Captured: " + filename)
	else:
		push_error("Failed to save screenshot: " + filename)
